// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'online_read.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OnlineRead {

 String get id; DateTime get createdAt; DateTime get updatedAt; String get title; OnlineKind get kind;/// Last chapter read, as a decimal text ("105", "105.5").
 String? get lastChapter;/// When [lastChapter] was read.
 DateTime? get readAt; OnlineStatus get status;/// Address of the last chapter shared: "Reprendre" opens it.
 String? get lastUrl;/// Series part of the shared addresses (`seriesPatternOf`): a page
/// shared later with the same pattern updates this read.
 String? get urlPattern; String? get anilistId; String? get mangaUpdatesId;/// Last chapter out according to MangaUpdates (when checked).
 String? get latestChapter;/// Same series in the collection, if any.
 String? get seriesId; String? get notes; String? get userId; DateTime? get deletedAt; bool get syncPending;
/// Create a copy of OnlineRead
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnlineReadCopyWith<OnlineRead> get copyWith => _$OnlineReadCopyWithImpl<OnlineRead>(this as OnlineRead, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OnlineRead;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OnlineRead&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.lastChapter, _this.lastChapter) || other.lastChapter == _this.lastChapter)&&(identical(other.readAt, _this.readAt) || other.readAt == _this.readAt)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.lastUrl, _this.lastUrl) || other.lastUrl == _this.lastUrl)&&(identical(other.urlPattern, _this.urlPattern) || other.urlPattern == _this.urlPattern)&&(identical(other.anilistId, _this.anilistId) || other.anilistId == _this.anilistId)&&(identical(other.mangaUpdatesId, _this.mangaUpdatesId) || other.mangaUpdatesId == _this.mangaUpdatesId)&&(identical(other.latestChapter, _this.latestChapter) || other.latestChapter == _this.latestChapter)&&(identical(other.seriesId, _this.seriesId) || other.seriesId == _this.seriesId)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt)&&(identical(other.syncPending, _this.syncPending) || other.syncPending == _this.syncPending));
}


@override
int get hashCode {
  final _this = this as OnlineRead;
  return Object.hash(runtimeType,_this.id,_this.createdAt,_this.updatedAt,_this.title,_this.kind,_this.lastChapter,_this.readAt,_this.status,_this.lastUrl,_this.urlPattern,_this.anilistId,_this.mangaUpdatesId,_this.latestChapter,_this.seriesId,_this.notes,_this.userId,_this.deletedAt,_this.syncPending);
}

@override
String toString() {
  final _this = this as OnlineRead;
  return 'OnlineRead(id: ${_this.id}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, title: ${_this.title}, kind: ${_this.kind}, lastChapter: ${_this.lastChapter}, readAt: ${_this.readAt}, status: ${_this.status}, lastUrl: ${_this.lastUrl}, urlPattern: ${_this.urlPattern}, anilistId: ${_this.anilistId}, mangaUpdatesId: ${_this.mangaUpdatesId}, latestChapter: ${_this.latestChapter}, seriesId: ${_this.seriesId}, notes: ${_this.notes}, userId: ${_this.userId}, deletedAt: ${_this.deletedAt}, syncPending: ${_this.syncPending})';
}


}

