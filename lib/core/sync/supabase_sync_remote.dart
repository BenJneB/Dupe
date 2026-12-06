import 'dart:async';
import 'dart:io';

import 'package:dupe/core/sync/sync_remote.dart';
import 'package:http/http.dart' show ClientException;
import 'package:supabase/supabase.dart';

/// [SyncRemote] on the Supabase REST API (tables of the migration).
class SupabaseSyncRemote implements SyncRemote {
  const new(this.client);

  final SupabaseClient client;

  @override
  Future<void> upsert(String table, List<Map<String, Object?>> rows) =>
      _guard(() => client.from(table).upsert(rows, onConflict: 'id'));

  @override
  Future<List<Map<String, Object?>>> changesSince(
    String table,
    SyncCursor? after, {
    required int limit,
  }) => _guard(() {
    final query = client.from(table).select();
    final filtered = switch (after) {
      null => query,
      (:final at, id: null) => query.gte('server_updated_at', at),
      // Keyset on (server_updated_at, id); values quoted for PostgREST.
      (:final at, :final id?) => query.or(
        'server_updated_at.gt."$at",'
        'and(server_updated_at.eq."$at",id.gt.$id)',
      ),
    };
    return filtered
        .order('server_updated_at', ascending: true)
        .order('id', ascending: true)
        .limit(limit);
  });

  @override
  Future<DateTime?> serverTime() async {
    try {
      final now = await client.rpc<Object?>('keep_alive');
      return now is String ? DateTime.parse(now) : null;
    } on Object {
      return null;
    }
  }

  /// A REST error as a [SyncFailure]. PGRST301/303: JWT invalid or expired;
  /// 42501 (insufficient privilege): the request went without a session
  /// (anonymous role), e.g. after a failed token refresh. A 3-digit code is
  /// the HTTP status of a non-JSON error page (gateway, paused project); a
  /// 5-character one is a Postgres SQLSTATE, not a status.
  static SyncFailure failureOf(PostgrestException e) {
    final code = e.code ?? '';
    // 42501 is also a row-level security refusal (rows of another account):
    // signing in again would not help, it is a rejection.
    if (code == '42501' && e.message.contains('row-level security')) {
      return SyncFailure.rejected;
    }
    if (const {'PGRST301', 'PGRST303', '42501'}.contains(code)) {
      return SyncFailure.session;
    }
    // Unknown column / table (schema cache, or Postgres itself).
    if (const {'PGRST204', 'PGRST205', '42703', '42P01'}.contains(code)) {
      return SyncFailure.serverOutdated;
    }
    final status = code.length == 3 ? int.tryParse(code) ?? 0 : 0;
    return status >= 500 ? SyncFailure.unavailable : SyncFailure.rejected;
  }

  Future<T> _guard<T>(Future<T> Function() call) async {
    // No session (refresh refused meanwhile): never query as anonymous.
    if (client.auth.currentSession == null) {
      throw const SyncException('not signed in', failure: SyncFailure.session);
    }
    try {
      return await call();
    } on SocketException catch (e) {
      throw SyncException.network(e.message);
    } on ClientException catch (e) {
      throw SyncException.network(e.message);
    } on TimeoutException {
      throw const SyncException.network('timeout');
    } on PostgrestException catch (e) {
      throw SyncException(
        e.message.length > 300 ? e.message.substring(0, 300) : e.message,
        failure: failureOf(e),
      );
    } on AuthException catch (e) {
      throw SyncException(e.message, failure: SyncFailure.session);
    }
  }
}
