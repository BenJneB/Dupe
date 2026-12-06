# Dupe — Plan v5

> Suite de `PLAN_V4.md` (rédigé le 2026-12-02 à partir d'une revue du projet proposée par l'assistant). Les
> conventions de `CLAUDE.md` restent valables sans exception : une phase à la fois, arrêt en fin de phase, fichiers
> < 250 lignes, textes dans `app_fr.arb`, jamais de lecture de `env.json`, jamais de connexion au Supabase distant,
> l'assistant stage et propose un message de commit conventionnel, l'utilisateur committe.
>
> Comme les plans précédents, ce fichier sert d'**état du projet** : mettre à jour le tableau de la section 3 et
> ajouter un bilan « Réalisé / Écarts / Non vérifié » sous chaque phase terminée.

## 1. Objectif de la v5

Fiabiliser avant une 1.0 plutôt qu'ajouter des fonctions : vérifier en réel ce qui peut faire perdre des données,
rendre visibles les pannes silencieuses, puis trois ajouts utiles au quotidien (doublons, inventaire, clavier sur
PC) et des nettoyages.

## 2. Principes transverses

- **Aucun changement de schéma** prévu (ni local ni Supabase) : aucune migration à appliquer par l'utilisateur.
  Si une phase en exige finalement une, s'arrêter et demander avant (procédure complète de `CLAUDE.md`).
- **Aucun nouveau package ni nouvelle source réseau** sauf accord explicite ; réutiliser `image`, le scan, la rafale
  et l'écran Qualité existants.
- Chaque phase ajoute ses tests manuels à `TESTS_MANUELS.md` (préfixes indiqués par phase) et met à jour
  `docs/ARCHITECTURE.md`.
- **Idées déjà refusées, à ne pas reproposer** : fusion de séries, emplacements, budget, état d'une série,
  annulation d'un traitement en lot, « Ton année en livres », PWA, livres numériques (pour le moment), cote
  automatique, partage de collection, IA externe, notifications poussées par serveur, suivi d'erreurs externe.

## 3. État des phases

| Ordre | Phase | Sujet | État | Tests auto | Vérifié en réel |
|---|---|---|---|---|---|
| 1 | 39 | Journal de la tâche de fond visible | ✅ fait (2026-12-02) | oui | non (`BG-*`) |
| 2 | 40 | Sauvegardes vérifiées | ✅ fait (2026-12-02) | oui | en partie (`BV-01` .zip / PC restants) |
| 3 | 41 | Doublons probables (Qualité) | ✅ fait (2026-12-02) | oui | téléphone OK (PC restant) |
| — | 42 | Mode inventaire | idée pour plus tard (décision du 2026-12-02) | — | — |
| 4 | 43 | Raccourcis clavier sur PC | ✅ fait (2026-12-05) | oui | non (`KB-*`) |
| 5 | 44 | Performances sur une grosse collection | ✅ fait (2026-12-05) | oui | téléphone (profil, collection générée) |
| 6 | 45 | Même couverture servie par deux sources | ✅ fait (2026-12-06) | oui | non (`RC-01`) |
| 7 | 46 | Serveur Supabase pas à jour : message clair | ✅ fait (2026-12-06) | oui (+ Supabase local) | — |
| 8 | 47 | Nettoyages (identifiants de tests, fichiers longs, MangaDex 1.1, accessibilité) | ✅ fait (2026-12-06), sauf « au choix » | oui | non (`AX-*`) |
| 9 | 38 + 35 | Recette : express d'abord, puis complète (v3, v4, v5) | **à la toute fin** (décision du 2026-12-02) | — | — |

L'ordre suit le risque : d'abord ce qui protège les données (39-40), puis ce qui sert au quotidien (41-43), enfin
le confort technique (44-47). Il reste ajustable ; chaque phase est indépendante des autres.
**Décision de l'utilisateur (2026-12-02)** : toute la recette (express 38 et complète 35) se fait **à la toute fin**,
après la phase 47 ; la correction des identifiants de tests en double passe dans les nettoyages (47).

## 4. Phases

### Phase 38 — Recette express (à la toute fin, avant la recette complète 35)
La v4 est presque entièrement « non vérifiée en réel ». Plutôt que d'attendre la recette complète (phase 35),
dérouler d'abord les quelques tests dont l'échec ferait perdre des données ou passerait inaperçu.
- **Préparé par l'assistant** : une section « Recette express » en tête de `TESTS_MANUELS.md`, 20-30 min, qui
  renvoie aux identifiants existants, triés par gravité :
  1. Archive complète restaurée sur une installation propre (dédicaces `SG-03`, puis photos et lignes supprimées).
  2. Synchro téléphone ↔ PC après les migrations de la v4 (titre de tome, dédicaces, alertes, refus de couvertures).
  3. Sauvegarde « avant import CSV » puis « Revenir à cette sauvegarde » (`B-04`).
  4. Nouveautés appli fermée sur le téléphone (`AL-03`, Xiaomi : autorisation de démarrage automatique).
  5. Compte : code ou lien de l'e-mail (`K2-01`, `K2-02`).
- **Exécuté par l'utilisateur** : chaque échec rapporté est reproduit par un test automatisé si possible, puis
  corrigé (même règle que les recettes précédentes).

*Critère : les cinq points passent sur le vrai téléphone et le vrai PC, ou leurs échecs sont corrigés.*