/// @nodoc
abstract mixin class $OnlineReadCopyWith<$Res>  {
  factory $OnlineReadCopyWith(OnlineRead value, $Res Function(OnlineRead) _then) = _$OnlineReadCopyWithImpl;
@useResult
$Res call({
 String id, DateTime createdAt, DateTime updatedAt, String title, OnlineKind kind, String? lastChapter, DateTime? readAt, OnlineStatus status, String? lastUrl, String? urlPattern, String? anilistId, String? mangaUpdatesId, String? latestChapter, String? seriesId, String? notes, String? userId, DateTime? deletedAt, bool syncPending
});




}
/// @nodoc
class _$OnlineReadCopyWithImpl<$Res>
    implements $OnlineReadCopyWith<$Res> {
  _$OnlineReadCopyWithImpl(this._self, this._then);

  final OnlineRead _self;
  final $Res Function(OnlineRead) _then;

/// Create a copy of OnlineRead
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? createdAt = null,Object? updatedAt = null,Object? title = null,Object? kind = null,Object? lastChapter = freezed,Object? readAt = freezed,Object? status = null,Object? lastUrl = freezed,Object? urlPattern = freezed,Object? anilistId = freezed,Object? mangaUpdatesId = freezed,Object? latestChapter = freezed,Object? seriesId = freezed,Object? notes = freezed,Object? userId = freezed,Object? deletedAt = freezed,Object? syncPending = null,}) {
  return _then(OnlineRead(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as OnlineKind,lastChapter: freezed == lastChapter ? _self.lastChapter : lastChapter // ignore: cast_nullable_to_non_nullable
as String?,readAt: freezed == readAt ? _self.readAt : readAt // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OnlineStatus,lastUrl: freezed == lastUrl ? _self.lastUrl : lastUrl // ignore: cast_nullable_to_non_nullable
as String?,urlPattern: freezed == urlPattern ? _self.urlPattern : urlPattern // ignore: cast_nullable_to_non_nullable
as String?,anilistId: freezed == anilistId ? _self.anilistId : anilistId // ignore: cast_nullable_to_non_nullable
as String?,mangaUpdatesId: freezed == mangaUpdatesId ? _self.mangaUpdatesId : mangaUpdatesId // ignore: cast_nullable_to_non_nullable
as String?,latestChapter: freezed == latestChapter ? _self.latestChapter : latestChapter // ignore: cast_nullable_to_non_nullable
as String?,seriesId: freezed == seriesId ? _self.seriesId : seriesId // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,syncPending: null == syncPending ? _self.syncPending : syncPending // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [OnlineRead].
extension OnlineReadPatterns on OnlineRead {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OnlineRead value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OnlineRead() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OnlineRead value)  $default,){
final _that = this;
switch (_that) {
case _OnlineRead():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OnlineRead value)?  $default,){
final _that = this;
switch (_that) {
case _OnlineRead() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DateTime createdAt,  DateTime updatedAt,  String title,  OnlineKind kind,  String? lastChapter,  DateTime? readAt,  OnlineStatus status,  String? lastUrl,  String? urlPattern,  String? anilistId,  String? mangaUpdatesId,  String? latestChapter,  String? seriesId,  String? notes,  String? userId,  DateTime? deletedAt,  bool syncPending)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OnlineRead() when $default != null:
return $default(_that.id,_that.createdAt,_that.updatedAt,_that.title,_that.kind,_that.lastChapter,_that.readAt,_that.status,_that.lastUrl,_that.urlPattern,_that.anilistId,_that.mangaUpdatesId,_that.latestChapter,_that.seriesId,_that.notes,_that.userId,_that.deletedAt,_that.syncPending);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DateTime createdAt,  DateTime updatedAt,  String title,  OnlineKind kind,  String? lastChapter,  DateTime? readAt,  OnlineStatus status,  String? lastUrl,  String? urlPattern,  String? anilistId,  String? mangaUpdatesId,  String? latestChapter,  String? seriesId,  String? notes,  String? userId,  DateTime? deletedAt,  bool syncPending)  $default,) {final _that = this;
switch (_that) {
case _OnlineRead():
return $default(_that.id,_that.createdAt,_that.updatedAt,_that.title,_that.kind,_that.lastChapter,_that.readAt,_that.status,_that.lastUrl,_that.urlPattern,_that.anilistId,_that.mangaUpdatesId,_that.latestChapter,_that.seriesId,_that.notes,_that.userId,_that.deletedAt,_that.syncPending);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DateTime createdAt,  DateTime updatedAt,  String title,  OnlineKind kind,  String? lastChapter,  DateTime? readAt,  OnlineStatus status,  String? lastUrl,  String? urlPattern,  String? anilistId,  String? mangaUpdatesId,  String? latestChapter,  String? seriesId,  String? notes,  String? userId,  DateTime? deletedAt,  bool syncPending)?  $default,) {final _that = this;
switch (_that) {
case _OnlineRead() when $default != null:
return $default(_that.id,_that.createdAt,_that.updatedAt,_that.title,_that.kind,_that.lastChapter,_that.readAt,_that.status,_that.lastUrl,_that.urlPattern,_that.anilistId,_that.mangaUpdatesId,_that.latestChapter,_that.seriesId,_that.notes,_that.userId,_that.deletedAt,_that.syncPending);case _:
  return null;

}
}

}

/// @nodoc


