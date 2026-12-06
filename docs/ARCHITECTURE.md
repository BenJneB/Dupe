# Dupe — architecture

Description détaillée des choix techniques et de l'organisation du code (déplacée de `CLAUDE.md` le
2026-11-15). Les règles à respecter sont dans `CLAUDE.md` ; ce fichier dit **où vit quoi et pourquoi**.
À tenir à jour quand un module change de structure ou de comportement.

## Stack
- Flutter stable 3.50 / Dart 3.14. Cibles : **android, windows, linux** (macOS abandonné, iOS hors périmètre).
- Material vient du package **`material_ui`** (découplé du SDK) : importer
  `package:material_ui/material_ui.dart`, jamais `package:flutter/material.dart`.
- Riverpod 3 + `riverpod_generator` (annotations `@riverpod`), go_router, freezed + json_serializable.
- Base locale : drift 2.35 + sqlite3 3.x (SQLite embarqué via build hook, pas de sqlite3_flutter_libs),
  ouverte avec `NativeDatabase.createInBackground` dans `getApplicationSupportDirectory()`
  (pas drift_flutter : il mettrait la base dans ~/Documents sous Linux). Fonction SQL `fold()` = recherche
  sans accents ni casse (`core/utils/text_fold.dart`).
- Réseau : dio 5.11 (`core/network/` : client avec User-Agent générique, `RateLimiter`, `MemoryCache`),
  xml 7.1 (BnF). Scan : mobile_scanner 7.5, **Android uniquement** (le plugin n'a pas d'implémentation
  Linux/Windows : ne jamais l'instancier hors Android, tester `defaultTargetPlatform`).
- Liens externes : url_launcher 6.3 (`features/search/domain/external_links.dart` : Bédéthèque, Manga-News,
  Comic Vine — liens seulement, jamais de scraping).
- Couvertures : cached_network_image 4.0 (`app/widgets/cover_image.dart`) avec **`coverCacheManager`**
  (`features/covers/data/cover_cache.dart`, flutter_cache_manager 3.5 : `<support>/cover_cache`, 20 000 fichiers,
  2 ans ; jamais le `DefaultCacheManager` : 200 fichiers dans le dossier temporaire). Index en sqflite sur Android,
  JSON sur Linux/Windows (pas besoin de sqflite desktop). Tout nouvel affichage d'image réseau passe par lui.
- Notifications : flutter_local_notifications 23 + timezone ; plugin partagé dans
  `core/notifications/local_notifications.dart` : `initNotificationsPlugin` (initialisation seule, faite au
  démarrage pour recevoir les touchers) et `initLocalNotifications` (plus la permission Android, avant la première
  notification). Chaque notification porte un lien `dupe://` en payload (`AppLinks` de `app/app_links.dart` :
  `dupe://nouveautes`, `dupe://prets`) ; `core/notifications/notification_taps.dart` (`NotificationTaps`) remonte le
  lien du lancement (`getNotificationAppLaunchDetails`) et ceux des touchers appli ouverte
  (`onDidReceiveNotificationResponse`) ; `app.dart` les ouvre avec `openAppLink`, le même routage que le widget et
  le raccourci (`push` pour le scan, `go` pour une page de Plus, rien si la page est déjà affichée) ; `pumpApp`
  injecte `FakeNotificationTaps`. Notifications : prêts dans `features/loans/data/loan_reminders.dart`,
  nouveautés dans `features/releases/data/release_notifications.dart`. Petite icône Android : silhouette blanche
  vectorielle `res/drawable/ic_stat_dupe.xml` (jamais l'icône couleur : carré plein), gardée en release par
  `res/raw/keep.xml`. Android
  seulement planifie (inexact, `zonedSchedule` à 10 h le jour de retour, instant absolu `tz.UTC`, pas de base
  de fuseaux) ; Linux n'a pas de planificateur et Windows hors MSIX ne sait pas annuler → sur desktop,
  notification « prêts en retard » au démarrage, une fois par jour (`loans_overdue_notified_on`).
  Android : compileSdk 37 + core library desugaring (`android/app/build.gradle.kts`), receivers dans le manifest.
  Au démarrage, `LoanActions.syncReminders` reprogramme les rappels des prêts en cours et annule ceux des prêts
  rendus (réinstallation, autre appareil) ; au prêt, `reminderWillShow` prévient si les notifications sont coupées.
  Tests : `pumpApp` injecte `FakeLoanReminders` (`test/helpers/fake_reminders.dart`), jamais le vrai plugin.
- Graphiques : fl_chart 1.3 pour la seule courbe temporelle (`stats/presentation/monthly_chart.dart` : `MonthlyChart` /
  `MonthlyTable` génériques — dépenses et tomes lus —, infobulle au toucher + vue tableau) ; le reste en widgets simples (tuiles, barres classées `BarRow`).
  Couleurs : `chart_colors.dart` (bleu de la palette dataviz validée clair/sombre), textes aux couleurs du thème.
- Supabase : package Dart pur `supabase` 2.16 (pas supabase_flutter : évite app_links/plugins natifs sur
  desktop). Session dans `app_settings` (`supabase_session`), flux implicite, connexion email + mot de passe.
- Photos de couverture : image_picker 1.2 (caméra sur Android, sélecteur de fichier sur desktop),
  google_mlkit_document_scanner 0.7 (Android, services Google Play), image 4.13 (redressement, Dart pur).

## Architecture (`lib/`)
- `app/` : `app.dart` (MaterialApp.router), `router.dart` (go_router, `AppRoutes` ; branche d'un onglet de
  collection dans `collection_routes.dart`), `theme.dart`,
  `adaptive_shell.dart` (NavigationBar < 600 px, NavigationRail ≥ 600, rail étendu ≥ 1100 ; sur écran étroit, le
  bouton flottant Scanner est masqué sur les écrans qui ont leur propre bouton flottant, liste `_ownFloatingAction`
  à compléter si un écran en ajoute un ; enveloppé par
  `exit_guard.dart` : double retour pour quitter sur Android), `widgets/` partagés (dont `LoadErrorView` pour l'état
  d'erreur d'un provider, `ListSectionHeader` pour les titres de section de liste). Titre « Série — tome N » :
  `Item.displayTitle(l10n)` (`collection/presentation/labels.dart`) ; même tome (« 07 » = « 7 » = « VII », chiffres romains I à XXXIX) :
  `VolumeNumber.key` ; réglages on/off : `AppSettingsStore.getBool` / `setBool`. « Voir la série » = `context.go`
  (pile onglet > série), jamais `push`. Un onglet s'ouvre toujours sur sa liste (`initialLocation: true`).
- Clavier (v5 phase 43, Linux et Windows seulement) : `app/keyboard/` — `KeyboardShortcuts` (raccourcis globaux, dans
  `MaterialApp.builder` : reçoit les touches que ni l'écran ni un champ n'utilisent ; seule Échap pendant une saisie),
  `PageShortcuts` (raccourcis d'un écran, qui prend le focus ; ex. fiche : Suppr, Ctrl+E), aide
  `showShortcutsHelp` (F1, Ctrl+/, À propos). Ajouter un raccourci : le lier ici et dans la liste de l'aide.
- `core/` : `config/env.dart`, `database/` (`app_database.dart`, `tables/` un fichier par table,
  `converters.dart`), `sync/`, `network/`, `metadata/`, `utils/`.
- `features/<feature>/{data,domain,presentation}` : repositories / modèles freezed / widgets + providers.
  `presentation/` : un dossier par écran (`collection_tab/`, `series/`, `item/`) + `providers/`.
- **Fichiers courts** (préférence de l'utilisateur) : viser < 250 lignes par fichier écrit à la main ; dès
  qu'un écran grossit, le découper en widgets/fichiers dans son dossier plutôt qu'un gros fichier. Vérifié à la
  phase 47 (v5) sur `lib/`, `test/`, `integration_test/` et `tool/` : lectures du repository dans le mixin
  `CollectionReads` (`collection/data/collection_reads.dart`), `SupabaseSyncRemote` dans
  `core/sync/supabase_sync_remote.dart`, recherches de couverture dans `covers/data/cover_search.dart`.
- Accessibilité (v5 phase 47) : le statut d'une pastille ne passe jamais par la couleur seule (icône « prêté » /
  « envie » de `volumeSlotIcon`, contour pour « manquant », coche « lu », stylo « dédicacé ») ; libellé TalkBack
  complet (`slotSemantics` : statut, lu, dédicacé, exemplaires, sans ISBN) ; boutons-icônes avec `tooltip`,
  barres de progression avec `semanticsLabel`. Tests : `test/app/accessibility_test.dart` (contraste et cibles
  libellées de 8 écrans), `volume_slot_colors_test.dart` (contraste ≥ 4,5 des pastilles, clair et sombre : le
  test d'écran ne voit pas leur texte).
- `core/metadata/` : `MetadataProvider` (interface), `MetadataResult` (freezed), `MetadataAggregator`
  (priorités par type `defaultPriorities`, timeout 5 s par source, cache mémoire, fusion `metadata_merge.dart`),
  `providers/<source>/` (provider + parser séparés). Câblage Riverpod : `metadata_providers.dart`.
  - BnF SRU (`unimarcXchange`) : source principale FR (titre, tome 200$h/461$v, prix 010$d, auteurs
    700-702 rôles 070/440). Open Library : `/api/books?jscmd=data` (legacy mais documenté) + `search.json`,
    1 req/s sans contact. Google Books : **clé obligatoire en pratique** (sans clé → 429), provider activé
    seulement si `GOOGLE_BOOKS_API_KEY` est renseigné. Contact Open Library : `OPEN_LIBRARY_CONTACT`
    dans env.json (accord de l'utilisateur, 2026-11-14), jamais en dur dans le code (dépôt GitHub).
  - Séries : `series_metadata.dart` (`SeriesMetadata`, `SeriesMetadataProvider`), `series_lookup.dart`
    (AniList pour manga, Comic Vine pour comics, rien pour BD/livres). AniList GraphQL sans clé, limite
    observée 30 req/min (mode dégradé) → 1 requête / 2 s ; décrit l'œuvre originale (tomes JP), Dreamland
    (manfra) absent. Comic Vine : clé `COMIC_VINE_API_KEY`, 1 req/s, sert aussi la recherche texte d'issues.
  - Cache disque des réponses (`response_store.dart`, `DriftResponseStore` dans `core/database/local_stores.dart`) :
    `CachePolicy` trouvé 60 j, introuvable 3 j, texte 3 j ; une entrée périmée sert de secours si la source
    échoue (hors ligne). Timeout appliqué par appel source dans `_persisted`.
  - Sources activables (`source_settings.dart`, `SourceId`, `DisabledSources` dans `app_settings`). Une seule
    bascule Comic Vine.
  - Clés API (phase 15, `core/metadata/api_keys.dart`) : `SavedApiKeys` (saisies dans Paramètres → Sources,
    `app_settings` `api_key_<source>`) > `builtInApiKeys` (env.json, développement) via `apiKeysProvider` ;
    `sourceHasKey(id, keys)`. Les providers de sources **regardent** `apiKeysProvider` (clé saisie = source
    active sans redémarrage). Jamais synchronisées/sauvegardées (`app_settings` est local) ; toute clé passe par
    `appLog.hideSecret` (remplacée par `***`, plus les paramètres d'URL `key=`/`api_key=`/`token=`).
    « Tester la clé » : `api_key_check.dart` (fixtures `invalid_key.json` enregistrées avec une clé inventée).
    `release.yml` (`check-env`) refuse un `ENV_JSON` contenant `COMIC_VINE_API_KEY` / `GOOGLE_BOOKS_API_KEY` /
    `OPEN_LIBRARY_CONTACT`.
- Scan (`features/scan/`) : `ScanScreen` à deux modes ; type = onglet d'origine, sinon dernier choisi dans le menu
  de type de la barre (`scan_last_type`), Livres au départ.
  - Magasin : `StoreChecker` (data) → `StoreCheck` (domain). Recherche locale par ISBN d'abord (instantané,
    hors ligne), puis en ligne seulement pour reconnaître un tome d'une série de la collection (série + numéro) ;
    un tome possédé sans ISBN reçoit l'ISBN scanné (« ISBN mémorisé ») pour les scans suivants, et ses champs vides
    sont complétés depuis la source (`fillBlanks`, jamais une saisie écrasée).
    Bandeau `store/` (couleurs fixes vert/jaune/bleu, gris = thème).
  - Rafale : file persistée `scan_queue` (`ScanQueueRepository`), `ScanQueueWorker` séquentiel (sources
    limitées), relancé à l'ouverture du scan et de la revue ; `importScanQueue` ajoute en lot (séries créées au
    fil de l'eau ; une entrée sans série ni numéro dont une source a échoué reste « échec », à réessayer) ;
    revue `/scan/revue`, correction via `/scan/revue/ouvrage` (`ItemFormScreen(popOnSave)`).
  - `loadItemDraft` / `applyAttachment` : `features/collection/data/item_drafts.dart` (partagés formulaire/rafale).
- Nombre de tomes (v4 phase 23) : `matchSeriesTotal` (titre identique seulement, total jamais inférieur au plus
  haut tome numéroté déjà dans la série : `atLeast`) + `checkVolumeCount` (reçoit les tomes de la série) ;
  `series_total_actions.dart` (menu « Vérifier le nombre de tomes », question au premier tome numéroté d'une série
  sans total, pré-remplie, délai 5 s) ; `VolumeCountScan` lancé par `VolumeCountsTile` (Plus → Qualité, en lot,
  progression dans la tuile comme les autres actions) → entrée « Nombres de tomes proposés » de Qualité (si des
  propositions attendent) → `volume_counts_screen.dart` (liste à cocher, rien d'écrit avant « Appliquer »). Vue liste des tomes : `volume_list_view.dart`, bascule `VolumesAsList`.
- Éditions et couvertures (v4 phase 25) : `covers/domain/edition_match.dart` (`sameWork`, `sameStandaloneBook`) ;
  « Compléter les couvertures manquantes » (`missing_covers.dart`) ne vérifie que les livres sans couverture ou
  dont la couverture n'est pas en cache (`coverCandidates`, test local), et saute 30 jours un ISBN cherché sans
  succès (`covers_not_found` dans `app_settings`) ; `proposeCover` (recherche texte sans BnF après échec par ISBN) → `CoverProposals` (mémoire) validées dans Qualité ; « Compléter les couvertures manquantes » n'est plus que dans
  Qualité (`MissingCoversTile`) →
  « Couvertures proposées », refus `RefusedCovers` : `items.refused_covers` (schéma v7, synchronisé, liste de clés `coverImageKey` de
  `covers/domain/cover_image_key.dart` : id Google Books, id / ISBN Open Library, sinon hôte + chemin ; une image
  refusée ne revient jamais pour ce livre, même sous une autre URL ou servie par une autre source — v5 phase 45 :
  empreinte du contenu `covers/domain/cover_hash.dart`, dHash 64 bits calculé en isolate sur le fichier du cache
  (`CoverCache.bytes`), clé `dhash:<16 hex>` ajoutée à la même liste, même image si distance de Hamming ≤ 10 —,
  d'autres images peuvent l'être ; anciens refus
  locaux `cover_refused` `id|url` encore lus) ; `StoreChecker` reconnaît un livre hors
  série possédé dans une autre édition (titre + auteur).
- Qualité de la collection (v4 phase 22, `features/quality/`) : `computeQuality` / `collectionQualityProvider`
  (en direct), écran Plus → Qualité (compteurs → listes ; compteurs à 0 masqués, « Rien à corriger » si tous le sont), `IsbnAssignment` (contrôles doublon / titre via
  `titlesFit`, puis `fillBlanks`) pour la complétion par scan (`isbn_completion_screen.dart`, caméra sur Android,
  `CodeEntryField` ailleurs), puce « ISBN manquant » de la fiche, point optionnel sur les pastilles
  (`MissingIsbnInGrid`, `grid_missing_isbn`, activé par défaut) et icône `MissingIsbnMark` sur les séries, livres et
  auteurs des listes, et sur les lignes de la vue liste des tomes (`SeriesEntry.missingIsbnCount`).
  Doublons probables (v5 phase 41) : `quality/domain/duplicates.dart` (`findDuplicates` : même ISBN, ou même tome
  `VolumeNumber.key` d'une série sauf éditions différentes — deux ISBN ou deux éditeurs différents ; un groupe inclus
  dans un plus grand n'est montré qu'une fois), compteur `QualityIssue.probableDuplicate` (nombre de groupes),
  liste `duplicates_list.dart` (supprimer avec « Annuler », ou « exemplaires voulus » → `IgnoredDuplicates`,
  `quality_duplicates_ignored` dans `app_settings`, local, clé = ids triés ; un nouvel exemplaire refait un groupe).
  Jamais de fusion automatique.
- Titre propre d'un tome (v4 phase 24) : `Item.volumeTitle` / `items.volume_title` (schéma v3, migration Supabase
  `20261116120000_volume_title.sql`) ; `volumeTitleOf` (`metadata_mapping.dart`) pour l'ajout et le scan,
  `VolumeTitleFill` (Plus → Qualité) pour l'existant, `VolumeSlot.ownTitle` (repli sur l'ancien titre) pour
  l'affichage : vue liste, fiche, sous les pastilles ; colonne CSV « Titre du tome ».
- Ligne de total en haut de l'onglet (`_TabSummary`, `collection_tab_screen.dart`) : séries · livres · possédés des
  entrées visibles (suit les filtres) ; `ownedVolumes` partagé avec les groupes d'auteurs.
- Nombre de tomes possédés (liste et grille) : avec un total, numéros simples de 1 au total ; sans total, tous les
  tomes possédés distincts (« 3,5 », « HS 1 », sans numéro).
- Progression des séries (`collection_tab/series_progress_bar.dart`) : barre réelle si `totalVolumes` est connu,
  sinon barre **indicative** grise (`SeriesEntry.indicativeProgress` = possédés / `highestVolume`, plus haut numéro
  simple). Tous les compteurs d'une série (possédés, à lire, couverture, ISBN manquants, dédicacés) viennent de
  `VolumeGrid.compute` dans `collection_entries_query.dart` (calcul en Dart, plus de recopie SQL de la règle).
- Recherche : l'ISBN est ajouté au sous-titre des résultats texte (`resultSubtitle(withIsbn: true)`) et des livres
  de la recherche locale ; pas dans le bandeau du magasin ni la revue de rafale (code qu'on vient de scanner).
- Changer d'onglet (`collection/data/type_move.dart`, extension du repository ; `presentation/type_move_action.dart`) :
  les sources ne distinguent pas manga / BD / comic. Bouton de la fiche et menu de la série ; un tome emmène toute sa
  série (le type est porté par la série), un livre hors série part seul. Série du même titre déjà dans l'onglet
  cible (`findSeries`) : les tomes la rejoignent et l'ancienne est supprimée (logiquement). Les alertes de
  nouveautés de la série suivent (`ReleasesRepository.moveSeries`). Navigation par `context.go` vers le nouvel onglet.
- Lecture (`collection/data/reading_actions.dart`, extension du repository) : statut en un appui
  (`ItemReadingBar`, puces qui passent à la ligne : un SegmentedButton déborde sur téléphone), « Marquer comme
  lus jusqu'au tome N » (`series_menu.dart`), filtre « À lire » (`ViewSettings.toReadOnly`, `unreadCount` =
  `VolumeGrid.toReadCount`, statuts `toReadStatuses`).
- Que lire maintenant ? (Plus, `collection/domain/next_read.dart` + `presentation/next_read/`) : un livre possédé non
  commencé tiré au hasard, un par série (premier tome non lu), suite d'une série commencée favorisée.
- Série complète ! (`collection/data/completed_series.dart`, `completedSeriesNewsProvider` écouté par `app.dart`) :
  message quand un ajout fait ici complète une série (`sync_pending`), jamais après une synchro, rien au-delà de 5.
- Envies (`features/wishlist/`) : items `envie` triés par priorité, retirés d'un glissement (avec « Annuler ») ; « Prochains tomes à acheter » =
  `nextVolumesToBuy` (séries suivies, manquants non déjà en envie), ajout en un appui.
- Auteurs (`features/authors/`) : `groupByAuthor` (`authorKey` : « Nom, Prénom » remis dans l'ordre, sans accents ni
  casse, mots triés : « Di Mio Federica » = « Federica Di Mio » ; une série prend aussi les auteurs de ses tomes via `seriesItemAuthorsProvider`), vue « Par auteur » de
  l'onglet (`ViewSettings.byAuthor`, suit les filtres), `AuthorScreen` (`AppRoutes.author`, non filtrée),
  `AuthorMenu` (page auteur : « Marquer comme lus », `markOwnedRead` de `reading_actions.dart`),
  `AuthorLinks` sur les fiches livre/série (`context.go`, comme « Voir la série »). `EntryTile` (`entries_list.dart`) partagé par l'onglet et la page auteur.
- Prêts (`features/loans/`) : `LoansRepository` (lend/markReturned/borrowerNames), `LoanActions` (prêt + rappel),
  `ItemLoanSection` sur la fiche, `LoansScreen` (en cours/historique, retards surlignés ; « Vider l’historique » =
  `clearHistory`, suppression logique synchronisée des prêts rendus, `clear_loan_history.dart`).
- Exemplaires : plusieurs items par numéro (éditions) ; `VolumeSlot.copies`, badge ×N + `volume_copies_sheet` ;
  « Ajouter un exemplaire » = `newItem(copyOf:)` → `newCopy` ; en magasin `StoreCheck.otherEdition`.
- Prix (phase 6) : « Je l'ai acheté » = `confirmBought` (`item/bought_action.dart`, prix pré-rempli par le prix
  éditeur) → `markBought` (`collection/data/purchase_actions.dart`) ; sur la fiche, la liste d'envies et le
  bandeau jaune (qui repasse vert via `ref.invalidate(storeCheckProvider)`).
- Statistiques (`features/stats/`) : `computeCollectionStats` (tomes comptés une fois même en plusieurs
  exemplaires, l'argent compte chaque exemplaire ; devise principale = la plus fréquente, autres devises à
  part, jamais converties ; valeur = estimée > prix éditeur > prix payé ; 12 derniers mois).
- Synchro (`core/sync/`, phase 7) : `SyncEngine` générique sur les tables drift (`SyncCodec` : dates UTC ISO,
  colonnes JSON, `sync_pending` local) ; push des lignes `sync_pending` (démarquées si `updated_at` inchangé),
  pull par curseur **serveur** `server_updated_at` par table ; dernière écriture gagnante des deux côtés
  (trigger SQL + `_localWins`). `adoptUser` : nouveau compte → tout repousser. `SyncController` : statut +
  déclencheurs (démarrage, reprise, 3 s après modif, 30 s, bouton). `SyncAuth` (phase 10 : `signIn` / `signUp` / `setPassword`, email + mot de passe ;
  `signUp` renvoie false si l'email doit être confirmé — option Supabase *Confirm email*, gérée dans les deux cas ;
  avec confirmation, un email déjà inscrit renvoie un faux utilisateur sans `identities` → `emailTaken`).
  Comptes créés par lien avant la v2 : sans mot de passe → Paramètres → *Mot de passe* (`setPassword`,
  `set_password_dialog.dart`). Supprimer un utilisateur Supabase efface ses lignes (`on delete cascade`).
  `SupabaseSyncAuth` / `LocalOnlyAuth` sans env. Schéma distant : `supabase/migrations/` (RLS user_id =
  auth.uid(), pas de DELETE, pas de FK entre tables, bucket privé `covers/<uid>/`).
- Pull (phase 9) : pagination par clé `(server_updated_at, id)` (`SyncCursor`, filtre PostgREST `or` avec valeurs
  entre guillemets, instants envoyés en UTC `Z`) et relecture de `SyncEngine.overlap` (1 min) avant le curseur :
  une ligne commitée tard peut porter un horodatage antérieur. `SyncCodec.apply` n'écrit que les colonnes présentes
  dans la ligne (serveur pas migré, vieille sauvegarde : valeur locale ou par défaut gardée) et ignore une ligne déjà
  identique (même `updated_at` + `user_id`) → suppose que deux écritures d'une ligne n'ont jamais le même
  `updated_at` (horloge µs ; le `Device` de test avance son horloge à chaque lecture, `test/helpers/sync_device.dart`).
  Premières pages de toutes les tables lues en parallèle, appliquées dans l'ordre des tables. Rattrapage après
  migration (recette 2026-11-19) : quand `schemaVersion` diffère de `sync_schema_version`, la synchro relit tout et
  réécrit aussi les lignes de même `updated_at` (`apply(refetch: true)`), pour remplir les colonnes ajoutées.
- Erreurs de synchro typées : `SyncException.failure` (`offline` / `session` / `rejected`), `SignInException`
  (`SupabaseSyncAuth` traduit les `AuthException`).
- **Supabase local autorisé pour les tests** (phase 17, `PLAN_V3.md`) : `tool/supabase_tests.sh` (CLI 2.122.1,
  Docker, `supabase/config.toml`, refuse une URL non locale) → `flutter test -P supabase` (tag `supabase`
  exclu par défaut dans `dart_test.yaml` ; `--tags supabase` ne marche pas avec cette exclusion). Tests dans
  `test/supabase/` (`LocalSupabase` : compte neuf par test, `psql` + trigger désactivé pour forcer
  `server_updated_at`). L'utilisateur a autorisé `npx -y supabase@2.122.1` (2026-11-14) et
  donné l'accès Docker ; lancer `sg docker -c tool/supabase_tests.sh` (le script retombe sur npx sans CLI
  installée), puis `sg docker -c "npx -y supabase@2.122.1 stop"`.
- Horloge (phase 17) : `SyncRemote.serverTime()` (`keep_alive()`), `ClockCheck` (écart > 2 min, 1×/h) →
  `SyncState.clockSkew`, journal une fois, statut « l'heure de cet appareil semble fausse ».
- **Jamais de connexion au projet Supabase distant** (règle de l'espace de travail) : SQL validé sur le
  PostgreSQL local (base `dupe_sync_check`, rôles `dupe_test_*`, stubs auth/storage), moteur testé avec
  `test/helpers/fake_sync_remote.dart` (mêmes règles que les triggers) et `fake_sync_auth.dart`.
- Photos (`features/covers/`) : URL `dupe-cover:<itemId>-<ms>.jpg`, fichier local `<support>/covers/`, upload
  après la synchro (`uploadPendingCovers`), téléchargement à l'affichage (`userCoverFileProvider`).
  Redressement (v4 phase 29) : `presentation/crop/cover_capture.dart` (`captureCover` : scanner ML Kit
  `coverScannerProvider` sur Android, sinon / s'il est indisponible `pickImage` puis éditeur ; `recropCover`),
  éditeur `cover_crop_screen.dart` + `crop_canvas.dart` (coins, loupe, zoom), calcul `domain/perspective.dart`
  (homographie), traitement `data/cover_processing.dart` (isolates, JPEG 85, 1200 px, EXIF vidé). Originaux non
  synchronisés dans `covers/originals/<itemId>.jpg` (`CoverPhotos.saveOriginal`, purge : `CoverOriginalsTile`).
  Tests : `FakeCoverScanner` (indisponible par défaut, param `coverScanner:` de `pumpApp`).
- Sauvegarde/import (`features/backup/`, phase 8) : JSON = format de la synchro (`SyncCodec.toRemote`, lignes
  supprimées incluses), restauration = `SyncCodec.apply(pending: true)` (fusion, plus récent gagne, jamais
  d'effacement). CSV maison (`csv_codec.dart` : `;` + BOM en écriture, séparateur détecté en lecture, lignes
  vides gardées pour les numéros de ligne). Import : `guessMapping` (en-têtes FR/EN, Mangacollec, CLZ, notre
  export), écran de correspondance, doublons ignorés (ISBN / tome de série / livre isolé, autre ISBN =
  nouvelle édition) ; colonnes de dédicace relues (aller-retour sans perte). Fichiers : `FileIo` (desktop : dialogues file_selector ; Android : feuille de partage
  share_plus) — `FakeFileIo` en test.
- Journal (phase 9, `core/logging/`) : global `appLog` (pas un provider, utilisable partout), 500 entrées,
  fichier JSON-lines `dupe_log.jsonl` du dossier support (attaché dans `main.dart`, compacté à 2× la capacité),
  erreurs Flutter/non attrapées + `LogObserver` (échecs de providers) + synchro (une entrée par changement
  d'échec, pas toutes les 30 s) + sources de métadonnées. Jamais de secret dans le journal. Écran
  `/plus/a-propos/journal` (copier, partager via `FileIo`, vider). Tests : `appLog.clear()` en début de test.
  Tâche de fond Android (v5 phase 39) : son propre fichier `dupe_log_bg.jsonl` (`AppLog.backgroundFileName` ;
  jamais le fichier de l'appli, deux moteurs l'écriraient à la fois) ; l'appli le lit seulement
  (`watchBackground` au démarrage, `reloadBackground` à l'ouverture du Journal), fusionne par date, marque
  « tâche de fond » (`LogEntry.background`) ; « Vider » vide les deux. `LogEntry` dans `log_entry.dart`
  (réexporté par `app_log.dart`). En test, `appLog` est créé dans la zone du premier test qui le touche :
  `clear()` n'attend les écritures que s'il en a lancé.
- Messages d'erreur : `app/error_text.dart` — `errorText(l10n, e)` (phrase française) / `reportError` (journal +
  phrase). Jamais `'$e'` à l'écran.
- `AppRoutes` est dans `app/app_routes.dart` (réexporté par `router.dart`).
- Filets de sécurité (phase 11) : « Supprimé — Annuler » (`collection/presentation/undo_delete.dart`,
  `persist: false` car material_ui garde sinon les snackbars à action) → `restoreItem` / `restoreSeries` (la série
  restaure les tomes supprimés au même instant). Sauvegardes automatiques (`backup/data/auto_backups.dart`) :
  hebdomadaire au démarrage (`weeklyIfDue` dans `app.dart`), avant import CSV (import annulé si elle échoue) et
  avant restauration ; 8 gardées par type ; nom de fichier = métadonnées (`<kind>_<UTC>_<n>.json`) ;
  `BackupStore` : dossier `<support>/backups` (écriture .part puis renommage), `MemoryBackupStore` injecté par
  `pumpApp`. Vérification (v5 phase 40, `backup/data/backup_check.dart`) : `summarizeBackup` (JSON → lignes par table,
  livres / séries / prêts vivants ; `BackupFormatException` si tronqué ou étranger), `verifyReadBack`,
  `summarizeArchive` (zip vérifié par CRC, photos référencées absentes). `AutoBackups.create` relit le fichier écrit :
  copie différente → supprimée, `BackupVerifyException`, **pas d'élagage** (les bonnes restent) ; hebdomadaire ratée →
  message au démarrage (`app.dart`). Nom `<kind>_<UTC>_<livres>_<séries>.json` (sans séries avant la v5, encore lu).
  Exports JSON / archive relus en mémoire avant de quitter l'appli. Paramètres → « Vérifier un fichier de
  sauvegarde » (`backup_check_dialog.dart`, rien restauré) ; écran des sauvegardes automatiques : « Vérifier »
  (lisible / illisible par fichier). Restauration : choix fusion (`restore`) ou **remplacement** (`JsonBackup.replace` : lignes de la
  sauvegarde réécrites à `now` via `SyncCodec.apply(force:)`, autres lignes supprimées ; gagne à la synchro). Lire
  le fichier avant la sauvegarde « avant restauration » (la rotation peut le supprimer).
- Thème : `AppThemeMode` (système/clair/sombre dans `app_settings`). À propos : version via package_info_plus,
  attribution Comic Vine (exigée par leurs conditions).
- Icône : `DupeLogo` (CustomPainter) → `tool/render_icons_test.dart --update-goldens` → `assets/icon/` →
  `dart run flutter_launcher_icons` (Android adaptatif + Windows) ; Linux : `set_window_icon` dans
  `linux/runner/my_application.cc`. Pillow est cassé sur ce poste (pas de `_imaging`).
- Packaging : `android/key.properties` (ignoré) → signature release, sinon clé debug ; `packaging/windows/dupe.iss`
  (Inno Setup, `/DAppVersion=`) ; `packaging/linux/build_appimage.sh` (appimagetool 1.9.1 épinglé).
- Grosse collection (v5 phase 44) : `test/helpers/large_collection.dart` (`largeCollection` : 400 séries, 5 300
  livres générés, déterministe ; `seedLargeCollection` en un batch). `test/features/collection/large_collection_test.dart`
  : seuils (≈ 10× les temps mesurés) sur les entrées des onglets, Qualité, statistiques, « Que lire » et
  l'onglet lu en base après une écriture. Mode profil sur le téléphone : `integration_test/large_collection_perf_test.dart`
  (`watchPerformance`, sauté hors profil donc en CI) via `flutter drive --profile --no-dds` et
  `test_driver/integration_test.dart` (résultats dans `build/integration_response_data.json`) ; à la main :
  `tool/large_collection_backup_test.dart` écrit une sauvegarde générée à restaurer dans « Dupe profil ». Le build
  **profile** Android a son propre identifiant `dev.dupe.dupe.profile` et le libellé « Dupe profil »
  (`androidComponents.onVariants` dans `android/app/build.gradle.kts` : un `applicationIdSuffix` sur le build type
  est recopié aux plugins, qui le refusent) : installé à côté de la vraie appli, jamais par-dessus (autre signature
  → désinstallation = perte de la collection). MIUI demande de valider chaque installation par USB.
- Page série (`collection/presentation/series/`) : `CustomScrollView` ; en-tête `series_header.dart`, légende
  `VolumeGridLegend`, puis `VolumeGridSliver` (lignes de cellules de largeur fixe — 52, ou 84 si un tome a son titre
  —, construites au défilement ; une pastille plus large, « HS 12 » lu et dédicacé, rétrécit dans sa cellule) ou
  `VolumeListSliver` ; pastille `volume_pastille.dart` (`Ink` + `InkWell` sur le `Material` transparent découpé qui
  entoure la page, pas un `Material` par pastille : 2× plus cher). Pas de `SliverLayoutBuilder` pour les lignes (son
  builder repasse à chaque image de défilement et reconstruit tout) : `SliverGrid` + `_CellGridDelegate`. Le réglage
  « tomes en liste » est lu par `select` (son chargement reconstruisait la page). À l'ouverture, la grille s'affiche une ligne
  (7 pastilles) par image (`_VolumeGridSliverState._grow`), en rendant les cellules déjà construites telles quelles
  (`_cells`, vidé quand ce qu'elles montrent change : grille, réglage ISBN, thème, taille du texte) ; au-delà de
  210 pastilles l'écran est plein, toute la série est listée (grille paresseuse). Les fonds `Ink` sont repeints par
  un `SizeChangedLayoutNotification` après chaque nouvelle grille : tout ce qui déplacerait la grille sans nouvelle
  donnée devrait aussi reconstruire `VolumeGridSliver`. Mesuré : première image 28 ms au lieu de 103. Avant (phase 44) un `Wrap`
  construisait toutes les pastilles à l'ouverture : 100 ms d'à-coup pour 170 tomes. Test :
  `series/big_series_test.dart`.
- CI (phases 12 et 16, `.github/workflows/`) : `ci.yml` (déclenché par les pull requests et à la main, mais plus
  par les push depuis le 2026-11-15, choix de l'utilisateur ; badge du README filtré `?event=pull_request`) (format `--set-exit-if-changed`, code généré à jour —
  `tool/ci/check_generated.sh` : build_runner + gen-l10n, aucun fichier généré modifié ; aussi lancé par le hook
  pré-commit —, analyze, `test --coverage` + récapitulatif
  `tool/ci/coverage_summary.sh` hors code généré, builds Linux/Android/Windows + Inno Setup 6.7.1 via choco) ;
  **toujours `dart format .` avant de stager** ; `.github/dependabot.yml` (pub + actions, vers `dev`, lu sur
  la branche par défaut, `dev` depuis 2026-11-15) ; `release.yml` (job `verify` d'abord : format, code généré,
  analyze, tests, car un tag peut viser un commit qu'aucune PR n'a vérifié ; tag `vX.Y.Z`, ou `vX.Y.Z-suffixe` → *pre-release* jamais proposée en mise à jour ; pubspec reçoit
  toujours `X.Y.Z+code`, le suffixe ne va que dans les noms de fichiers ; → `tool/ci/set_version.sh` → APK `--split-per-abi` signés, AppImage,
  installateur → Release ; refuse de publier sans les secrets ; binaires **obfusqués** + zips de symboles par
  plateforme dans la Release, `FLUTTER_BUILD_ARGS` pour `build_appimage.sh` ; jamais de `runtimeType` dans les
  messages : illisible une fois obfusqué, `Enum.name` reste intact), `keep-alive.yml` (cron quotidien : RPC `keep_alive()` de la
  migration `20261115090000_keep_alive.sql`, échec si ≠ 200 ; se réactive via `PUT …/enable`). Actions épinglées : checkout v7, flutter-action v2 (Flutter 3.50.0), setup-java v6
  (Temurin 21), upload v7 / download v8, action-gh-release v3. Secrets : `ENV_JSON`, `ANDROID_KEYSTORE_BASE64`,
  `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` — jamais lus ni affichés par Claude.
- Nouvelles versions (`features/updates/`) : `UpdateChecker` (API GitHub anonyme, dépôt public, 1×/jour,
  `update_check_enabled` / `update_checked_on`), fichier choisi par plateforme/ABI (`Abi.current()`), notice
  au démarrage **en release seulement** via `rootMessengerKey` (`app.dart`), section Paramètres → Mises à jour.
  Fixture réelle : `test/fixtures/github/release_appimagetool_1.9.1.json`.
- `SyncFailure.unavailable` : erreur 5xx (page non JSON → `PostgrestException.code` = statut HTTP), message
  « projet Supabase peut-être en pause ». `SyncFailure.serverOutdated` (v5 phase 46) : colonne ou table inconnue
  du serveur (`PGRST204` / `PGRST205`, ou `42703` / `42P01` de Postgres) = migrations Supabase de la version pas
  appliquées → « Le serveur de synchro n'est pas à jour… » ; le message PostgREST (nom de la colonne) va au journal,
  les modifications restent en attente. Test réel : `test/supabase/outdated_server_supabase_test.dart`.
- Rattachement auto d'un tome scanné (`features/collection/domain/series_matching.dart`) : titre de série
  normalisé (accents, ponctuation, qualificatifs entre parenthèses ignorés) ; une autre édition rejoint la série
  existante (recette 2026-11-19), mais d'un autre éditeur il faut aussi un auteur commun (`authorsCompatible`,
  inconnu accepté) ; l'éditeur (compatible = inclusion ou même premier mot significatif : Panini France / Panini
  comics) et le type départagent ensuite. Même règle de titre pour `CollectionRepository.findSeries` (import CSV,
  série complète, suggestions).
  Candidats : BnF 461$t, 225$a **seulement si numéroté ($v) et confirmé par le 461** (un 225 sans 461 est une
  collection d'éditeur : Folio junior, Tracts Gallimard, Poches Jouvence), titre et sous-titre du volume
  s'il est numéroté (pré-notice BnF sans 461 : 200 $a « Requiem (II), Finale » $h T. 04 $i « Jupiter's Legacy »).
  Sous-titre BnF purement générique (« roman », « nouvelles »…) ignoré.
  Sans correspondance → proposition de créer la série (`SeriesAttachment`). Rangement manuel (recette 2026-11-19) :
  tuile « Série » du formulaire (`series_attachment_tile.dart` → `series_picker_sheet.dart` : série existante du même
  type, nouvelle série nommée, ou aucune) ; `SeriesAttachment` scellée (`KeepSeries`, `AttachToSeries`,
  `CreateSeries`, `DetachSeries`) : `loadItemDraft` part de la série actuelle (supprimée → détaché, pas encore
  synchronisée → gardée) et `applyAttachment` applique le choix. Le type de la
  série trouvée prime sur le type de l'onglet.
- Confort magasin (phase 13) : vibrations par verdict (`scan/presentation/store/store_haptics.dart` :
  vraies vibrations à durées explicites via le canal `dev.dupe.dupe/vibration` de `MainActivity.kt`, permission
  `VIBRATE` — les constantes de `HapticFeedback` donnaient le même petit clic partout ; aussi pour la rafale ;
  `store_haptics_enabled`, déclenchées par `ref.listen` dans `StoreResultBanner` au verdict
  final), lampe torche (`camera_scanner_view.dart`), raccourci Android (`scan/data/app_shortcuts.dart`,
  quick_actions 1.1.1, icône `res/drawable/ic_shortcut_scan.xml`; `FakeAppShortcuts` injecté par `pumpApp`).
  Anti-doublon : `DetectionSpeed.noDuplicates` + `enqueue` qui refuse un ISBN déjà en file.
- Accès rapide (phase 19) : widget Android (`features/home_widget/`, `home_widget` 0.10.0, natif
  `DupeWidgetProvider.kt` + `res/layout/dupe_widget.xml`, couleurs dans `res/values/colors.xml` et
  `values-night/colors.xml` pour le thème sombre du système, lien `dupe://scan` routé par `openAppLink`, compteurs
  `HomeWidgetUpdater` regroupés 2 s) ; dictée (`features/search/data/voice_input.dart`, `speech_to_text`, Android +
  Windows seulement ; `presentation/voice_search.dart` ; ouvrir les résultats avec `context.go`, jamais `push`
  depuis l'écran de recherche : conflit de clés de pages) ; `domain/spoken_query.dart` + `french_numbers.dart`.
  `pumpApp` injecte `FakeHomeScreenWidget` et `FakeVoiceInput`. Tester un regroupement temporisé par un test
  unitaire (`ProviderContainer`, vraies attentes) : écrire en base après `pumpApp` bloque.
- Phase 20 : **couvertures hors ligne** (`CoverPrefetch`, `cover_prefetch.dart` : URL distinctes des items et
  séries non supprimés, photos via `ensureUserCover`, démarrage + reprise + changement de connexion, Wi-Fi seulement
  par défaut `cover_prefetch_enabled` / `cover_prefetch_wifi_only`, annulé par compteur de passage ; les
  adresses en échec sont journalisées avec leur cause, une seule fois par exécution de l'appli tant que leur nombre
  et la liste ne changent pas) ; connexion
  `core/network/network_status.dart` (`connectivity_plus`, `NetworkKind` unmetered/metered/none, règle « Wi-Fi seulement » `NetworkKind.allows`) ; Paramètres
  `covers/presentation/offline_covers_section.dart`. `pumpApp` injecte `FakeNetworkStatus` (aucune connexion par
  défaut) et `FakeCoverCache` (`test/helpers/fake_covers.dart`). **Stats de lecture** :
  `stats/domain/reading_stats.dart` (`volumesOf` partagé avec `collection_stats.dart`). Choisir « Lu » remplit
  `read_date` partout (puce, « lus jusqu'au tome N », formulaire) ; ne jamais inventer de date pour l'existant.
  **Partage des envies** : `wishlist/presentation/share/` (`WishFilter`, image = `RepaintBoundary` capturée,
  couvertures préchargées par `loadShareCovers`), `FileIo.shareText` (Android : partage ; PC : presse-papiers).
  Capturer une image en test widget : appui puis attente réelle dans `tester.runAsync`.
  « Compléter les couvertures manquantes » : `covers/data/missing_covers.dart` (`MissingCoversFill`, URL gardée
  seulement si `CoverCache.fetch` réussit ; remplace aussi une URL qui ne se télécharge pas, jamais une photo ;
  n'interroge pas la BnF, sans images : `MetadataAggregator.lookupIsbn(…, except:)`).
  Après l'ajout d'un tome N possédé : `offerPreviousVolumes` propose 1..N-1 manquants (snackbar, `persist: false`).
- Tests de Paramètres : la liste est longue ; une tuile peut être construite (cache) mais hors écran →
  `scrollUntilVisible` puis `ensureVisible` avant `tap` (`tapTile` de `backup_screens_test.dart`).
- `l10n/app_fr.arb` (template) → code généré dans `l10n/gen/`.
- `supabase/migrations/` : SQL du schéma + RLS.
- Suggestions (v4 phase 30, `features/recommendations/`) : profil local → BnF (`BnfProvider.searchByAuthor`) et
  AniList (`AniListProvider.neighbours`) via `SuggestionSources` (faux en test) → `rankSuggestions` (règles en tête
  du fichier) ; état `suggestionsProvider` (cache `suggestions_cache` 7 jours) ; refus synchronisés
  (`recommendation_feedback`, schéma v4).
- Série complète (v4 phase 37) : `BnfProvider.searchSeriesVolumes` (pages SRU) via `SeriesCatalogSource`
  (`series_completion_service.dart`, faux en test) → `buildCatalog` (éditions par éditeur, ISBN le plus bas par
  défaut) → `planCompletion` (complète / crée, jamais de doublon ni d'écrasement) → `completeSeries` (transaction).
  Écran `presentation/series_completion/` (route `<onglet>/serie-complete?titre=&serie=`), action groupée Qualité
  `SeriesIsbnFill` (`series_isbn_tile.dart`).
- Dédicaces (v4 phase 31, schéma v5) : champs `is_signed`… sur `items`, table synchronisée `item_photos`
  (`ItemPhotosRepository`, url `dupe-cover:` envoyée par `uploadPendingCovers`) ; formulaire
  `item_signing_fields.dart`, fiche `item/signing/` (galerie, plein écran), `SignedMark`, filtre
  `CompletionFilter.signed`. Archive complète : `backup/data/full_archive.dart` (zip `sauvegarde.json` + `photos/`).
- Sources v4 phase 32 : MangaDex (`providers/mangadex/`, couvertures françaises par tome, `mangaDexCoversProvider`,
  utilisé par `MissingCoversFill` après la recherche par ISBN) et MangaUpdates (`providers/mangaupdates/`,
  `SeriesMetadataProvider`, après AniList dans `SeriesLookup` pour les mangas). `SourceId.mangaUpdates` / `mangadex`.
- Nouveautés (v4 phase 33, schéma v6, `features/releases/`) : `ReleaseChecker` (démarrage, 1×/jour, Wi-Fi par
  défaut ; sur Android aussi en tâche de fond, appli fermée : `release_background.dart`, WorkManager toutes les 12 h,
  réseau requis, Wi-Fi si demandé, batterie pas faible, même `runIfDue` dans son propre `ProviderContainer` et sa
  propre connexion à la base (`runReleaseTask`) ; replanifiée au démarrage et à chaque changement de réglage par
  `ReleaseSettings.scheduleBackground`, annulée si les nouveautés sont coupées ; `busy_timeout` SQLite de 5 s pour
  les écritures simultanées ; `FakeReleaseBackground` en test ; dernier passage `BackgroundRun` (`releases_background_last` :
  date, `checked` / `skipped` / `failed`, nombre) affiché sur Android dans Paramètres → Nouveautés) → séries suivies via `SeriesCatalogSource` + `nextVolumes`, auteurs suivis via `SuggestionSources` +
  `newBooks` → `ReleasesRepository.addIfNew` (id UUID v5 de la clé, une alerte par clé ou ISBN) →
  `ReleaseNotifications`. Premier passage d'une série ou d'un auteur : seulement les sorties de l'année et de l'an
  dernier (`isRecentRelease`, l'année de la notice), puis référence (relevés locaux `releases_base_*`,
  `releases_seen_*` = ISBN + clés d'œuvre `workKey` : une réédition d'une œuvre vue ou possédée n'est pas une
  nouveauté ; `release_author_check.dart`). Passage automatique : 12 séries à tour de rôle ; « Vérifier maintenant »
  (`run(all: true)`) : toutes ; `closeOwned` passe « ajoutée » les alertes déjà en collection. Écran
  `/plus/nouveautes`, réglages `ReleaseSettingsSection`, cloche `FollowAuthorButton`.
- Lectures en ligne (v6 phase 49, schéma v8, `features/online/`) : table synchronisée `online_reads` (migration
  Supabase `20261206120000_online_reads.sql`), hors collection (ni ISBN, ni prix, ni prêt). Domaine :
  `parseChapterFromShare` (`domain/chapter_share.dart` : numéro seulement après un mot de chapitre — chapitre,
  chapter, ch, c, épisode, ep, `episode_no=` —, cherché dans le chemin puis la requête de l'adresse, puis le titre ;
  jamais une année, une saison ou un identifiant), `seriesPatternOf` (motif appris : hôte sans `www.` + chemin
  jusqu'au chapitre), `checkAdvance` (`chapter_rules.dart` : numéro absent, recul ou saut > 20 → confirmation).
  Partage Android : `ShareActivity.kt` (cible `SEND text/plain`, relais ouvert dans la tâche de l'appli qui partage,
  qui passe le texte à `MainActivity` avec `FLAG_ACTIVITY_NEW_TASK | SINGLE_TOP` : un seul moteur Flutter) →
  `MainActivity` garde le partage et appelle `shared` sur le canal `dev.dupe.dupe/share`, Dart le prend par `take`
  (`data/share_receiver.dart`, `ShareReceiver`, aucun package). `presentation/online_inbox.dart` (lancé par
  `app.dart`) : partage → `handleSharedPage` (adresse connue, chapitre suivant → mise à jour + « Annuler »,
  `persist: false`) sinon écran `/plus/en-ligne/partage` (`SharedChapterScreen`, extra `ShareToConfirm` : créer ou
  associer, le motif est alors appris). PC : `AppLifecycleListener.onResume` lit le presse-papiers si le réglage
  `online_clipboard_offer` est actif (défaut non, menu de la liste) ; jamais en arrière-plan. Chapitres parus :
  `MangaUpdatesProvider.latestChapter` (`latest_chapter` de `/series/{id}`, fixture réelle
  `series_omniscient_reader.json`), sur demande seulement (« Vérifier les chapitres parus »), via `ChapterSource`
  (`mangaUpdatesSourceProvider` partagé avec `SeriesLookup` : même limiteur). Fiche série :
  `SeriesOnlineProgress`. Tests : `pumpApp` injecte `FakeShareReceiver`, `FakeChapterSource`, presse-papiers
  (`clipboard:`), `test/helpers/fake_online.dart`.
- Compte (v4 phase 34) : confirmation d'inscription et mot de passe oublié par **code à 6 chiffres** de l'e-mail
  Supabase (`verifyOTP` signup / recovery, `{{ .Token }}` dans les modèles d'e-mail, qui exige un SMTP) **ou lien de
  l'e-mail collé** (`emailLinkToken` → `verifyOTP(tokenHash:)`) : `SyncAuth.confirmSignUp`,
  `resendConfirmation`, `sendPasswordReset`, `resetPassword` ; écrans `sign_in_screen.dart` (champ du code) et
  `reset_password_screen.dart` (`/connexion/mot-de-passe-oublie`). Pas de lien profond.