### Phase 39 — Journal de la tâche de fond
Écart de la phase 33 : le journal de la tâche WorkManager reste en mémoire, ses erreurs n'apparaissent jamais
dans l'écran Journal. Une panne des nouveautés sur Android est donc muette.
- La tâche écrit dans son propre fichier `dupe_log_bg.jsonl` (même format, même compactage, jamais le même fichier
  que l'appli : deux moteurs ne doivent pas écrire le même fichier).
- L'écran Journal fusionne les deux fichiers par date, entrées de la tâche marquées (« tâche de fond »). Copier,
  partager et vider portent sur les deux.
- Dernier passage de la tâche (date, résultat) affiché dans Paramètres → Nouveautés.
- Tests : écriture par `runReleaseTask` avec un faux dossier, fusion et ordre, vider ; jamais de secret
  (`hideSecret`). Tests manuels : `BG-*`.

*Critère : une erreur provoquée dans la tâche de fond apparaît dans l'écran Journal au démarrage suivant.*

**Bilan (2026-12-02)**
- **Réalisé** :
  - `AppLog` : la tâche de fond s'attache à `dupe_log_bg.jsonl` (`runReleaseTask(logFile:)`, chemin donné par
    `releaseTaskDispatcher`), écrit « Background check: N new » quand elle vérifie et attend ses écritures avant de
    finir (`flush`). L'appli lit ce fichier sans l'écrire (`watchBackground` dans `main.dart`, `reloadBackground`
    à l'ouverture du Journal), fusionne les deux listes par date (ordre de chacune gardé), marque les entrées
    (`LogEntry.background` : « · tâche de fond » à l'écran, `[source, background]` dans le texte copié / partagé) ;
    « Vider » vide aussi le fichier de la tâche. `LogEntry` sorti dans `log_entry.dart` (fichier < 250 lignes).
  - `ReleaseChecker.runIfDue` renvoie le nombre de nouveautés (null : rien vérifié) et `lastFailed` ;
    `BackgroundRun` (`releases_background_last` dans `app_settings`, local) : date, `checked` / `skipped` /
    `failed`, nombre. Paramètres → Nouveautés, Android seulement : tuile « Dernier passage appli fermée ».
  - Bug trouvé par les tests et corrigé : « Copier » / « Partager » n'exportaient que les entrées de l'appli.
    Autre correction : `clear()` attendait toujours les écritures, une future née dans la zone d'un test
    précédent (global créé au premier accès) → blocage en test ; il n'attend plus que s'il a écrit.
  - Tests : `app_log_test.dart` (fusion et marque, relecture, fichier absent, vider), `release_background_test.dart`
    (résultat gardé : vérifié puis rien à faire, échec, aller-retour du texte, fichier de journal écrit),
    `journal_screen_test.dart` (entrées marquées à l'écran, tuile de Paramètres). 403 tests verts, builds Linux et
    APK OK.
- **Écarts** : « Vider » pendant que la tâche écrit peut perdre ses dernières entrées ou en laisser (deux moteurs,
  pas de verrou ; fenêtre de quelques millisecondes). La tuile ne se met pas à jour en direct si la tâche passe
  pendant que Paramètres est ouvert (relu à la prochaine ouverture). Les passages « rien à faire » ne sont pas
  journalisés (seulement gardés pour la tuile) pour ne pas remplir le journal deux fois par jour.
- **Non vérifié** : sur le téléphone, appli fermée (`BG-01` à `BG-03`, avec `AL-03`).
- **Ajout (2026-12-02, question de l'utilisateur)** : dans Qualité, « Vérifier le nombre de tomes des séries »
  ouvrait une page avec un bouton « Lancer », contrairement aux autres actions automatiques. Désormais elle se lance
  dans sa tuile (`VolumeCountsTile`, progression, échecs) ; les totaux trouvés attendent dans une entrée « Nombres de
  tomes proposés (N) » sous les compteurs (comme « Couvertures proposées »), qui ouvre la liste à cocher
  (validation gardée : AniList donne les tomes japonais). Test : `series_total_test.dart` ; réel : `U-07`.

### Phase 40 — Sauvegardes vérifiées
Les sauvegardes automatiques et manuelles ne sont jamais relues : un fichier tronqué ne se découvre qu'au moment
d'en avoir besoin.
- Après chaque écriture (`BackupStore`, archive complète) : relire le fichier, le décoder, compter les lignes par
  table et les comparer à ce qui a été écrit ; pour l'archive, vérifier que chaque photo référencée est dans le zip.
  Échec → journal + message, et la sauvegarde ratée ne fait pas tourner la rotation (les 8 bonnes restent).
- Paramètres → Sauvegardes : chaque sauvegarde affiche son nombre de livres / séries ; action « Vérifier un
  fichier… » (`FileIo`) qui fait le même contrôle sur un fichier choisi, sans rien restaurer.
- Tests : fichier tronqué, JSON invalide, photo manquante dans le zip, rotation préservée. Tests manuels : `BV-*`.

*Critère : un fichier de sauvegarde coupé en deux est signalé comme invalide, sans toucher à la collection.*

**Bilan (2026-12-02)**
- **Réalisé** :
  - `backup/data/backup_check.dart` : `summarizeBackup` (lignes par table, livres / séries / prêts non supprimés,
    date ; fichier tronqué ou étranger → `BackupFormatException`), `verifyReadBack` (copie identique à ce qui a été
    écrit), `summarizeArchive` (zip décodé avec vérification CRC, `sauvegarde.json` lisible, photos du zip et photos
    de la collection absentes du zip).
  - `AutoBackups.create` relit chaque sauvegarde automatique : copie différente ou illisible → journal, fichier
    supprimé, `BackupVerifyException`, et **pas d'élagage** (les 8 bonnes restent). Import CSV et restauration
    s'arrêtent alors comme avant (message existant) ; hebdomadaire ratée → message au démarrage. Le nom porte aussi
    le nombre de séries (`…_<livres>_<séries>.json`, anciens noms encore lus).
  - Exports JSON et archive complète relus **en mémoire** avant d'être enregistrés / partagés (archive : toutes les
    photos annoncées présentes dans le zip).
  - Paramètres → **« Vérifier un fichier de sauvegarde »** (JSON ou zip) : dialogue date, ouvrages · séries · prêts,
    photos et photos manquantes ; rien n'est restauré. Écran des sauvegardes automatiques : nombre de séries, action
    **« Vérifier les sauvegardes »** (icône lisible / illisible par fichier, « N sur M lisibles »).
  - Tests : `backup_check_test.dart` (résumé, fichier tronqué / étranger, disque qui tronque → rien gardé ni élagué,
    anciens noms, archive : photos manquantes, zip tronqué), `backup_check_screens_test.dart` (dialogue, fichier coupé,
    sauvegarde automatique abîmée signalée). 411 tests verts, builds Linux et APK OK.
- **Écarts** : les fichiers exportés sont vérifiés avant de quitter l'appli, pas après (Android passe par la feuille
  de partage : l'appli ne sait pas où le fichier est écrit) ; « Vérifier un fichier » le fait après coup. Le nombre
  de séries n'est pas affiché quand il vaut zéro. Pas de vérification automatique des anciennes sauvegardes à
  l'ouverture de l'écran (lecture de chaque fichier) : seulement à la demande.
- **Non vérifié** : sur le téléphone et le PC (`BV-01` à `BV-03`).
- **Recette (2026-12-05, téléphone piloté par l'assistant via adb)** : `BV-02`, `BV-03` OK ; `BV-01` OK pour un
  JSON (les comptes excluent les lignes supprimées) ; reste l'archive .zip et le PC.

### Phase 41 — Doublons probables
L'écran Qualité ne repère pas les doublons créés par erreur (import CSV puis scan, double saisie).
- Nouveau compteur dans Qualité (`QualityIssue.probableDuplicate`) : même ISBN porté par deux livres, ou même
  tome (`VolumeNumber.key`) d'une même série en double **sans** être des exemplaires voulus (éditeurs ou ISBN
  différents = autre édition, écartée).
- La liste ouvre les deux fiches côte à côte ou l'une après l'autre ; action « Supprimer celui-ci » (suppression
  logique avec « Annuler »), « Ce sont deux exemplaires » (mémorisé localement dans `app_settings`, pour ne plus
  le proposer). **Pas de fusion automatique** (la fusion de séries a été refusée ; on reste au signalement).
- Tests : `collection_quality_test.dart` (cas doublon / exemplaire / autre édition), parcours widget. Tests
  manuels : `DB-*` sur la vraie collection.

*Critère : un tome importé deux fois apparaît dans « Doublons probables » et disparaît après suppression.*

**Bilan (2026-12-02)**
- **Réalisé** :
  - `quality/domain/duplicates.dart` : `findDuplicates` regroupe les livres non supprimés de même ISBN, et les tomes
    d'une même série de même numéro (`VolumeNumber.key` : « 07 » = « 7 ») sauf s'ils ressemblent à deux éditions
    (deux ISBN différents, ou deux éditeurs différents, casse et espaces ignorés) ; plus ancien en tête ; un groupe
    contenu dans un plus grand (même ISBN **et** même tome) n'est montré qu'une fois. Les envies comptent aussi (une
    envie d'un livre déjà possédé est un doublon).
  - Qualité : compteur « Doublons probables » (`QualityIssue.probableDuplicate`, nombre de groupes) ; sa liste
    (`duplicates_list.dart`) montre une carte par groupe (raison : « Même ISBN … » ou « Même tome » ; statut,
    éditeur, ISBN, date d'ajout de chaque livre, appui = fiche) ; « Supprimer celui-ci » (suppression logique,
    « Annuler ») ; « Ce sont des exemplaires voulus » (`IgnoredDuplicates`, `app_settings`). Pas de fusion.
  - Tests : `duplicates_test.dart` (ISBN, « 07 » = « 7 », éditions écartées, groupe unique, groupes ignorés et
    nouvel exemplaire, compteur), `duplicates_screen_test.dart` (supprimer, annuler, exemplaires voulus) ;
    `quality_screens_test.dart` adapté (interrupteur plus bas : `tapTile`). 418 tests verts, builds Linux et APK OK.
- **Écarts** : « exemplaires voulus » reste **local** (pas synchronisé : il faudrait une colonne ou une table) ;
  un groupe à trois tomes peut réunir deux éditions différentes autour d'un tome sans ISBN ni éditeur (il peut être
  l'un ou l'autre) ; pas de détection des livres hors série de même titre sans ISBN (trop de faux positifs).
- **Non vérifié** : sur la vraie collection (`DB-01` à `DB-03`).
- **Recette (2026-12-05, téléphone piloté par l'assistant via adb)** : `DB-01` OK (0 doublon sur la vraie
  collection) ; `DB-02` et `DB-03` OK sur le téléphone avec un exemplaire créé exprès (Gokurakugai tome 6, gardé
  pour la vérification sur le PC). Constat : « Ajouter un exemplaire » crée une copie sans ISBN, même éditeur,
  aussitôt signalée en doublon (il faut répondre « exemplaires voulus »).
- **Corrections (2026-12-05, échec de `U-07`)** : le bouton Scanner du shell couvrait « Appliquer » (et
  « Compléter par scan » de la liste sans ISBN) → masqué sur ces écrans (`navigation_test.dart`) ; un total
  inférieur au plus haut tome de la série n'est plus proposé (Everdark : 6 sur MangaUpdates, 7 possédés ;
  `series_total_test.dart`) ; textes citant aussi MangaUpdates. Revérifié sur le téléphone.
- **Ajout (2026-12-05, demande de l'utilisateur)** : dans Qualité, les compteurs à 0 sont masqués (comme
  « Couvertures proposées ») ; « Rien à corriger » quand tous le sont (`quality_screens_test.dart`). Vu sur le
  téléphone. Recette : forcer la tâche de fond par `cmd jobscheduler run` ne l'exécute pas sur ce Xiaomi (WorkManager
  croit l'appli arrêtée de force et replanifie) → `BG-*` restent à faire sur une journée.

### Phase 42 — Mode inventaire (idée pour plus tard)
> **Décision de l'utilisateur (2026-12-02)** : gardée comme idée, pas au programme de la v5.

Vérifier physiquement sa collection : scanner une étagère, voir ce qui manque.
- Depuis une série, un auteur, un type (onglet) ou toute la collection : « Faire l'inventaire ». Scan en continu
  (caméra sur Android, douchette ou champ sur PC), réutilise la rafale sans rien ajouter à la collection.
- Pendant le scan : compteur « 12 / 40 retrouvés » ; un ISBN inconnu de la collection est listé à part (« pas dans
  la collection » → proposer de l'ajouter ensuite).
- À la fin : liste des livres possédés **non scannés**, en excluant ceux prêtés (prêt en cours) ; pour chacun,
  « Je l'ai prêté » (ouvre le prêt), « Je ne l'ai plus » (statut possédé retiré, confirmation), « Il n'a pas
  d'ISBN » (renvoie vers la complétion par scan de la phase 22). Les livres sans ISBN sont listés à part, à cocher.
- Inventaire en cours gardé en mémoire seulement (pas de table) : quitter l'écran l'abandonne, avec confirmation.
  Aucune notion d'emplacement (refusée).
- Tests : calcul des manquants (prêtés exclus, exemplaires, sans ISBN), parcours widget avec `typeCode`. Tests
  manuels : `IN-*` sur une vraie étagère.

*Critère : sur une série de 10 tomes dont un est absent de l'étagère, l'inventaire désigne exactement ce tome.*

**Variante : photo d'une étagère (idée de l'utilisateur, 2026-12-02, pour plus tard)** : photographier une étagère
et voir quels livres sont **déjà dans la collection** et lesquels **restent à scanner**, sans les sortir un par un.
- Piste : reconnaissance de texte **sur l'appareil** (ML Kit Text Recognition, Android, comme le scanner de
  documents déjà utilisé ; jamais de service externe) sur les tranches, puis rapprochement avec les titres de séries
  et numéros de tomes de la collection (`series_matching`, `VolumeNumber.key`) ; résultat dessiné sur la photo
  (vert : connu, orange : à scanner, gris : illisible).
- **Faisabilité incertaine, à prototyper avant de promettre** : texte vertical ou en japonais sur les tranches,
  titres tronqués ou stylisés, reflets, numéro seul sans titre. Les tranches ne portent pas d'ISBN : la photo
  ne remplace pas le scan, elle dit seulement lesquels scanner. Repli sur PC : photo importée, même traitement si
  la reconnaissance y est disponible (sinon Android seulement).

### Phase 43 — Raccourcis clavier sur PC
Aucun raccourci aujourd'hui (pas de `Shortcuts` dans le code) alors que Linux et Windows sont des cibles.
- Globaux : Ctrl+F (recherche), Ctrl+N (ajouter un livre dans l'onglet courant), Ctrl+1…5 (onglets), Échap (retour),
  F5 (synchroniser si connecté).
- Scan sur PC : champ ISBN focalisé à l'ouverture et après chaque code (douchette sans souris) ; Entrée valide.
- Fiche : Suppr (supprimer, avec la confirmation existante), Ctrl+E (modifier).
- Aide : « Raccourcis clavier » dans Plus → À propos (liste), ou Ctrl+/.
- Seulement hors Android (`defaultTargetPlatform`) ; jamais actifs pendant la saisie dans un champ texte (sauf Échap).
- Tests : `TargetPlatformVariant.only(TargetPlatform.linux)`, `sendKeyEvent`. Tests manuels Windows : `KB-*`.

*Critère : sur PC, ajouter dix livres à la douchette et naviguer entre onglets sans toucher la souris.*

**Bilan (2026-12-05)**
- **Réalisé** :
  - `app/keyboard/keyboard_shortcuts.dart` (`KeyboardShortcuts`, dans `MaterialApp.builder`, autour du navigateur) :
    Ctrl+F (recherche), Ctrl+N (nouvel ouvrage du type de l'onglet affiché, rien dans Plus ni sur les pages plein
    écran), Ctrl+1…5 et pavé numérique (onglets), Échap (`Navigator.maybePop` du focus : page, fenêtre ou menu ;
    rien sur la racine d'un onglet ; les gardes de formulaire s'appliquent), F5 (`syncNow`, sans effet déconnecté),
    F1 ou Ctrl+/ (aide). Linux et Windows seulement (`keyboardShortcutsEnabled`) ; pendant une saisie
    (`isTyping` : focus dans un `EditableText`), seule Échap agit.
  - `PageShortcuts` (`app/keyboard/page_shortcuts.dart`) : raccourcis d'un écran, qui prend le focus. Fiche :
    Suppr (confirmation existante) et Ctrl+E, dans `item_detail_frame.dart` (barre d'actions sortie de la fiche,
    qui repasse sous 250 lignes).
  - Scan sur PC : le champ ISBN reprend le focus après le choix du mode ou du type (`CodeEntryField.focusNode`),
    il l'avait déjà à l'ouverture et après chaque code.
  - Aide : `shortcuts_help_dialog.dart`, aussi depuis Plus → À propos → « Raccourcis clavier » (PC seulement).
  - Tests : `test/app/keyboard/keyboard_shortcuts_test.dart` (6). Tests manuels `KB-01` à `KB-04`.
- **Écarts** : Ctrl+N ne pré-remplit pas la série depuis une page de série ; choisir le mode du scan au clavier
  passe par Tab (le champ reprend ensuite le focus) ; pas de vérification dans la vraie appli sur PC (pas d'outil
  pour piloter le clavier sous Wayland ici).
- **Non vérifié** : sur le PC Linux et sous Windows, clavier AZERTY (Ctrl+1 sans Maj), douchette (`KB-*`).

### Phase 44 — Performances sur une grosse collection
Les compteurs des séries sont recalculés en Dart sur toute la collection (`VolumeGrid.compute`) à chaque écriture.
- Test de charge (unitaire, base en mémoire) : 5 000 tomes, 400 séries ; mesurer le calcul des entrées de
  l'onglet, de Qualité, des statistiques et de « Que lire maintenant ? ». Seuils généreux (le test sert de garde
  contre une régression d'un ordre de grandeur, pas de chronomètre).
- Si un seuil est dépassé : calcul incrémental par série ou isolate, à décider avec l'utilisateur selon le bilan.
- Profil réel : `flutter run --profile` sur le téléphone avec une collection générée (outil `tool/`, jamais
  la vraie base), défilement de l'onglet et ouverture d'une grosse série.

*Critère : un test échoue si le calcul de l'onglet dépasse le seuil retenu ; le bilan donne les temps mesurés.*

**Bilan (2026-12-05)**
- **Réalisé** :
  - Générateur `test/helpers/large_collection.dart` : 400 séries, 5 000 tomes (longue traîne : la plus grosse,
    « Grande série », a 170 exemplaires), 300 livres hors série, exemplaires en double, envies, tous les statuts de
    lecture ; déterministe. Jamais la vraie base.
  - Test de charge `test/features/collection/large_collection_test.dart` (3 tests). Temps mesurés (meilleur de 5,
    VM JIT de `flutter test`, PC) et seuils retenus :

    | Calcul | Mesuré | Seuil |
    |---|---|---|
    | Entrées des 4 onglets (Dart seul) | 20 ms | 250 ms |
    | Qualité (dont doublons) | 4-5 ms | 250 ms |
    | Statistiques (collection + lecture) | 7-8 ms | 250 ms |
    | « Que lire maintenant ? » | 3 ms | 250 ms |
    | Grille de la plus grosse série | 0,1 ms | 20 ms |
    | Onglet Mangas lu en base + compteurs | 38-41 ms | 1 s |
    | Même onglet, de l'écriture au nouvel affichage | 58-65 ms | 1 s |

    Aucun seuil approché : **ni calcul incrémental ni isolate** (la décision prévue n'a pas lieu d'être).
  - Profil réel sur le téléphone (Xiaomi, mode profil) : `integration_test/large_collection_perf_test.dart`
    (`watchPerformance`, base en mémoire générée) via `flutter drive --profile --no-dds` + `test_driver/`.
    Défilement de l'onglet Mangas (255 images) : build moyen 2,2 ms, 99e centile 7,7 ms, pire 8,4 ms, **aucune image
    manquée**. Ouverture de « Grande série » puis défilement de sa grille (100 images) : moyenne 2,1 ms mais **une
    image de 103 ms** (et 26 ms, 18 ms) à l'ouverture, 3 images manquées, puis fluide.
  - Build Android **profile** sous l'identifiant `dev.dupe.dupe.profile` (« Dupe profil », `androidComponents` dans
    `build.gradle.kts`, libellé du manifeste en `${appLabel}`) : installé à côté de la vraie appli. Outil
    `tool/large_collection_backup_test.dart` : sauvegarde générée à restaurer dans « Dupe profil » (fait une fois sur
    le téléphone : 5 300 ouvrages restaurés). Test manuel `PF-01`.
- **Écarts** :
  - À-coup à l'ouverture d'une très grosse série : il ne venait pas du calcul (grille : 0,1 ms) mais de la
    construction de toutes les pastilles d'un coup (`Wrap` dans un `ListView`). **Corrigé à la demande de
    l'utilisateur (2026-12-05)**, par étapes, chacune mesurée sur le téléphone (« Grande série » : ouverture puis
    trois défilements de la grille) :

    | Version | Pire image | 99e centile | Images manquées | Image par nouvelle ligne |
    |---|---|---|---|---|
    | Avant (`Wrap`, tout construit) | 103 ms | 25 ms | 3 | — |
    | Lignes via `SliverLayoutBuilder` | 73 ms | 41 ms | 6 | 11-14 ms (tout reconstruit à chaque image) |
    | `SliverGrid` + délégué de cellules | 74 ms | 23 ms | 5 | 5-7 ms |
    | + pastille sans `Material` propre (`Ink`) | 74 ms | 17 ms | 2 | 4-9 ms |
    | + réglage « tomes en liste » lu par `select` | 73 ms | 18 ms | 2 | 6-9 ms |
    | + ouverture progressive, 2 lignes par image | 37 ms | 21 ms | 2 | 6-9 ms |
    | **+ ouverture progressive, 1 ligne par image** | **28 ms** | **16 ms** | 2 | 6-9 ms |

    Les 2 images manquées restantes : l'appui (16 ms) et la première image de la page (28 ms : en-tête et première
    ligne). `select` : le chargement du réglage « tomes en liste » reconstruisait toute la page juste après la
    première image (17 ms → 1 ms). Ouverture progressive (`_VolumeGridSliverState`) : une ligne (7 pastilles) de
    plus par image (~10 ms chacune) jusqu'à la série entière, caché dans l'animation d'ouverture ; les cellules déjà
    construites sont rendues telles quelles (cache vidé à toute autre reconstruction : données, thème, réglage),
    sinon chaque image reconstruirait tout ce qui est à l'écran. Page série en `CustomScrollView`
    (`VolumeGridSliver`, `VolumeListSliver`, en-tête `series_header.dart`, pastille `volume_pastille.dart`,
    `Material` transparent découpé pour l'`Ink`) ; la grille passe à des colonnes régulières (cellule 52, 84 avec
    titres), une pastille plus large rétrécit. Test `big_series_test.dart` (3). Non vérifié à l'œil sur le téléphone
    (`PF-01`) : l'apparition ligne par ligne pendant l'animation et le nouvel alignement.
  - **Revue de code et nettoyage avant commit (2026-12-05)** : cache des cellules vidé sur changement réel (réglage
    ISBN pendant l'ouverture : les premières pastilles gardaient l'ancien état ; test), titres calculés une fois par
    grille (et non à chaque image d'ouverture), repeinte des `Ink` quand la grille bouge sans défilement, hauteur du
    titre calculée avec son vrai style (grande police Android), ouverture progressive arrêtée à 210 pastilles.
    Hors phase 44, corrigés aussi : groupe de doublons ignoré qui faisait réapparaître ses sous-groupes (phase 41,
    2 tests), « Vérifier » des sauvegardes automatiques qui comptait d'anciennes sauvegardes et archive mal typée
    qui plantait au lieu d'être déclarée illisible (phase 40, 1 test). Écartés : un `Material` par pastille (≈ 28 %
    plus cher, mesuré sur l'hôte) au lieu de l'`Ink` ; un simple drapeau « en croissance » pour le cache (c'est la
    version qui laissait des pastilles périmées).
  - Le temps de rasterisation n'est pas mesuré par `watchPerformance` ici (0 ms rapporté) ; pas de couvertures
    dans la collection générée (URL inexistantes, image de repli) : le coût des images n'est pas mesuré.
  - Test d'intégration sauté hors mode profil (en CI) : en debug ses temps n'ont pas de sens et il frôle le délai
    de 30 s (26 s sous Linux). `flutter drive` exige `--no-dds` pour `watchPerformance`, et MIUI demande de valider
    chaque installation par USB (validée à distance par uiautomator ici).
  - Un seuil à 10× ne détecte pas forcément une boucle quadratique légère (5 300² opérations simples ≈ 100 ms) ;
    il attrape les vraies régressions d'ordre de grandeur.
- **Non vérifié** : PC Linux / Windows en mode profil ; ressenti à la main dans « Dupe profil » (`PF-01`).

### Hors plan — retours du téléphone (2026-12-05)
- **Réalisé** :
  - Numéros de tome en chiffres romains (« Tome I » de la BnF, Oneira) : `VolumeNumber.asInt` lit I à XXXIX, le tome
    rejoint sa case au lieu d'apparaître à part (« Tome 1 manquant » + « Tome I ») ; l'import BnF enregistre « 1 ».
    L, C, D, M seuls, minuscules et « HS I » restent des libellés. Tests (numéros, grille, BnF).
  - « Changer d'onglet » (demande de l'utilisateur : les sources ne savent pas classer manga / BD / comic) : bouton
    de la fiche et menu de la série ; un tome emmène sa série et ses alertes de nouveautés, fusion avec la série du
    même titre de l'onglet cible ; un livre hors série part seul. Tests (3 unitaires, 3 widget).