class _OnlineRead implements OnlineRead {
  const _OnlineRead({required this.id, required this.createdAt, required this.updatedAt, required this.title, this.kind = OnlineKind.manga, this.lastChapter, this.readAt, this.status = OnlineStatus.reading, this.lastUrl, this.urlPattern, this.anilistId, this.mangaUpdatesId, this.latestChapter, this.seriesId, this.notes, this.userId, this.deletedAt, this.syncPending = true});
  

@override final  String id;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  String title;
@override@JsonKey() final  OnlineKind kind;
/// Last chapter read, as a decimal text ("105", "105.5").
@override final  String? lastChapter;
/// When [lastChapter] was read.
@override final  DateTime? readAt;
@override@JsonKey() final  OnlineStatus status;
/// Address of the last chapter shared: "Reprendre" opens it.
@override final  String? lastUrl;
/// Series part of the shared addresses (`seriesPatternOf`): a page
/// shared later with the same pattern updates this read.
@override final  String? urlPattern;
@override final  String? anilistId;
@override final  String? mangaUpdatesId;
/// Last chapter out according to MangaUpdates (when checked).
@override final  String? latestChapter;
/// Same series in the collection, if any.
@override final  String? seriesId;
@override final  String? notes;
@override final  String? userId;
@override final  DateTime? deletedAt;
@override@JsonKey() final  bool syncPending;

/// Create a copy of OnlineRead
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OnlineReadCopyWith<_OnlineRead> get copyWith => __$OnlineReadCopyWithImpl<_OnlineRead>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OnlineRead&&(identical(other.id, id) || other.id == id)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.title, title) || other.title == title)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.lastChapter, lastChapter) || other.lastChapter == lastChapter)&&(identical(other.readAt, readAt) || other.readAt == readAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.lastUrl, lastUrl) || other.lastUrl == lastUrl)&&(identical(other.urlPattern, urlPattern) || other.urlPattern == urlPattern)&&(identical(other.anilistId, anilistId) || other.anilistId == anilistId)&&(identical(other.mangaUpdatesId, mangaUpdatesId) || other.mangaUpdatesId == mangaUpdatesId)&&(identical(other.latestChapter, latestChapter) || other.latestChapter == latestChapter)&&(identical(other.seriesId, seriesId) || other.seriesId == seriesId)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt)&&(identical(other.syncPending, syncPending) || other.syncPending == syncPending));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,createdAt,updatedAt,title,kind,lastChapter,readAt,status,lastUrl,urlPattern,anilistId,mangaUpdatesId,latestChapter,seriesId,notes,userId,deletedAt,syncPending);
}

@override
String toString() {
    return 'OnlineRead(id: $id, createdAt: $createdAt, updatedAt: $updatedAt, title: $title, kind: $kind, lastChapter: $lastChapter, readAt: $readAt, status: $status, lastUrl: $lastUrl, urlPattern: $urlPattern, anilistId: $anilistId, mangaUpdatesId: $mangaUpdatesId, latestChapter: $latestChapter, seriesId: $seriesId, notes: $notes, userId: $userId, deletedAt: $deletedAt, syncPending: $syncPending)';
}


}

/// @nodoc
abstract mixin class _$OnlineReadCopyWith<$Res> implements $OnlineReadCopyWith<$Res> {
  factory _$OnlineReadCopyWith(_OnlineRead value, $Res Function(_OnlineRead) _then) = __$OnlineReadCopyWithImpl;
@override @useResult
$Res call({
 String id, DateTime createdAt, DateTime updatedAt, String title, OnlineKind kind, String? lastChapter, DateTime? readAt, OnlineStatus status, String? lastUrl, String? urlPattern, String? anilistId, String? mangaUpdatesId, String? latestChapter, String? seriesId, String? notes, String? userId, DateTime? deletedAt, bool syncPending
});




}
/// @nodoc
class __$OnlineReadCopyWithImpl<$Res>
    implements _$OnlineReadCopyWith<$Res> {
  __$OnlineReadCopyWithImpl(this._self, this._then);

  final _OnlineRead _self;
  final $Res Function(_OnlineRead) _then;

/// Create a copy of OnlineRead
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? createdAt = null,Object? updatedAt = null,Object? title = null,Object? kind = null,Object? lastChapter = freezed,Object? readAt = freezed,Object? status = null,Object? lastUrl = freezed,Object? urlPattern = freezed,Object? anilistId = freezed,Object? mangaUpdatesId = freezed,Object? latestChapter = freezed,Object? seriesId = freezed,Object? notes = freezed,Object? userId = freezed,Object? deletedAt = freezed,Object? syncPending = null,}) {
  return _then(_OnlineRead(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as OnlineKind,lastChapter: freezed == lastChapter ? _self.lastChapter : lastChapter // ignore: cast_nullable_to_non_nullable
as String?,readAt: freezed == readAt ? _self.readAt : readAt // ignore: cast_nullable_to_non_nullable
as DateTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OnlineStatus,lastUrl: freezed == lastUrl ? _self.lastUrl : lastUrl // ignore: cast_nullable_to_non_nullable
as String?,urlPattern: freezed == urlPattern ? _self.urlPattern : urlPattern // ignore: cast_nullable_to_non_nullable
as String?,anilistId: freezed == anilistId ? _self.anilistId : anilistId // ignore: cast_nullable_to_non_nullable
as String?,mangaUpdatesId: freezed == mangaUpdatesId ? _self.mangaUpdatesId : mangaUpdatesId // ignore: cast_nullable_to_non_nullable
as String?,latestChapter: freezed == latestChapter ? _self.latestChapter : latestChapter // ignore: cast_nullable_to_non_nullable
as String?,seriesId: freezed == seriesId ? _self.seriesId : seriesId // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,syncPending: null == syncPending ? _self.syncPending : syncPending // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
