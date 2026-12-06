# Dupe — Plan v6

> Suite de `PLAN_V5.md` (rédigé le 2026-12-06 à partir de trois demandes de l'utilisateur). Les conventions de
> `CLAUDE.md` restent valables sans exception : une phase à la fois, arrêt en fin de phase, fichiers < 250 lignes,
> textes dans `app_fr.arb`, jamais de lecture de `env.json`, jamais de connexion au Supabase distant, l'assistant
> stage et propose un message de commit conventionnel, l'utilisateur committe.
>
> Ce fichier sert d'**état du projet** : mettre à jour le tableau de la section 3 et ajouter un bilan « Réalisé /
> Écarts / Non vérifié » sous chaque phase terminée.

## 1. Objectif de la v6

Un bug (toucher une notification n'ouvre pas le bon écran), puis deux ajouts : le suivi des lectures en ligne
(scans/webtoons, hors collection) et l'organisation des comics par univers, héros et événements.

## 2. Principes transverses

- **Deux changements de schéma** (phases 49 et 50) : procédure complète de `CLAUDE.md` (schemaVersion, migration,
  dump, tests de migration) et migration Supabase **appliquée par l'utilisateur avant d'installer** la version.
  Si les deux phases sortent dans la même version, une seule montée de version locale est possible (v7 → v8 → v9
  restent deux migrations distinctes, testées chacune).
- **Nouveau package ou nouvelle source réseau : accord explicite avant** (cas prévus : réception d'un partage
  Android en phase 49, Metron en phase 50).
- Chaque phase ajoute ses tests manuels à `TESTS_MANUELS.md` (préfixes indiqués par phase) et met à jour
  `docs/ARCHITECTURE.md`.
- Jamais de scraping : seules les adresses partagées par l'utilisateur sont enregistrées (phase 49) ; Comic Vine
  et Metron passent par leurs API (phase 50).
- Idées déjà refusées : celles de `PLAN_V5.md` §2, à ne pas reproposer.

## 3. État des phases

| Ordre | Phase | Sujet | État | Tests auto | Vérifié en réel |
|---|---|---|---|---|---|
| 1 | 48 | Toucher une notification ouvre son écran | ✅ fait (2026-12-06) | oui | non (`NT-*`), appli installée sur le téléphone |
| 2 | 49 | Suivi des lectures en ligne | ✅ fait (2026-12-06) | oui | partiel : relais du partage sur le téléphone (`OL-01`), reste `OL-*` |
| 3 | 50 | Comics : univers, héros et événements | à faire | — | — |
| — | 38 + 35 | Recette de fin (v3, v4, v5, puis v6) | après la v6 (décision du 2026-12-06) | — | — |

Ordre proposé : le bug d'abord (petit, isolé), puis les lectures en ligne (usage quotidien, aucune dépendance à une
clé d'API), enfin les comics (dépend de Comic Vine, voire de Metron, et de la qualité de leurs données).

## 4. Phases

### Phase 48 — Toucher une notification ouvre son écran
Constat (lecture du code, 2026-12-06) : **aucune** notification ne porte de payload et
`initLocalNotifications` (`core/notifications/local_notifications.dart`) ne passe ni
`onDidReceiveNotificationResponse` ni ne lit `getNotificationAppLaunchDetails`. Toucher une notification ouvre
donc seulement l'appli, pour les nouveautés **comme pour les prêts** (`loan_reminders.dart`) : le « oui/non » des
prêts à vérifier est en fait « non » d'après le code.
- **Payload** sur chaque notification, au format des liens internes déjà utilisés par le widget
  (`dupe://scan`) : `dupe://nouveautes` (nouveautés, posée aussi dans la tâche de fond WorkManager, qui passe par
  la même `ReleaseNotifications.show`), `dupe://prets` (ou la fiche du prêt si l'identifiant est disponible).
- **Un seul routage** des liens `dupe://` : extraire de `app.dart` (`_listenToHomeWidget`) une fonction pure
  lien → route, partagée par le widget, le raccourci et les notifications. `go` ou `push` selon la règle actuelle
  du scan (pas de doublon si l'écran est déjà ouvert).
- **Appli ouverte ou en arrière-plan** : `onDidReceiveNotificationResponse` → flux de liens écouté comme
  `widget.taps`.
- **Appli fermée** : `getNotificationAppLaunchDetails` lu au démarrage, navigation après le premier rendu du
  routeur (comme `initialLaunch` du widget).
- Linux / Windows : même gestionnaire si le plugin le remonte ; sinon, simple ouverture (à constater).
- Tests (d'abord, pour reproduire) : faux service de notifications injecté dans `pumpApp` (interface au-dessus du
  plugin, à la manière de `FakeHomeScreenWidget`) ; toucher appli ouverte → écran Nouveautés ; lancement depuis
  la notification → écran Nouveautés ; idem prêts ; table lien → route en unitaire. Tests manuels `NT-*` :
  nouveautés et prêt, appli fermée et en arrière-plan, sur le téléphone.

*Critère : sur le téléphone, toucher la notification des nouveautés ouvre l'écran Nouveautés, appli fermée comme
en arrière-plan ; idem pour un rappel de prêt.*

**Bilan (2026-12-06)**
- **Réalisé** :
  - `app/app_links.dart` : `AppLinks` (`dupe://scan`, `dupe://nouveautes`, `dupe://prets`), `targetOfLink` (fonction
    pure lien → route) et `openAppLink` : `push` pour le scan (règle d'avant), `go` pour Nouveautés et Prêts (pages
    de Plus : « retour » mène à Plus), rien si la page est déjà affichée. Widget, raccourci de l'icône et
    notifications passent tous par là (`_open` dans `app.dart`).
  - Payload `dupe://nouveautes` sur la notification des nouveautés (aussi depuis WorkManager, même
    `LocalReleaseNotifications.show`), `dupe://prets` sur le rappel de prêt planifié et sur « prêts en retard ».
  - `local_notifications.dart` : initialisation du plugin séparée de la demande de permission
    (`initNotificationsPlugin`), faite au démarrage avec `onDidReceiveNotificationResponse` → flux
    `touchedNotifications`. `NotificationTaps` (`core/notifications/notification_taps.dart`) : lien du lancement
    (`getNotificationAppLaunchDetails`) et flux des touchers, écoutés dans `app.dart` comme le widget.
  - Tests : `app_links_test.dart` (3 unitaires), `notification_taps_test.dart` (4 widget : lancement nouveautés et
    prêts, toucher appli ouverte sans doublon, lien inconnu). Contre-épreuve : sans l'écoute dans `app.dart`, 3
    des 4 échouent. Tests manuels `NT-01` à `NT-04`. 465 tests au total.
  - **Hors plan, à la demande (2026-12-06)** : widget d'écran d'accueil tout blanc en thème sombre → couleurs en
    ressources (`values/colors.xml`, `values-night/colors.xml` : fond `#1B1B1F`, texte clair, bleu plus sombre).
    Vérifié sur le téléphone (capture) : fond sombre en thème sombre. Test manuel `G-05`.
- **Écarts** :
  - Prêts : la notification ouvre l'écran Prêts, pas la fiche du prêt (« prêts en retard » en regroupe
    plusieurs ; aucune route de prêt seul).
  - La demande de permission Android reste faite avant la première notification (pas au démarrage).
  - Aucune notification déclenchée en réel : il faut une vraie nouveauté ou un rappel de prêt (l'écran de prêt
    refuse une échéance passée). La version de cette phase est installée sur le téléphone (build release,
    `--build-number=4` pour égaler la version 2004 de la CI déjà installée) : `NT-01` à `NT-03` se font à la
    prochaine notification.
- **Non vérifié** : `NT-*` (téléphone, Linux, Windows : remontée du toucher par le plugin sur desktop) ;
  widget en thème clair après bascule du téléphone (`G-05`).

### Phase 49 — Suivi des lectures en ligne
Espace séparé de la collection (aucun ISBN, prix, prêt ni tome) : entrée « En ligne » dans Plus pour commencer
(5e onglet seulement si l'usage le justifie, décision ultérieure).
- **Schéma** (v8) : table synchronisée `online_reads` : titre, type (`manga` | `manhwa` | `manhua` | `webtoon`),
  dernier chapitre lu (texte décimal : « 105.5 »), date de lecture, statut (`reading` | `caught_up` | `paused` |
  `dropped`), dernière adresse lue, motif d'adresse appris (domaine + chemin de la série), identifiants
  AniList / MangaUpdates, `series_id` optionnel vers la collection, notes. Migration Supabase (RLS comme les
  autres tables) à appliquer par l'utilisateur avant installation.
- **Partage Android** : Dupe déclaré cible de partage de texte/URL (`intent-filter` `SEND` `text/plain`).
  Réception : petit canal natif dans `MainActivity` ou package (au choix, **accord avant d'ajouter un package**).
  `parseChapterFromShare` (domaine pur, tests nombreux) : numéro dans l'adresse ou le titre (`chapter-105`,
  `chapitre-105-5`, `ch.105`, `c105`, « Chapitre 105 », « Ep. 12 »).
  - Adresse reconnue par un motif appris → mise à jour directe + bandeau avec Annuler (`persist: false`).
  - Adresse inconnue → créer une fiche ou associer à une existante (le motif est alors appris).
  - Numéro absent, en recul ou saut > 20 → demande de confirmation.
- **PC** : au retour au premier plan, si le presse-papiers contient une adresse reconnue → proposition de mise à
  jour. Réglage activable (désactivé par défaut) ; lecture seulement au retour au premier plan, jamais en
  arrière-plan.
- **Liste** : tri par dernière lecture, bouton « +1 chapitre », « Reprendre » (ouvre la dernière adresse saisie
  par l'utilisateur, `url_launcher`), chapitres de retard quand MangaUpdates connaît le dernier chapitre paru
  (source existante ; champ à vérifier sur une fixture réelle avant de le promettre).
- **Lien collection** : si `series_id` est renseigné, la fiche série affiche la progression en ligne.
- **Règle** : l'appli ne contient, ne suggère ni ne lit aucun site de lecture ; seules les adresses partagées par
  l'utilisateur sont enregistrées. Pas de lecture des pages.
- **Widget** (en option, en fin de phase ou plus tard) : action « +1 » sur la dernière lecture.
- Tests : `parseChapterFromShare` (cas positifs, faux positifs : années, numéros de saison, identifiants dans
  l'adresse), apprentissage du motif, règles de confirmation, repository + synchro (`fake_sync_remote`), migration,
  écran (partage simulé par un faux récepteur dans `pumpApp`). Tests manuels `OL-*`.

*Critère : en lisant dans Chrome sur le téléphone, partager trois chapitres successifs d'une même série met la
fiche à jour sans aucune saisie après le premier partage.*

**Bilan (2026-12-06)**
- **Réalisé** :
  - Schéma v8 : table synchronisée `online_reads` (`core/database/tables/online_reads_table.dart`), migration locale +
    test v7 → v8, migration Supabase `20261206120000_online_reads.sql` (RLS, trigger, contraintes sur `kind` et
    `status`) validée sur le Supabase local (`test/supabase/online_reads_supabase_test.dart` : aller-retour complet,
    autre compte ne voit rien, statut inconnu refusé).
  - Domaine `features/online/domain/` : `parseChapterFromShare` (adresse — chemin puis requête — puis titre ; mot de
    chapitre obligatoire : `chapter-105`, `chapitre-105-5`, `ch.105`, `c105`, « Chapitre 105 », « Ep. 12 »,
    `episode_no=12`), `seriesPatternOf` (motif appris = hôte sans `www.`/`m.` + chemin jusqu'au chapitre),
    `suggestedReadTitle`, `checkAdvance` (numéro absent, recul, saut > 20), `nextChapter`, `chaptersBehind`.
  - Partage Android par **canal natif** (décision du §5) : `ShareActivity.kt` (cible `SEND text/plain`, relais
    transparent qui passe le texte à `MainActivity` dans la tâche de Dupe) + canal `dev.dupe.dupe/share` ; aucun
    package ajouté. Adresse connue au chapitre suivant → mise à jour directe + « Annuler » ; sinon écran « Chapitre
    partagé » (créer, ou associer à une lecture existante : le motif est appris).
  - Liste Plus → « Lectures en ligne » (dernière lecture en premier, sections En pause / Abandonnées), « +1 chapitre »
    avec « Annuler », « Reprendre » (`url_launcher`, http(s) seulement), fiche (titre, type, chapitre, statut,
    adresse, notes, série de la collection, MangaUpdates), suppression avec « Annuler ». Fiche série : « Lu en
    ligne : chapitre N ».
  - Chapitres parus : `latest_chapter` de MangaUpdates **vérifié sur une fixture réelle** (Omniscient Reader : 318,
    cohérent avec sa fiche) → `MangaUpdatesProvider.latestChapter`, sur demande (« Vérifier les chapitres
    parus ») ; « N chapitres de retard » dans la liste.
  - PC : réglage « Proposer l'adresse du presse-papiers » (désactivé par défaut), lu seulement au retour au premier
    plan (`AppLifecycleListener`), proposé une fois par contenu.
  - Tests : 36 de plus (501 au total) + 1 test Supabase local. Tests manuels `OL-01` à `OL-08`.
  - Vérifié sur le téléphone (« Dupe profil », partage simulé par `am start` vers `ShareActivity`) : appli fermée →
    écran de confirmation, titre « Solo Leveling » et chapitre 105 devinés ; appli ouverte puis en arrière-plan →
    106, 106.5, 107 appliqués sans écran, une seule tâche Dupe.
- **Écarts** :
  - Colonne `latest_chapter` ajoutée (non prévue) pour garder le dernier chapitre paru ; `anilist_id` existe mais
    rien ne la remplit encore (seule la recherche MangaUpdates est proposée).
  - Réglage du presse-papiers dans le menu de la liste, pas dans Paramètres.
  - Un site dont l'adresse n'a qu'un numéro nu (`/lire/serie/105`) n'apprend pas de motif : chaque partage passe par
    l'écran de confirmation (un numéro sans mot de chapitre serait trop souvent un identifiant).
  - Un chapitre partagé sur une lecture en pause ou abandonnée la remet « En cours ».
  - Widget « +1 » (optionnel) : pas fait.
  - Bug trouvé par les tests et corrigé : « Annuler » après suppression utilisait `ref` d'un écran fermé.
- **Non vérifié** : partage depuis la vraie feuille de Chrome (comportement de tâche, `OL-01`) ; sites réels de
  webtoons (`OL-02`) ; presse-papiers sur Linux / Windows réels (`OL-08`) ; synchro réelle (migration à appliquer
  par l'utilisateur, `OL-07`).

### Phase 50 — Comics : univers, héros et événements
- **Schéma** (v9) : colonne `series.universe` (`dc` | `marvel` | `image` | `dark_horse` | `other`, nullable) et
  table synchronisée `series_characters` (series_id, nom, rôle `main` | `event`, source `auto` | `manual`,
  identifiant Comic Vine / Metron). Migration Supabase à appliquer avant installation.
- **Univers** : éditeur d'origine via Comic Vine (et Metron si identifiants saisis) ; sinon déduit de l'éditeur français (table
  de correspondance éditable, ex. Urban Comics → DC, Panini → Marvel) ; toujours modifiable, jamais écrasé s'il a
  été saisi à la main. Action « Compléter les univers » pour la collection existante.
- **Personnages** : 2-3 personnages les plus présents de la série selon Comic Vine (seuil d'apparitions pour
  écarter les caméos) + détection dans le titre ; éditables ; noms normalisés comme les auteurs.
- **Événements** : arcs Comic Vine (Civil War, Crisis…) rattachés aux séries concernées.
- **Interface** (onglet Comics) : puces de filtre Univers ; vues « Par héros » et « Par événement » sur le
  modèle de « Par auteur » ; noms cliquables sur la fiche série (`context.go`) ; compteurs par univers dans les
  stats.
- **Points à trancher avant de coder** :
  - Les séries de la collection sont des éditions **françaises** : leur rattachement à un volume Comic Vine
    (souvent américain) est la vraie difficulté ; sans lui, ni personnages ni arcs automatiques. Prévoir une
    association manuelle au volume et mesurer la proportion de séries rattachées sur la vraie collection.
  - Arcs : Comic Vine les donne par numéro, pas par volume → beaucoup de requêtes (quota par ressource et par
    heure) ; mettre en cache (`metadata_cache`) et étaler.
  - Metron : **accepté le 2026-12-06** (« si Metron est utile, l'ajouter »), en **source complémentaire et
    facultative** : Comic Vine reste la source principale ; Metron n'est interrogé que si l'utilisateur a saisi ses
    identifiants (compte gratuit metron.cloud, saisis dans Paramètres → Sources comme les clés, jamais synchronisés
    ni sauvegardés, masqués par `appLog.hideSecret`). Intérêt attendu : arcs avec la liste de leurs numéros (moins
    de requêtes que Comic Vine, qui ne donne les arcs que par numéro), personnages par numéro, éditeur et label
    (imprint) propres pour l'univers. **À vérifier avant de coder** sur des réponses réelles (fixtures
    `test/fixtures/metron/`, récupérées par l'utilisateur avec son compte, comme Google Books) : endpoints,
    authentification, quota, et que ces champs existent bien ; si l'apport est nul face à Comic Vine, l'abandonner
    et le noter en écart.
- Tests : correspondance éditeurs, seuil de caméos, normalisation, regroupements, providers sur fixtures réelles
  (`test/fixtures/comic_vine/`), migration. Tests manuels `CU-*`.

*Critère : dans l'onglet Comics, je filtre sur DC puis j'ouvre la page Batman qui liste toutes mes séries où il
est personnage principal, sans les séries où il fait une simple apparition.*

## 5. Décisions à prendre par l'utilisateur
- **Place de la recette** : **tranché le 2026-12-06 : plus tard**, après la v6 (les tests v6 s'ajoutent à la
  recette).
- **Phase 49** : **tranché le 2026-12-06 : canal natif** (`MethodChannel`/`EventChannel` dans `MainActivity`,
  aucun package ajouté) pour recevoir le partage Android.
- **Phase 50** : **tranché le 2026-12-06 : Metron oui**, en complément facultatif de Comic Vine, sous réserve
  de la vérification sur fixtures réelles (voir phase 50).

## 6. Actions manuelles de l'utilisateur
- **Phases 49 et 50** : appliquer la migration Supabase avant d'installer la version (phase 49 :
  `supabase/migrations/20261206120000_online_reads.sql`).
- **Phase 48** : revérifier les notifications sur le téléphone (`NT-*`).

## 7. Hors périmètre
Celui de la v5, plus : lecture ou suggestion de sites de lecture en ligne, lecture des pages partagées.