- **Écarts** : un tome seul ne peut pas quitter sa série pour un autre onglet (le type est celui de la série) ;
  les alertes déjà fermées gardent leur ancien onglet (sans effet).
- **Non vérifié** : sur le téléphone (`OT-01`), et la synchro du changement vers un autre appareil.

### Phase 45 — Même couverture servie par deux sources
Limite notée le 2026-11-20 : une image refusée chez Google Books peut revenir via Open Library (clé
`coverImageKey` différente).
- Empreinte du **contenu** de l'image (hachage perceptuel dHash 64 bits, package `image` déjà présent, calcul en
  isolate) sur le fichier du cache ; refus comparés par distance de Hamming (seuil à régler sur des fixtures).
- Les empreintes refusées s'ajoutent aux clés de `items.refused_covers` (même liste JSON, préfixe `dhash:`) :
  synchronisées sans migration ; les anciennes versions ignorent une clé qu'elles ne connaissent pas (à vérifier
  dans le bilan).
- Tests : fixtures réelles d'une même couverture chez Google Books et Open Library (récupérées par curl, clé
  Google Books récupérée par l'utilisateur), images différentes non confondues.

*Critère : une couverture refusée ne revient pas depuis l'autre source ; une autre couverture reste proposée.*

**Bilan (2026-12-06)**
- **Réalisé** :
  - `covers/domain/cover_hash.dart` : dHash 64 bits (package `image`, marge uniforme retirée, gris, 9×8 par
    moyenne), calculé en isolate ; clé `dhash:<16 hex>` ; même image si distance de Hamming ≤ 10.
  - `CoverCache.bytes(url)` (fichier du cache, `FakeCoverCache.images` en test) ; `proposeCover` calcule l'empreinte
    après le téléchargement et saute une image proche d'une empreinte refusée ; `refuse` enregistre l'URL
    (`coverImageKey`) **et** l'empreinte dans `items.refused_covers` (aucune migration).
  - Seuil réglé sur de vraies couvertures (`test/fixtures/covers/`, 11 images récupérées par curl avec le
    User-Agent de l'appli) : même couverture Google Books / Open Library à **4-6 bits** (3 paires), couvertures
    différentes à **18 bits et plus** (Tintin réédition / originale 21, Folio ancienne / nouvelle 25, image
    « pas de couverture » de Google Books ≥ 18). Seuil 10 : marge des deux côtés.
  - Tests : `cover_hash_test.dart` (4), `cover_proposals_test.dart` (+1 widget : image refusée chez Google Books,
    même image chez Open Library sous une autre URL → plus proposée). Contre-épreuve : seuil à 0 → le test échoue.
  - Anciennes versions : elles ne comparent que des clés exactes (`refusedCovers.contains`) ; une clé `dhash:` ne
    ressemble à aucune clé d'URL (hôte + chemin, `gb:`, `ol:`) : ignorée sans effet, conservée par la synchro.
- **Écarts** :
  - Fixtures Google Books : l'API sans clé était hors quota ; les images viennent directement de
    `books.google.com/books/content?vid=ISBN…` (sans clé, même image que l'URL `id=` de l'API). L'action manuelle
    « réponses avec clé » n'a donc pas été nécessaire.
  - Pas de seconde empreinte (pHash) : le dHash suffit sur les paires mesurées ; un recadrage très différent
    entre sources resterait non reconnu (comportement d'avant : l'image est reproposée).
  - Les refus faits avant cette version n'ont pas d'empreinte (l'image n'est pas retéléchargée pour la calculer).
- **Non vérifié** : sur la vraie collection (`RC-01`).

### Phase 46 — Serveur Supabase pas à jour : message clair
Installer une version avant d'appliquer sa migration Supabase fait refuser la synchro avec un message générique
(« Could not find the '…' column »).
- Reconnaître l'erreur PostgREST de colonne ou table inconnue (`PGRST204` / `PGRST205`) →
  `SyncFailure.serverOutdated` : « Le serveur de synchro n'est pas à jour : applique les migrations Supabase de
  cette version » + nom de la colonne au journal. Rien n'est perdu : les modifications restent en attente.
- Pas de fonction SQL de version (elle exigerait elle-même une migration) ; à reconsidérer si ce message ne
  suffit pas.
- Tests : `FakeSyncRemote` renvoyant l'erreur, puis test `-P supabase` sur le Supabase local avec une colonne
  absente. Tests manuels : aucun (pas de migration à oublier en v5).

*Critère : sur le Supabase local sans la dernière migration, l'appli affiche ce message et non une erreur brute.*

**Bilan (2026-12-06)**
- **Réalisé** :
  - `SyncFailure.serverOutdated` (`sync_remote.dart`) : `failureOf` y range `PGRST204` (colonne inconnue du cache de
    schéma), `PGRST205` (table inconnue), et les équivalents Postgres `42703` / `42P01`. `errorText` →
    `errorServerOutdated` : « Le serveur de synchro n'est pas à jour : applique les migrations Supabase de cette
    version (détails dans À propos → Journal). Tes modifications restent en attente. » Le journal garde le message
    PostgREST, qui nomme la colonne (« Could not find the 'x' column of 'items' in the schema cache »).
  - Tests : `remote_failure_test.dart` (+1, et `PGRST205` n'est plus un simple refus), `error_text_test.dart`,
    `sync_errors_test.dart` (+1 widget, faux serveur : message dans Paramètres, colonne au journal, ouvrage toujours
    `sync_pending`, rien envoyé), `test/supabase/outdated_server_supabase_test.dart` (2, **passés sur le Supabase
    local** : vraie réponse de PostgREST à une colonne et à une table inconnues).
- **Écarts** : le test local ne retire pas de colonne au schéma (les fichiers `-P supabase` tournent en parallèle,
  un `alter table` casserait les autres) : l'appareil envoie ce qu'enverrait une version plus récente, une colonne
  et une table que le serveur n'a pas ; c'est la même réponse de PostgREST. Aucun test manuel (comme prévu).
- **Non vérifié** : rien de plus (aucune migration à oublier en v5).

### Phase 47 — Nettoyages
- **Corriger les identifiants en double** de `TESTS_MANUELS.md` (relevés le 2026-12-02) : `G-01`, `G-02`,
  `P-01` à `P-04`, `Q-01`, `Q-02` et `W-01` à `W-03` désignent chacun deux tests (ex. `W-*` : Windows en section 8
  et dédicaces en section 23 ; `Q-*` : « Que lire maintenant ? » en section 27). Garder les plus anciens, renommer
  les plus récents avec un préfixe libre (`SG-*` pour les dédicaces, `NR-*` pour « Que lire »…), reporter les
  renvois dans `PLAN_V4.md`, et ajouter une vérification (`grep … | uniq -d` vide) à la fin de la phase. Préfixes
  réservés pour la v5 (libres à cette date) : `BG`, `BV`, `DB`, `IN`, `KB`, `AX`.
- Fichiers écrits à la main au-dessus de 250 lignes (au 2026-12-02) : `collection_repository.dart` (285),
  `router.dart` (274), `missing_covers.dart` (265), `sign_in_screen.dart` (258), `supabase_sync.dart` (258),
  `series_detail_screen.dart` (253) : découper.
- Reste « au choix » de la v4 : tomes MangaDex numérotés 1.1, 1.2… ; propositions de couvertures gardées en base
  (aujourd'hui en mémoire, perdues au redémarrage) — **seulement si l'utilisateur les veut toujours**.
- Accessibilité (13 `Semantics` / `semanticLabel` seulement) : vérifier que le statut d'une pastille (possédé,
  lu, prêté, envie, dédicacé) ne se lit pas qu'à la couleur ; libellés pour TalkBack sur pastilles, barres de
  progression et icônes sans texte ; test `meetsGuideline(textContrastGuideline)` sur les écrans principaux.
  Tests manuels : `AX-*` avec TalkBack.

*Critère : `flutter analyze` à zéro, aucun fichier écrit à la main au-dessus de 250 lignes, pastilles lisibles
sans les couleurs.*

**Bilan (2026-12-06)**
- **Réalisé** :
  - Identifiants en double de `TESTS_MANUELS.md` : les plus récents renommés — photos (section 20) `P-*` → `PH-*`,
    suggestions (21) `G-*` → `SU-*`, dédicaces (23) `W-*` → `SG-*`, « Que lire » (27) `Q-*` → `NR-*` ; renvois
    reportés dans `PLAN_V4.md` (4) et `PLAN_V5.md` (1). Vérification :
    `grep -oE "\*\*[A-Z]{1,3}-[0-9]{2}\*\*" TESTS_MANUELS.md | sort | uniq -d` → vide.
  - Fichiers de plus de 250 lignes (au 2026-12-06, `lib/` **et** `test/`) : `collection_repository.dart` 285 → 189
    (+ mixin `collection_reads.dart`), `router.dart` 276 → 201 (+ `collection_routes.dart`), `missing_covers.dart`
    265 → 159 (+ `cover_search.dart`), `supabase_sync.dart` 262 → 173 (+ `supabase_sync_remote.dart`),
    `sign_in_screen.dart` 258 → 245 (bloc du code dans `email_code_field.dart`, `SignUpCodeConfirm`) ;
    `series_detail_screen.dart` était déjà passé sous 250 (phase 44). Tests : `series_total_test` 336 → 246
    (+ `data/volume_count_check_test.dart`, faux AniList dans `helpers/fake_anilist.dart`), `loans_flow_test` 310
    → 142 (+ `loan_reminders_flow_test.dart`), `store_mode_test` 278 → 200 (+ `store_mode_editions_test.dart`),
    `series_navigation_test` 265 → 165 (+ `series_volume_list_test.dart`), `quality_screens_test` 262 → 218
    (+ `missing_isbn_marks_test.dart`). Plus aucun fichier écrit à la main au-dessus de 250 lignes.
  - Accessibilité : pastille « prêté » avec poignée de main, « envie » avec cœur (icônes de Plus → Prêts /
    Envies), aussi dans la légende ; « possédé » reste plein, « manquant » a un contour. Libellé TalkBack complet
    (statut, lu, dédicacé, N exemplaires, sans ISBN). `tooltip` sur les deux boutons-icônes qui n'en avaient pas
    (effacer une date, rechercher dans le catalogue) ; `semanticsLabel` sur la barre de progression d'une série
    et des statistiques ; barre des suggestions exclue (le texte en dessous dit la même chose).
  - Tests : `test/app/accessibility_test.dart` (2 : icônes et libellés des 5 statuts ; `textContrastGuideline` et
    `labeledTapTargetGuideline` sur 8 écrans : onglet, série, Plus, Envies, Prêts, Statistiques, Qualité,
    Paramètres — passés sans correction), `volume_slot_colors_test.dart` (2 : contraste ≥ 4,5 des pastilles en
    clair et sombre, icônes). Tests manuels `AX-01`, `AX-02`.
- **Écarts** :
  - **Non fait, en attente de ta décision** : les deux « au choix » de la v4 (tomes MangaDex 1.1, 1.2… ;
    propositions de couvertures gardées en base). Le plan dit « seulement si l'utilisateur les veut toujours ».
  - Contre-épreuve du test de contraste : texte blanc sur la pastille ambre **non détecté** par
    `textContrastGuideline` (la sémantique de la pastille remplace son texte) : d'où le test direct des couleurs.
  - Le libellé d'une pastille dit « sans ISBN » quand le réglage Qualité le marque (actif par défaut) :
    `series_flow_test` mis à jour.
  - Une pastille prêtée ou en envie est un peu plus large (icône) : rétrécie par le `FittedBox` de sa cellule
    comme « HS 12 » ; non mesuré sur la grosse série (`PF-01`).
- **Non vérifié** : TalkBack et nuances de gris sur le téléphone (`AX-01`, `AX-02`).

## 5. Actions manuelles de l'utilisateur
- **Phase 43** : essayer les raccourcis sur Windows.
- **Phase 45** : récupérer les réponses Google Books avec clé pour les fixtures (`! curl …`).

- **Fin de la v5 (38 puis 35)** : dérouler la recette express, puis la recette complète, rapporter les échecs.

## 6. Hors périmètre
Celui de la v4 (iOS/macOS, PWA, livres numériques pour le moment, partage de collection, scraping, cote
automatique, notifications poussées par un serveur, IA externe, suivi d'erreurs externe), plus les idées refusées
listées en section 2.
