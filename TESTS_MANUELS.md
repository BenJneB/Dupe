# Dupe — Tests manuels

> Document autonome, à jour au **2026-12-06**. Dupe est une appli Flutter personnelle de catalogue de
> collection (mangas, BD, comics, livres) pour Android, Linux et Windows, avec synchro Supabase optionnelle.
> Contexte : `PLAN_V3.md` (recette v3, phase 21) et `PLAN_V4.md` (sections 16 à 26). Chaque phase ajoute ses tests
> ici et marque « automatisé (phase N) » ceux que ses tests automatiques couvrent désormais.

Ce fichier liste ce que les **501 tests automatiques (et 5 parcours d'intégration) ne couvrent pas** : matériel (caméra, vibrations,
notifications, raccourci), services réels (Supabase, API GitHub, sources de métadonnées), plateformes non
compilées ici (Windows) et workflows GitHub (jamais exécutés).

**Statut au 2026-11-20 : recette v3 en grande partie faite (phase 21) ; ses tests reportés et ceux de la v4
(sections 16 à 26, dont le mode rafale `R-*`) attendent la recette de la v4, plus tard (décision de l'utilisateur).
Migrations Supabase de la v4 appliquées.**

## Comment tester et rapporter
- Lancer : `flutter run -d <id> --dart-define-from-file=env.json` (`flutter devices` pour l'id), ou installer
  l'APK / l'AppImage / l'installateur d'une Release.
- **Deux « appareils » sur un seul PC Linux** (synchro sans téléphone) : l'appli accepte plusieurs instances
  et range ses données sous `$XDG_DATA_HOME`. Après `flutter build linux --debug --dart-define-from-file=env.json` :
  `build/linux/x64/debug/bundle/dupe &` puis
  `XDG_DATA_HOME=$HOME/.dupe-appareil2 build/linux/x64/debug/bundle/dupe` (second appareil, vide au départ ;
  le supprimer ensuite avec `rm -rf ~/.dupe-appareil2`).
- Cocher `[x]` ce qui marche. En cas d'échec, noter à côté : **identifiant**, appareil, ce qui était attendu,
  ce qui s'est passé, et le contenu de **À propos → Journal → Copier** (les erreurs y sont enregistrées).
- Les identifiants (`S-03`, `Y-02`…) servent à citer un test dans une analyse ou un ticket. Ils ne sont
  jamais renumérotés ; un test ajouté prend le numéro suivant de sa section.
- **Suivi** (une note par test, à la fin de sa ligne) : `— OK 2026-11-20 (Pixel 7)`,
  `— ÉCHEC 2026-11-20 (Pixel 7) : …`, ou `— ÉCART ACCEPTÉ : …` (critère de fin des phases 14 et 21 : chacun
  de leurs tests est OK, automatisé ou a un écart documenté et accepté).

## Phase 14 — vérifications de base (close le 2026-11-14)
Faits : `Y-01` (CI), `P-01` (schéma), `P-04` (compte créé ; `P-02` sans objet). Tout le reste de la phase 14
est **reporté en tête de la phase 21** (décision de l'utilisateur, 2026-11-14), voir ci-dessous.

## Phase 21 — ordre conseillé pour la recette finale
Tous les tests non faits en phase 14 et non marqués « automatisé ». Le but : lancer tôt ce qui prend du temps
à lui seul, et tester d'abord ce dont dépendent les autres tests.

**0. D'abord, les tests reportés de la phase 14 (à ne pas oublier)**, dans cet ordre :
   - `J-02` — journal : relancer l'appli, ouvrir À propos → Journal, « Copier » (écran vu vide le 2026-11-14
     alors que le fichier contenait une entrée).
   - `S-01`, `S-05`, `S-04` — connexion sur un deuxième appareil, puis synchro réelle dans les deux sens
     (deux instances Linux suffisent, voir « Comment tester »).
   - `P-03` — secrets GitHub ; `Y-02` — Release de test `v0.0.1-test`, puis la supprimer avec son tag.
   - `A-01` — installer l'APK de cette Release sur le téléphone ; `M-01`, `M-02` — caméra et livre possédé.
1. **Lancer ce qui tourne seul** : publier une première version **stable** (ex. `v0.1.0`) et l'installer
   partout ; prêter un tome avec retour demain (`N-01`, vérifié le lendemain) ; `Y-05`.
2. **Compte** : `S-10`, `S-11`, `S-12` (et `S-01` rapidement sur la version finale).
3. **Synchro** (bloquante pour `B-01`, `B-04`, `F-01`) : `S-05` et `S-04` revérifiés sur la version finale,
   puis `S-06` à `S-09`.
4. **Journal** : `J-01`, `J-03` à `J-05`.
5. **Téléphone, à la maison avec quelques livres** : `M-01` à `M-14`, puis `R-01` à `R-04`.
6. **Fichiers et filets de sécurité** : `F-01` à `F-05`, `B-01` à `B-08`, puis seulement `D-01` (import de la
   vraie collection, protégé par la sauvegarde « Avant import »), `D-02` à `D-05`.
7. **Plateformes** : `A-03`, `L-01`, `W-01` à `W-03` (PC Windows) ; puis une deuxième version stable (ex.
   `v0.1.1`) pour `A-02`, `Y-03`, `Y-04`, `Y-07`, `Y-08` (une *pre-release* n'est pas vue par la vérification
   des mises à jour).
7b. **Clés des sources** (sur une version publiée) : `K-01` à `K-05`.
7c. **CI et Dependabot** : `P-05`, `P-06`, puis `Y-05`, `Y-09` à `Y-12`, `Y-14`.
7d. **Horloge** (phase 17) : `S-13`.
7e. **Hooks et intégration** (phase 18) : `H-01` à `H-04`, `Y-15`.
7f. **Widget et dictée** (phase 19, téléphone) : `G-01` à `G-04`, `V-01` à `V-04`.
7g. **Couvertures, stats, envies** (phase 20) : `O-01` à `O-04` (`O-02` en mode avion), `T-01`, `T-02`,
   `E-01` à `E-03`.
7h. **Retours de recette Android** (2026-11-15, téléphone + vraie collection) : `Q-01` à `Q-11`.
8. **Le lendemain / plus tard** : `N-01` à `N-04` ; `M-12` chronométré en magasin ; `Y-06` (observation sur
   plusieurs semaines) ; `J-06` (facultatif, met le projet en pause).

## 0. Préalables (dans l'ordre)
- [x] **P-01** Migrations Supabase appliquées (`supabase/migrations/`, README § Synchronisation).
      — OK 2026-11-14 (tableau de bord : tables et bucket présents)
- [x] **P-02** Compte créé avant la v2 (par lien email, sans mot de passe) : installer la nouvelle version
      **par-dessus, sans se déconnecter** (la session doit survivre à la mise à jour), puis Paramètres →
      *Mot de passe* → le définir. À faire avant toute déconnexion, sinon le compte reste bloqué.
      — ÉCART ACCEPTÉ 2026-11-14 : sans objet, l'utilisateur ne s'était jamais connecté (aucun compte, aucune
      donnée serveur). Remplacé par `P-04`.
- [x] **P-04** Créer le compte dans l'appli : Paramètres → *Se connecter* → *Créer un compte* (email, mot de
      passe deux fois). Avec *Confirm email* activé : ouvrir le lien reçu, puis se connecter. Si « Un compte
      existe déjà » : supprimer l'utilisateur sans données dans Authentication → Users et recommencer.
      La collection locale est envoyée sur le compte. Le lien de confirmation redirige vers `localhost:3000`
      (*Site URL* par défaut) : page en erreur, mais l'adresse est confirmée (observé le 2026-11-14 ; message
      de l'appli précisé en conséquence).
      — OK 2026-11-14 (Linux) : compte créé, lien confirmé, connexion réussie.
- [x] **P-05** (phase 16) Migration `20261115090000_keep_alive.sql` appliquée (fonction `keep_alive()`).
      — OK 2026-11-15 : migration appliquée dans le SQL Editor du projet.
- [x] **P-06** (phase 16) `.github/dependabot.yml` présent sur la branche par défaut (Dependabot ne lit sa
      configuration que là). Branche par défaut = `dev` depuis le 2026-11-15, qui contient le fichier : **probablement
      levé** ; à confirmer dans Insights → Dependency graph → Dependabot (dernière vérification sans erreur).
      — OK 2026-11-18
- [x] **P-07** (phase 17) Docker utilisable sans sudo, Supabase CLI 2.122.1 et `psql` installés ;
      `tool/supabase_tests.sh` passe (README « Tests de synchro contre un Supabase local »).
      — OK 2026-11-14 (Linux) : accès Docker donné, CLI via `npx` (sans installation), 8 tests verts.
- [x] **P-03** *(reporté en phase 21)* Secrets GitHub créés (README § Publier une version) ; décision prise pour la clé Comic Vine.
      — OK 2026-11-15 : 5 *repository secrets* (un par valeur) ; `ENV_JSON` sans clés ni contact (`check-env` vert) ;
      clé Comic Vine (et Google Books) saisie dans l'appli, jamais dans `ENV_JSON`.

## 1. Scan — mode Magasin (téléphone)
- [x] **M-01** *(reporté de la phase 14)* La caméra s'ouvre ; l'autorisation n'est demandée qu'une fois.
      — OK 2026-11-15 (téléphone, version 0.0.1 de la Release) : caméra ouverte, autorisation demandée une seule fois.
- [x] **M-02** *(reporté de la phase 14)* Tome possédé → bandeau **vert** (badge « ×2 » s'il y a deux éditions).
      — OK 2026-11-15 (téléphone, version 0.0.1 de la Release) : tome possédé → bandeau vert.
- [x] **M-03** Tome en envie → bandeau **jaune** ; « Je l'ai acheté » le fait passer au vert.
      — OK 2026-11-15 (téléphone, v0.1.0).
- [x] **M-04** Tome manquant d'une série suivie → bandeau **bleu** (reconnu par série + numéro).
      — OK 2026-11-15 (téléphone, v0.1.0).
- [x] **M-05** Ouvrage inconnu → bandeau **gris**, ajout possible.
      — OK 2026-11-15 (téléphone, v0.1.0).
- [x] **M-06** Tome possédé sans ISBN : après un scan, « ISBN mémorisé » ; le scan suivant est instantané.
      — À PRÉCISER 2026-11-15 : ISBN bien ajouté au tome, mais message « ISBN mémorisé » non vu (il s'affiche dans
      le bandeau vert, sous « Déjà possédé », pas en notification).
      — OK 2026-11-15 (nouveau build) : ligne « ISBN mémorisé » vue, brève si le livre bouge (accepté).
- [x] **M-07** Hors ligne (mode avion) : les tomes déjà en base sont reconnus.
      — OK 2026-11-15 (téléphone, v0.1.0).
- [ ] **M-08** Code UPC de comic US → message d'aide.
      — REPORTÉ (2026-11-15, choix de l'utilisateur).
- [ ] **M-09** (phase 13) Vibrations : 1 longue et forte (vert), 2 moyennes (jaune), 3 courtes (bleu), 1 brève (gris),
      au verdict final et une seule fois par scan. Si rien ne vibre : vérifier les vibrations dans les réglages du téléphone.
      — À REFAIRE 2026-11-15 : aucune vibration ; retour haptique système (vibration au toucher) et mode
      silencieux à vérifier sur le téléphone.
      — ÉCHEC 2026-11-18 : vibrations reçues, mais vert indiscernable des autres (les constantes haptiques
        Android donnent toutes un petit clic). Corrigé : vraies vibrations à durées explicites ; à refaire.
- [ ] **M-10** (phase 13) Paramètres → Scan → couper « Vibrer selon le résultat » : plus de vibration.
      — REPORTÉ avec `M-09` (2026-11-15).
- [x] **M-11** (phase 13) Lampe torche : le bouton allume / éteint ; absent si le téléphone n'a pas de flash.
      — OK 2026-11-15 (téléphone, v0.1.0).
- [x] **M-12** (phase 13) Raccourci : appui long sur l'icône → « Scanner » → scan en mode Magasin, depuis
      l'appli fermée comme ouverte. Critère de phase : vibration « déjà possédé » en moins de 3 s.
      — OK 2026-11-15 (téléphone, v0.1.0).
- [x] **M-13** Garder le même livre devant la caméra : un seul verdict, une seule vibration.
      — OK 2026-11-15 : un seul verdict. Écart vu : message « Code UPC » souvent affiché sur des livres (second
      code-barres lu dans la même image) → l'ISBN est désormais préféré (`pickScannedCode`, test unitaire) ; à revoir.
- [x] **M-14** (phase 13) Quitter l'écran de scan lampe allumée : la lampe s'éteint ; le réglage des
      vibrations est conservé après redémarrage de l'appli.
      — ÉCHEC 2026-11-15 : lampe restée allumée en quittant l'appli sans la fermer (éteinte en tuant le processus).
      Corrigé : caméra arrêtée quand l'appli passe en arrière-plan, relancée au retour (`camera_scanner_view.dart`) ;
      à revérifier (plugin caméra non testable automatiquement).
      — OK 2026-11-15 (nouveau build) : lampe éteinte en arrière-plan ; elle ne se rallume pas au retour (accepté).
- [ ] **M-15** (phase 21, revue de code) Rafale : un livre devant la caméra, ouvrir la revue, retirer son entrée
      d'un glissement : elle ne revient pas dans la file tant que la revue est ouverte ; au retour sur le scan, la
      caméra repart. Même chose dans « Compléter par scan » avec une question affichée (caméra arrêtée dessous).

## 2. Scan — mode Rafale (téléphone)
- [ ] **R-01** Plusieurs scans d'affilée : la file se remplit et se traite.
      — REPORTÉ après la v4 (décision de l'utilisateur, 2026-11-15).
- [ ] **R-02** Fermer l'appli en cours de file, rouvrir : la file reprend.
      — REPORTÉ après la v4 (décision de l'utilisateur, 2026-11-15).
- [ ] **R-03** Revue : correction d'une fiche, puis import en lot ; séries créées correctement.
      — REPORTÉ après la v4 (décision de l'utilisateur, 2026-11-15). Retour du 2026-11-16 (Everdark : certains tomes
      importés hors de la série) : un tome sans série ni numéro dont une source a échoué est désormais « en échec »
      (à réessayer) au lieu d'être importé — automatisé (phase 29).
- [ ] **R-04** (phase 13) 1 vibration légère par ajout ; 1 brève et « déjà dans la file » pour un doublon.
      — REPORTÉ après la v4 (décision de l'utilisateur, 2026-11-15).

## 3. Prêts et notifications
- [ ] **N-01** Prêter un tome avec retour aujourd'hui ou demain → notification vers 10 h (inexacte, peut tarder).
      — À REFAIRE 2026-11-16 : pas de notification (prêt créé le 15 en v0.1.0, retour le 16 ; appli réinstallée
      plusieurs fois entre-temps). Pistes : autorisation de notifier refusée, restrictions de batterie / démarrage
      automatique du fabricant, alarme inexacte retardée. Refaire sans réinstaller l'appli avant l'échéance.
      — Cause trouvée 2026-11-16 : notifications de Dupe **désactivées** (autorisation perdue avec une
      désinstallation). Corrigé : message au prêt si le rappel ne peut pas s'afficher ; rappels des prêts en cours
      reprogrammés au démarrage (réinstallation, prêt créé sur un autre appareil), ceux des prêts rendus annulés.
      À refaire avec les notifications autorisées.
- [ ] **N-02** Marquer rendu avant la date → pas de notification.
- [ ] **N-03** Redémarrer le téléphone avant la date → la notification vient quand même.
- [ ] **N-04** PC (Linux/Windows) : notification « prêts en retard » au démarrage, une fois par jour.
- [ ] **N-06** (2026-11-22) Prêts → icône « Vider l’historique » (visible seulement s'il y a des prêts rendus) →
      confirmation → l'historique est vide, les prêts en cours restent ; sur l'autre appareil après synchro aussi.
      Automatisé : confirmation, prêts en cours gardés, suppression logique à synchroniser.
- [ ] **N-05** Android (2026-11-21) : l'icône d'une notification (prêt, nouveautés) dans la barre d'état et la liste
      est la silhouette de Dupe (deux livres et la pastille cochée), plus un carré noir ou blanc. APK **release** aussi
      (`res/raw/keep.xml` garde l'icône malgré la réduction des ressources).

## 4. Photos, export, fichiers
- [x] **F-01** Photo de couverture depuis la fiche : visible dans la grille ; sur l'autre appareil après synchro.
      — OK 2026-11-15 (téléphone + PC, v0.1.0).
- [x] **F-02** Export JSON et CSV → feuille de partage Android (Drive, Fichiers, email).
      — OK 2026-11-15 (téléphone + PC, v0.1.0).
- [x] **F-03** Le CSV s'ouvre correctement (accents) dans un tableur.
      — REPORTÉ (2026-11-15, choix de l'utilisateur).
      — OK 2026-11-18
- [x] **F-04** Import CSV depuis le téléphone (sélection de fichier).
      — REPORTÉ (2026-11-15, choix de l'utilisateur).
      — OK 2026-11-18
- [x] **F-05** PC : export/import via les fenêtres « Enregistrer sous » / « Ouvrir ».
      — REPORTÉ (2026-11-15, choix de l'utilisateur).
      — OK 2026-11-18

## 5. Compte et synchro Supabase (téléphone + PC)
Couvert contre un Supabase **local** par les tests `supabase` (phase 17, verts le 2026-11-14) : `S-04` à `S-08`
et la logique de `S-01`/`S-11`. Restent manuels : le comportement sur le **vrai** projet et sur de vrais
appareils (reportés de la phase 14).
- [x] **S-01** *(reporté de la phase 14)* Connexion email + mot de passe sur chaque appareil ; mauvais mot de passe → « Email ou mot de
      passe incorrect ».
      — OK 2026-11-15 (téléphone, PC, et instance Linux vide : mauvais mot de passe refusé).
- [x] **S-02** Créer un compte avec un autre email (si Supabase peut lui écrire) : lien de confirmation ouvert
      dans le navigateur, puis connexion OK ; avant confirmation → « pas encore confirmé ».
      — OK 2026-11-18
- [ ] **S-03** Le gestionnaire de mots de passe propose d'enregistrer le mot de passe.
      — ÉCART ACCEPTÉ 2026-11-18 : compte créé sur Linux, où Flutter n'a pas de remplissage automatique (aucun
        gestionnaire de mots de passe possible). Reste à voir sur Android : se déconnecter puis se reconnecter →
        Google propose d'enregistrer le mot de passe.
- [x] **S-04** *(reporté de la phase 14)* Ajout sur le téléphone → visible sur le PC (≤ 30 s ou bouton synchro), et inversement.
      — OK 2026-11-15 (téléphone ↔ PC, dans les deux sens).
- [x] **S-05** *(reporté de la phase 14)* **(critique, phase 9)** Après la mise à jour, la synchro reçoit toujours les changements de
      l'autre appareil : le filtre du pull a changé et n'a été testé que contre un faux serveur.
      — OK 2026-11-15 (téléphone ↔ PC avec la version de la recette).
- [x] **S-06** Même tome modifié des deux côtés hors ligne → la modification la plus récente gagne.
      — REPORTÉ (2026-11-15, choix de l'utilisateur).
      — OK 2026-11-18
- [x] **S-07** Modifier sur les deux appareils et synchroniser en même temps (bouton) : identiques à la fin.
      — REPORTÉ (2026-11-15, choix de l'utilisateur).
      — OK 2026-11-18
- [x] **S-08** Suppression propagée.
      — REPORTÉ (2026-11-15, choix de l'utilisateur).
      — OK 2026-11-18
- [x] **S-09** Icône d'état de synchro cohérente (en cours, hors ligne, à jour, erreur).
      — OK 2026-11-15 (v0.1.0) : en cours, hors ligne, à jour cohérents (« erreur » non provoquée, voir `J-06`).
- [x] **S-10** (phase 10) Changer le mot de passe sur un appareil : l'autre reste connecté et synchronise ;
      une nouvelle connexion n'accepte que le nouveau mot de passe.
      — REPORTÉ (2026-11-15, choix de l'utilisateur) : à faire plus tard dans la recette.
      — OK 2026-11-18
- [x] **S-11** (phase 10) Inscription avec un mot de passe trop court → « Mot de passe refusé : trop court ou
      trop simple » ; deux mots de passe différents → message, rien n'est envoyé.
      — OK 2026-11-15 (instance Linux de test) : mot de passe trop court refusé ; mots de passe différents signalés.
- [x] **S-13** (phase 17) Avancer l'heure d'un appareil de 10 minutes (réglage manuel), synchroniser : le
      statut affiche « l'heure de cet appareil semble fausse (écart de 10 min…) » ; une entrée au journal.
      — OK 2026-11-18
- [x] **S-12** (phase 10) Se déconnecter puis se reconnecter au même compte : rien n'est dupliqué, la
      collection est identique sur les deux appareils.
      — OK 2026-11-15 (PC) : déconnexion puis reconnexion, aucun doublon constaté ; à revoir si un doublon apparaît.

## 6. Journal et messages d'erreur (phase 9)
- [x] **J-01** Mode avion puis synchro → une seule entrée « sync » même après plusieurs minutes.
      — OK 2026-11-15 (téléphone) : une entrée « SyncException(offline) », puis plus rien malgré les tentatives
      toutes les 30 s (prévu). Premier essai sans entrée : journal vidé après le premier échec.
- [x] **J-02** « Copier » puis coller dans un message : texte lisible (date, niveau, source, message).
      — REPORTÉ en phase 21 (2026-11-14, Linux) : écran vu vide alors que le fichier contenait une entrée
      « sync » (probablement consulté avant la première synchro) ; à revérifier après redémarrage.
      — OK 2026-11-15 (Linux, après redémarrage : entrées du 14 et du 15 ; Android : journaux collés lisibles).
      Écart corrigé au passage : le même échec de couvertures était écrit à chaque relance du préchargement
      (4 fois en 45 s) → écrit une seule fois tant que la liste ne change pas.
- [x] **J-03** « Partager » : feuille de partage sur Android, « Enregistrer sous » sur PC.
      — OK 2026-11-15 (téléphone : feuille de partage ; PC : « Enregistrer sous »).
- [x] **J-04** Le journal est conservé après redémarrage de l'appli.
      — OK 2026-11-15 (Linux) : vu pendant `J-02`, entrées du 2026-11-14 affichées après redémarrage.
- [x] **J-05** Messages en français à l'écran (hors ligne, fichier invalide, mauvais mot de passe).
      — PARTIEL 2026-11-15 : mauvais mot de passe et hors ligne (« sources indisponibles ») en français ; fichier
      invalide à la restauration reporté par l'utilisateur.
      — ÉCART ACCEPTÉ 2026-11-18 : écran en français ; pour une erreur non prévue, l'écran dit « Une erreur est
        survenue (détails dans À propos → Journal) » et seul le détail technique du journal reste en anglais.
- [x] **J-06** (phase 12, facultatif) Mettre le projet Supabase en pause depuis son tableau de bord, puis
      synchroniser → « Serveur de synchronisation indisponible… en pause ». Le réactiver ensuite (quelques
      minutes). Si le message est différent, copier le journal : le code d'erreur d'un projet en pause n'a
      jamais été observé.
      — OK 2026-11-18

## 7. Filets de sécurité (phase 11)
- [x] **B-01** Supprimer un ouvrage puis « Annuler » : il revient, aussi sur l'autre appareil après synchro.
      — OK 2026-11-15 (téléphone + PC, v0.1.0).
- [x] **B-02** Supprimer une série puis « Annuler » : la série et ses tomes reviennent.
      — OK 2026-11-15 (téléphone + PC, v0.1.0).
- [x] **B-03** Paramètres → Sauvegardes automatiques : une hebdomadaire au premier lancement (collection non vide).
      — OK 2026-11-15 (téléphone + PC, v0.1.0).
- [ ] **B-04** Import CSV de test → sauvegarde « Avant import CSV » → « Revenir à cette sauvegarde » : l'import
      disparaît, y compris sur l'autre appareil après synchro.
      — REPORTÉ (2026-11-15, choix de l'utilisateur).
- [x] **B-05** Ajouter un ouvrage sur l'autre appareil **sans synchroniser**, puis restaurer : il n'est pas
      supprimé (comportement attendu : synchroniser avant de restaurer).
      — OK 2026-11-15 (« a l'air ok » : rien d'anormal constaté).
- [x] **B-06** Exporter une sauvegarde automatique puis la restaurer par fichier.
      — OK 2026-11-15 (« a l'air ok » : rien d'anormal constaté).
- [x] **B-07** Après une restauration, une sauvegarde « Avant restauration » apparaît dans la liste et
      permet d'annuler la restauration.
      — OK 2026-11-15 (« a l'air ok » : rien d'anormal constaté).
- [x] **B-08** Restaurer un fichier avec « Fusionner » : ce qui manquait est ajouté, rien n'est supprimé.
      — OK 2026-11-15 (« a l'air ok » : rien d'anormal constaté).

## 8. Plateformes et packaging
- [x] **L-01** Linux : `packaging/linux/build_appimage.sh` → l'AppImage se lance, icône dans la fenêtre.
      — OK 2026-11-15 (AppImage v0.1.0, GNOME) : se lance ; pas d'icône dans le dock sans entrée de menu
      (normal pour une AppImage non intégrée) → intégration documentée dans le README (§ Linux : AppImage).
- [ ] **W-01** Windows : `flutter build windows --release --dart-define-from-file=env.json` compile
      (sinon : job `windows` de la CI).
      — REPORTÉ (2026-11-15, pas de PC Windows sous la main).
- [ ] **W-02** Windows : installateur ; installation sans droits administrateur ; mise à jour par-dessus.
      — REPORTÉ (2026-11-15, pas de PC Windows sous la main).
- [ ] **W-03** Windows : icône, notifications de retard, dialogues de fichiers, synchro.
      — REPORTÉ (2026-11-15, pas de PC Windows sous la main).
- [x] **A-01** *(reporté de la phase 14)* APK signé (clé `keytool` + `android/key.properties`, README) : installation OK.
      — OK 2026-11-15 (téléphone, version 0.0.1 de la Release) : APK arm64 de la Release `v0.0.1-test` installé par-dessus la version locale, données et connexion conservées.
- [x] **A-02** Une version plus récente s'installe par-dessus sans perte de données.
      — OK 2026-11-16 : v0.1.1 installée par-dessus la v0.1.0 (Releases), données et connexion conservées.
- [x] **A-03** Icône adaptative correcte sur l'écran d'accueil.
      — OK 2026-11-15 (téléphone).

## 9. CI, Releases et mises à jour (phase 12)
- [x] **Y-01** Après le push : onglet *Actions* → `CI` vert, y compris le job **windows** (premier essai).
      — OK 2026-11-14 (GitHub Actions)
- [x] **Y-02** *(reporté en phase 21)* Pousser un tag de test (`git tag v0.0.1-test && git push origin v0.0.1-test`) → *pre-release*
      avec 3 APK, l'AppImage et `Dupe-0.0.1-test-setup.exe`. Supprimer ensuite la Release et le tag
      (`git push --delete origin v0.0.1-test`). Une *pre-release* n'est jamais proposée comme mise à jour ;
      l'appli d'une version de test affiche `0.0.1` dans À propos.
      — OK 2026-11-15 (run #1, 7 min 39) : *pre-release* avec les 3 APK, l'AppImage et l'installateur ; APK arm64
      signé avec la clé de l'utilisateur (même SHA-256 que les builds locaux), sans email ni clé API dans `libapp.so`.
      Release et tag à supprimer après `A-01`. Notes : « Première version », les anciens commits « Phase N » (non
      conventionnels) sont rangés dans « Autres changements ».
- [x] **Y-03** Installé en v1.0.0 alors que v1.0.1 existe : « Version 1.0.1 disponible — Télécharger » au
      démarrage ; le bouton ouvre le bon fichier (APK de l'architecture du téléphone, AppImage, installateur).
      — OK 2026-11-16 : v0.1.0 → « Version 0.1.1 disponible — Télécharger », APK arm64 proposé.
- [x] **Y-04** Paramètres → Mises à jour → « Rechercher une mise à jour » ; désactiver le signalement.
      — OK 2026-11-16 (v0.1.1).
- [x] **Y-05** Workflow `Keep Supabase awake` lancé à la main (*Run workflow*) → vert : l'étape *Call
      keep_alive()* affiche `HTTP 200` et l'étape *Keep this scheduled workflow enabled* réussit.
      — OK 2026-11-15 : *Run workflow* vert : `HTTP 200` et workflow maintenu actif.
- [ ] **Y-06** Pas d'email d'avertissement de pause de Supabase dans les semaines suivantes (depuis la phase 16,
      la veille appelle une vraie fonction SQL plutôt qu'une requête refusée par la RLS).
- [x] **Y-07** À propos : la version affichée est celle du tag de la Release installée.
      — OK 2026-11-16 : « 0.1.1+2101 » (2101 = numéro 101 du tag + 2000 ajouté par `--split-per-abi` pour arm64).
- [x] **Y-08** « Rechercher une mise à jour » sur la dernière version → « Dupe est à jour ».
      — OK 2026-11-16 (v0.1.1, vu avec `Y-04`).
- [ ] **Y-09** (phase 16) Sur une branche de test : un fichier `.dart` mal formaté fait échouer l'étape
      *Formatting* de la CI ; un `.g.dart` modifié à la main fait échouer *Generated code is up to date*.
- [x] **Y-10** (phase 16) Le récapitulatif du job `test` affiche « Couverture des tests » et l'artefact
      `coverage` contient `lcov.info`.
      — PARTIEL 2026-11-15 : artefact `coverage` présent (30 Ko) ; le récapitulatif « Couverture des tests »
      du job `test` n'est pas lisible par l'API : à regarder sur GitHub.
      — OK 2026-11-15 (vu par l'utilisateur sur GitHub).
- [ ] **Y-11** (phase 16) Dependabot ouvre ses premières pull requests vers `dev` (une groupée par écosystème
      pour les mises à jour mineures et correctifs) ; leur CI passe ou signale une régénération.
      — EN ATTENTE 2026-11-15 : aucune PR Dependabot à ce jour (première exécution hebdomadaire à venir).
- [x] **Y-12** (phase 16) Le badge CI du README affiche l'état réel.
      — OK 2026-11-15 : badge filtré `?event=pull_request` → « CI - passing » (dernier run de PR vert).
- [x] **Y-14** (phase 17) Le job `supabase-tests` de la CI passe sur une pull request.
      — OK 2026-11-15 : `supabase-tests` vert sur la PR `dev` → `main` (run 43746943865), comme les 5 autres jobs.
- [x] **Y-16** (recette, obfuscation) Prochaine Release (`v0.1.1`) : elle contient aussi
      `dupe-0.1.1-symbols-android.zip`, `…-linux.zip`, `…-windows.zip` ; l'APK et l'AppImage obfusqués démarrent
      et fonctionnent normalement (clés saisies et sources désactivées conservées après la mise à jour) ; le journal
      reste en français et lisible (causes des couvertures : « HTTP 404 », « pas de réseau »).
      — OK 2026-11-16 : zips de symboles présents ; APK obfusqué fonctionnel, clés et réglages conservés, journal lisible.
- [ ] **Y-13** (au bout de 60 jours sans push, si l'occasion se présente) `Keep Supabase awake` est toujours
      actif dans l'onglet *Actions* (efficacité non documentée de la réactivation par l'API).

## 10. Données réelles
- [ ] **D-01** Import de la collection (CSV Mangacollec / CLZ / tableur) : correspondance des colonnes devinée.
      — À CONFIRMER (2026-11-15) : « a l'air ok ou à faire plus tard » ; non coché faute de résultat précis.
- [ ] **D-02** Réimporter le même fichier n'ajoute rien.
      — À CONFIRMER (2026-11-15) : « a l'air ok ou à faire plus tard » ; non coché faute de résultat précis.
- [ ] **D-03** Sauvegarde JSON → restauration sur un autre appareil vide.
      — À CONFIRMER (2026-11-15) : « a l'air ok ou à faire plus tard » ; non coché faute de résultat précis.
- [x] **D-04** Statistiques plausibles (dépenses, valeur, tomes lus, séries complètes).
      — OK 2026-11-15 (v0.1.0).
- [x] **D-05** Mode sombre lisible partout (bandeaux du scan, graphique).
      — OK 2026-11-15 (v0.1.0).

## 11. Clés des sources (phase 15)
Automatisé (phase 15) : la clé n'est ni dans une sauvegarde JSON, ni dans le journal, ni envoyée à Supabase ;
une clé saisie active la source sans redémarrage ; « Tester la clé » sur des réponses réelles enregistrées.
- [x] **K-01** Version **publiée** (sans clé compilée) : Paramètres → Sources → Comic Vine → *Clé API* →
      saisir la clé → *Tester la clé* → « Clé valide » → *Enregistrer* ; la recherche « Batman 3 » (type
      Comics) trouve des résultats.
      — OK 2026-11-15 (AppImage v0.1.0).
- [x] **K-02** Idem pour Google Books (clé restreinte à Books API) : une recherche par ISBN affiche couverture
      et résumé.
      — OK 2026-11-15 (AppImage v0.1.0).
- [x] **K-03** Clé volontairement fausse → « Clé refusée » ; mode avion → « Pas de connexion ».
      — OK 2026-11-15 (AppImage v0.1.0).
- [x] **K-04** Sur le deuxième appareil, la clé n'apparaît pas (elle n'est pas synchronisée) : la saisir aussi.
      — OK 2026-11-15 (téléphone en v0.1.0 : aucune clé reçue, saisies à part).
- [x] **K-05** `ENV_JSON` contenant `COMIC_VINE_API_KEY` (ou `OPEN_LIBRARY_CONTACT`) : le workflow Release
      échoue au job `check-env` avec le nom de la variable, jamais sa valeur (à vérifier en même temps que
      `Y-02`, puis la retirer du secret).
      — VÉRIFIÉ EN LOCAL 2026-11-15 (filtre jq de `check-env` : refuse les 3 variables, n'affiche que leur
      nom) ; `check-env` vert sur la vraie Release. Refus non constaté sur GitHub (facultatif).

## 12. Hooks, commits et tests d'intégration (phase 18)
Automatisé (phase 18) : vérification des messages (`tool/check_commit_msg.sh`) et notes de version
(`tool/ci/release_notes.sh`) testées sur un dépôt git temporaire ; les 4 parcours d'intégration passent sous Linux.
- [x] **H-01** `lefthook install` (README « Hooks git ») ; `git commit -m "Phase 19"` est refusé avec le format
      attendu ; `git commit -m "feat: …"` passe.
      — OK 2026-11-15 : commit au message de 103 caractères refusé par le hook, message conforme accepté.
- [ ] **H-02** Un fichier `.dart` mal formaté et stagé est reformaté et re-stagé au commit ; une erreur
      d'analyse bloque le commit.
- [ ] **H-03** `git push` lance `flutter test` et s'arrête si un test échoue.
- [ ] **H-04** Tests d'intégration sur le téléphone : `flutter test integration_test -d <id>` (3 parcours ;
      le parcours Magasin est sauté à cause de la caméra).
- [x] **Y-15** La Release de test (`Y-02`) a pour description les notes générées (groupées par type) ; le job
      `integration` de la CI est vert.
      — OK 2026-11-15 : notes de `v0.0.1-test` groupées par type (Nouveautés, Corrections, Documentation…) ;
      job `integration` vert sur les PR.

## 13. Widget d'écran d'accueil et recherche vocale (phase 19)
Automatisé (phase 19) : ouverture du scan depuis le widget (au lancement et appli ouverte), compteurs regroupés
et non renvoyés s'ils n'ont pas changé, découpage des phrases (« One Piece tome 107 », « tome 3 de Blacksad »,
nombres en lettres jusqu'à 999 999), ouverture du tome dicté / absence / recherche normale, explication du micro
une seule fois. Simulés : le plugin du widget et le micro.
- [x] **G-01** Ajouter le widget « Dupe » sur l'écran d'accueil : bouton « Scanner » et « N ouvrages » (puis
      « · N prêts en retard » s'il y en a).
      — OK 2026-11-16 (Xiaomi, Android 14).
- [x] **G-02** « Scanner » depuis l'écran d'accueil ouvre le scan en mode Magasin, appli fermée comme ouverte.
      — OK 2026-11-16 (Xiaomi, Android 14).
- [x] **G-03** Les compteurs suivent un ajout, une suppression, une synchro venant de l'autre appareil (en
      quelques secondes, appli ouverte).
      — OK 2026-11-16 (Xiaomi, Android 14).
- [x] **G-04** Chrono à froid (appli fermée, balayée des applis récentes) : du toucher sur « Scanner » à la
      caméra prête, **objectif < 2 s**. Noter la mesure et le modèle de téléphone.
      — OK 2026-11-16 (Xiaomi, Android 14) : caméra prête en moins de 2 s (mesure non chiffrée).
- [ ] **G-05** Thème du widget (2026-12-06) : téléphone en thème sombre, le widget a un fond sombre et un texte
      clair ; repasser le téléphone en thème clair : fond blanc et texte foncé (sans ouvrir l'appli).
      — sombre OK 2026-12-06 (Redmi Note 12 Pro+, capture par adb) ; passage en clair non vérifié.
- [x] **V-01** Android : micro de la barre de recherche → explication (une seule fois) → autorisation du micro
      demandée par Android → « J'écoute… ».
      — OK 2026-11-16 (Xiaomi, Android 14).
- [x] **V-02** « One Piece tome 107 » (ou un tome possédé) : la fiche du tome s'ouvre ; un tome absent ouvre la
      série avec « Tome N de … : absent de ta collection » ; « Dune » lance une recherche normale.
      — OK 2026-11-16 (Xiaomi, Android 14).
- [x] **V-03** Nombres dits en lettres (« Naruto volume douze »), et « Arrêter » / glisser le panneau vers le bas
      arrête l'écoute.
      — OK 2026-11-16 (Xiaomi, Android 14).
- [ ] **V-04** Windows : la dictée fonctionne (reconnaissance vocale de Windows) ; Linux : pas de bouton micro.


## 14. Couvertures hors ligne, stats de lecture, partage des envies (phase 20)
Automatisé (phase 20) : préchargement (chaque couverture une fois, photos `dupe-cover:` comprises, lignes
supprimées ignorées, échecs comptés et retentés au passage suivant), Wi-Fi seulement par défaut, arrêt dès la
perte de connexion puis reprise, désactivation, section Paramètres (état, taille, « Vider ») ; statistiques de
lecture sur un jeu calculé à la main ; date de lecture remplie en choisissant « Lu » dans le formulaire ;
filtres et texte partagés, image PNG produite. Simulés : la connexion (`connectivity_plus`) et le cache disque.
- [x] **O-01** Téléphone en Wi-Fi : Paramètres → Couvertures hors ligne passe à « Téléchargement : n / N » puis
      « N couvertures disponibles hors ligne », avec la place utilisée.
      — OK 2026-11-16 (« a l'air ok » : rien d'anormal constaté).
- [x] **O-02** **Critère de la phase** : mode avion, appli relancée : la collection (onglets, séries, fiches) et
      les envies s'affichent **avec leurs couvertures**. Pareil sur Linux sans réseau, **après un redémarrage
      du PC** (les couvertures ne sont plus dans `/tmp`).
      — OK 2026-11-16 (« a l'air ok » : rien d'anormal constaté).
- [x] **O-03** Sur données mobiles (Wi-Fi coupé) : « En attente du Wi-Fi », rien n'est téléchargé ; couper le
      Wi-Fi pendant un téléchargement l'interrompt ; « Wi-Fi seulement » décoché : le téléchargement reprend.
      — OK 2026-11-16 (« a l'air ok » : rien d'anormal constaté).
- [x] **O-04** « Vider » : la place retombe à ~0 Mo, les photos prises soi-même restent visibles ; toucher la
      ligne d'état relance le téléchargement.
      — OK 2026-11-16 (« a l'air ok » : rien d'anormal constaté).
- [x] **T-01** Statistiques → « Tomes lus par mois » : marquer un tome « Lu » (puce de la fiche, menu « lus
      jusqu'au tome N », ou formulaire) l'ajoute au mois courant ; la vue tableau donne les mêmes chiffres.
      — OK 2026-11-16 (« a l'air ok » : rien d'anormal constaté).
- [x] **T-02** Pile à lire, plus ancien tome, délai achat → lecture et séries abandonnées correspondent à ce
      qu'on sait de sa collection (les tomes lus avant la v3, sans date, sont seulement signalés).
      — OK 2026-11-16 (« a l'air ok » : rien d'anormal constaté).
- [x] **E-01** Envies → Partager : filtres par type et priorité, aperçu avec couvertures (vignette grise pour une
      couverture introuvable), « Afficher le prix max ».
      — OK 2026-11-16 (« a l'air ok » : rien d'anormal constaté).
- [x] **E-02** **Critère de la phase** : Android, « Partager l'image » → l'envoyer par message (WhatsApp,
      SMS…) : l'image est nette et lisible sur le téléphone du destinataire ; « Partager le texte » idem.
      — OK 2026-11-16 (« a l'air ok » : rien d'anormal constaté).
- [x] **E-03** Linux / Windows : « Partager l'image » ouvre « Enregistrer sous » (fichier PNG correct) ;
      « Partager le texte » copie la liste dans le presse-papiers.
      — OK 2026-11-16 (« a l'air ok » : rien d'anormal constaté).

## 15. Retours de recette Android (2026-11-15)
Automatisé (recette) : tome lu dans le titre (« Free Quest Tome 1 », « T01 »), collection d'éditeur numérotée
ignorée (« Folio junior » n° 1987), absence de Release GitHub silencieuse, « Voir la série » puis retour vers
l'onglet, onglet toujours ouvert sur sa liste, couverture d'une série = celle du premier tome, double retour pour
quitter, type du scan choisi et mémorisé, pastille « ? » pour un tome sans numéro, indicateur « lu »,
proposition d'ajouter les tomes précédents, « Compléter les couvertures manquantes » (adresses cassées
remplacées, photos gardées), vue et page par auteur. Simulés : les sources et le cache des couvertures.
- [x] **Q-01** Android : sur la liste d'un onglet, retour → « Appuie de nouveau sur retour pour quitter » ;
      un second appui dans les 2 s ferme l'appli, après 2 s il ne fait que réafficher le message.
      — OK 2026-11-18
- [x] **Q-02** Scanner en magasin un tome d'une série nouvelle (Free Quest 1, Jumeaux Fowl 3) : le formulaire
      propose de créer la bonne série (pas « Folio junior ») avec le bon numéro.
      — OK 2026-11-18
- [x] **Q-03** Ajouter le tome 9 possédé d'une série qui n'a que le 1 : « Il te manque 7 tomes avant le 9 » →
      Ajouter → les tomes 2 à 8 apparaissent en vert.
      — OK 2026-11-18
- [x] **Q-04** Plus → Qualité → « Compléter les couvertures manquantes » (déplacé des Paramètres le 2026-11-16) sur la vraie collection : progression,
      couvertures ajoutées visibles dans les listes ; le journal liste les livres restés sans couverture et les
      sources qui ont répondu ; « Télécharger maintenant » liste les adresses en échec avec leur cause.
      — OK 2026-11-18
- [x] **Q-05** Scan ouvert depuis Plus / le journal : choisir « BD » dans le menu de type ; au scan suivant
      ouvert hors d'un onglet, « BD » est déjà choisi.
      — OK 2026-11-18
- [x] **Q-06** Livres → « Par auteur » sur la vraie collection : un auteur écrit de deux façons selon la source
      n'apparaît qu'une fois ; sa page liste toutes ses séries et livres ; toucher un nom d'auteur sur une fiche
      ouvre la même page.
      — OK 2026-11-18
- [x] **Q-07** Recherche (locale, et en ligne par texte) : l'ISBN apparaît dans le sous-titre des livres.
      — OK 2026-11-16 : ISBN affiché quand la source en donne un (pas toujours en recherche en ligne : Open
      Library ou Comic Vine n'en fournissent pas pour tous les résultats).
- [x] **Q-08** Séries sans nombre total de tomes : barre **grise** (possédés / plus haut tome), distincte de la barre
      normale des séries dont le total est connu ; un appui long sur la barre grise explique « Progression estimée ».
      — OK 2026-11-16 : barre grise visible ; l'appui long sur la barre fine est difficile mais fonctionne.
- [x] **Q-09** Page d'un auteur → menu ⋮ → « Marquer les livres hors série comme lus » / « Tout marquer comme lu » :
      confirmation avec le nombre de livres, puis livres marqués « Lu » avec la date du jour.
      — OK 2026-11-16.
- [x] **Q-10** Tome créé vide (« Ajouter des tomes », ou « Il te manque … → Ajouter ») puis scanné en mode Magasin :
      « ISBN mémorisé », et la fiche du tome a maintenant couverture, auteurs, éditeur, prix (ce que tu avais saisi
      reste inchangé).
      — OK 2026-11-18
- [x] **Q-11** Envies : glisser un livre vers la gauche le retire, « Annuler » le remet.
      — OK 2026-11-18

## 16. Séries : nombre de tomes et vue liste (v4, phase 23)
Automatisé (phase 23) : seul un titre identique propose un total ; vérification depuis le menu d'une série et en
lot (propositions décochables, rien d'enregistré avant « Appliquer ») ; question au premier tome (pré-remplie,
« Plus tard ») ; vue liste avec titres propres, statut et choix mémorisé. Simulés : AniList et Comic Vine.
- [ ] **U-01** Manga suivi sans total (ex. One Piece) : ⋮ → « Vérifier le nombre de tomes » → total AniList
      proposé (nombre japonais) → Enregistrer → les tomes manquants apparaissent en gris, la barre devient normale.
      — PARTIEL 2026-11-16 : mangas français (Free Quest, Everdark, Oneira) introuvables sur AniList (œuvres non
      japonaises, comme Dreamland) ; comics : I hate Fairyland trouvé, nombre de l'édition américaine (annoncé) ;
      BD et livres : pas d'action (pas de source) — l'utilisateur attendait au moins une saisie manuelle.
      Corrigé : « Nombre total de tomes… » dans le menu de toutes les séries, saisie manuelle si rien n'est trouvé ;
      à revoir sur Kaamelott (BD) et Free Quest (manga introuvable).
- [x] **U-02** Plus → Qualité (anciennement Paramètres → Sources) → « Vérifier le nombre de tomes des séries » sur la vraie collection :
      propositions plausibles (titres identiques), décocher une erreur éventuelle, Appliquer.
      — OK 2026-11-16 : seul I hate Fairyland trouvé (mêmes limites que `U-01`).
- [ ] **U-07** (2026-12-02) « Vérifier le nombre de tomes des séries » se lance d'un appui dans Qualité, sans
      ouvrir de page (progression dans la tuile, comme les couvertures) ; à la fin, « Nombres de tomes proposés (N) »
      apparaît sous les compteurs, ouvre la liste à cocher, et disparaît après « Appliquer ».
      — ÉCHEC 2026-12-05 (Redmi Note 12 Pro+) : lancement dans la tuile et entrée « proposés (6) » OK, mais (1) le bouton « Appliquer » est caché sous le bouton Scanner ; (2) Everdark proposé à 6 tomes (MangaUpdates) alors que 7 sont possédés ; (3) le texte cite AniList, la source affichée est MangaUpdates. Non appliqué.
      — CORRIGÉ 2026-12-05 (les trois points), revérifié sur le téléphone : à valider par « Appliquer ».
- [ ] **U-03** Scanner le tome 1 d'une nouvelle série : « Combien de tomes compte la série ? » (pré-rempli pour un
      manga ou un comic si la source connaît la série, vide pour une BD) ; « Plus tard » ne change rien.
- [x] **U-04** Écran d'une série → icône liste : couvertures, « Tome N », titres propres des tomes (BnF), statut
      et « Lu » ; le choix liste/pastilles est conservé après redémarrage.
      — OK 2026-11-16 pour la vue liste ; souhaits : titres aussi dans la vue pastilles, et un vrai titre de tome
      (souvent seulement « Tome 1 » : le titre propre n'est connu que si la BnF le donne en titre principal).

## 17. Titres des tomes (v4, phase 24)
Automatisé (phase 24) : règle de remplissage (titre propre, sous-titre, vide), ajout depuis une source, tome vide
complété au scan, remplissage en lot par ISBN, CSV, migrations locale (v3) et Supabase (local), affichage.
- [ ] **I-00** **Avant d'installer cette version** : appliquer `supabase/migrations/20261116120000_volume_title.sql`
      dans le SQL Editor du projet Supabase (sinon la synchro est refusée).
- [ ] **I-01** Plus → Qualité → « Compléter les titres des tomes » : progression, puis des titres apparaissent
      sous les pastilles et dans la vue liste (Kaamelott, Jumeaux Fowl…).
- [ ] **I-02** Scanner le tome d'une série dont la notice a un titre propre : « Titre du tome » pré-rempli dans le
      formulaire, affiché sur la fiche et sous la pastille ; modifiable.
- [ ] **I-03** Synchro : un titre de tome saisi sur le téléphone arrive sur le PC ; l'export CSV a la colonne
      « Titre du tome ».

## 18. Qualité de la collection et ISBN manquants (v4, phase 22)
Automatisé (phase 22) : compteurs (sans ISBN, sans couverture, sans numéro, ressemble à un tome, série sans total),
complétion par scan avec ses contrôles (doublon, titre différent, passer), compteur qui baisse, puce de la fiche,
point sur les pastilles. Simulées : les sources.
- [ ] **C-01** Plus → Qualité de la collection : les compteurs correspondent à ce que tu sais de ta collection ;
      chaque ligne ouvre la liste des livres (ou séries) concernés.
- [ ] **C-02** **Critère de la phase** : « Compléter par scan » sur le téléphone, scanner **dix** livres à la suite ;
      le compteur « sans ISBN » baisse de dix, les livres gagnent couverture et infos manquantes.
- [ ] **C-03** Scanner un livre déjà dans la collection → « Cet ISBN est déjà celui de … » ; un autre livre que celui
      affiché → demande de confirmation.
- [ ] **C-04** Fiche d'un livre possédé sans ISBN → « ISBN manquant · scanner ». Par défaut : point sur les
      pastilles concernées, icône sur les lignes de la vue liste des tomes, et sur les séries, livres et auteurs qui ont
      des livres sans ISBN (nombre en appui long) ;
      Qualité → « Signaler les ISBN manquants » décoché → plus aucun indicateur.

## 19. Éditions et couvertures (v4, phase 25)
Automatisé (phase 25) : correspondance d'une autre édition (titre, auteur, numéro), couverture proposée puis gardée,
image refusée jamais reproposée (même sous une autre URL), autre image proposée, refus enregistré sur l'ouvrage
pour la synchro (2026-11-20, schéma v7), « autre édition » d'un livre hors série en magasin et homonyme ignoré. Simulées : les sources.
- [ ] **X-01** Plus → Qualité → « Compléter les couvertures manquantes » sur la vraie collection, puis
      Qualité → « Couvertures proposées » : les images proposées sont bien celles des bons livres (autre édition).
- [ ] **X-02** Garder une proposition → la couverture apparaît dans les listes ; en refuser une → cette image n'est
      plus proposée pour ce livre (ni sur l'autre appareil après synchro) ; une autre image peut l'être. **Avant
      d'installer** : appliquer `supabase/migrations/20261120120000_cover_refused.sql`.
- [ ] **X-03** En magasin, scanner un roman que tu possèdes dans une autre édition (poche / grand format) : bandeau
      vert « Tu as ce livre dans une autre édition ».

## 20. Photos de couverture : redressement et recadrage (v4, phase 29)
Automatisé (phase 29) : calcul de la perspective, orientation EXIF, suppression de l'EXIF, dimensions de sortie,
éditeur (valider, quart de tour), scanner simulé, recadrage d'une photo existante, purge des originaux.
- [ ] **PH-01** Téléphone : fiche d'un livre → appareil photo → le scanner Google s'ouvre, détecte la couverture
      posée de biais sur une table ; valider → couverture droite, sans bord de table, **en trois appuis au plus**.
      Essayer aussi en faible lumière et avec une couverture brillante (reflets).
- [ ] **PH-02** Téléphone en mode avion, **première** utilisation du scanner (ou services Google Play absents) : l'appli
      bascule sur l'appareil photo puis l'éditeur manuel (coins, loupe sous le doigt, quart de tour, ratio) ; aucun
      blocage. Le traitement ne fige pas l'écran.
- [ ] **PH-03** PC : fiche → bouton photo → choisir une photo prise de biais → éditeur ; placer les coins (zoom à la
      molette/pince) → Valider → couverture droite. Puis « Recadrer la couverture » (icône recadrage) → l'éditeur
      rouvre l'original, on peut refaire.
- [ ] **PH-04** La couverture envoyée sur Supabase (téléchargée sur l'autre appareil) ne contient aucune donnée EXIF
      (`exiftool` ou propriétés du fichier : ni position, ni appareil) ; Paramètres → « Photos originales » → Vider :
      les couvertures restent affichées.

## 21. Suggestions (v4, phase 30)
**Avant d'installer** : appliquer `supabase/migrations/20261116180000_recommendation_feedback.sql` (sinon la synchro
échoue). Automatisé : profil, classement, exclusions, moteur (réponses réelles), écran.
- [ ] **SU-01** Plus → Suggestions sur la vraie collection : au moins 5 des 10 premières paraissent pertinentes,
      chacune avec une raison compréhensible.
- [ ] **SU-02** « Pas intéressé » sur le téléphone → après synchro, la suggestion n'apparaît plus sur le PC
      (« Recalculer »). « Ajouter aux envies » → l'ouvrage est dans les envies.

## 22. Série complète depuis la BnF (v4, phase 37)
Automatisé : numéros BnF, regroupement par éditeur, choix de l'ISBN, plan sans doublon ni écrasement, écrans,
bouton du mode Magasin. Simulée : la BnF.
- [ ] **Z-01** Menu d'une série possédée sans ISBN (ex. Everdark) → « Compléter depuis la BnF » → Enregistrer : chaque
      tome a son ISBN ; un scan en magasin les reconnaît ensuite tout de suite.
- [ ] **Z-02** Onglet → « + » → « Série complète (BnF) » → une série de 20 tomes, « Possédés jusqu'au tome 12 »,
      Enregistrer : 12 tomes possédés avec ISBN, en moins de cinq appuis.
- [ ] **Z-03** Plus → Qualité → « Compléter les ISBN des séries (BnF) » sur la vraie collection : nombre d'ISBN
      ajoutés plausible ; les séries « à faire depuis leur menu » ont bien plusieurs éditions. En magasin, scanner
      un tome d'une série inconnue → « Ajouter la série complète » ouvre l'écran pré-rempli.

## 23. Dédicaces (v4, phase 31)
**Avant d'installer** : appliquer `supabase/migrations/20261117120000_signed_copies.sql` (sinon la synchro des ouvrages
échoue). Automatisé : migration, champs, photo ajoutée, plein écran, filtre, stylo, statistiques, archive
(restauration sur base vierge). Simulés : l'appareil photo, le stockage Supabase.
- [ ] **SG-01** Téléphone : modifier un tome → cocher « Dédicacé » (signataire pré-rempli), lieu, date, texte ; sur la
      fiche, ajouter deux photos (appareil photo) → plein écran, zoom, balayage.
- [ ] **SG-02** Après synchro, sur le PC : la dédicace et les deux photos apparaissent ; stylo sur la pastille et dans
      la liste ; filtre « Dédicacés » ; tuile « Dédicacés » des statistiques.
- [ ] **SG-03** Paramètres → « Archive complète » sur le téléphone, puis sur une installation propre (ou un autre
      compte) « Restaurer une archive complète » : collection et photos de dédicace revenues.

## 24. Nouvelles sources : MangaDex et MangaUpdates (v4, phase 32)
Automatisé : couverture française par tome (réponses réelles), application dans « Compléter les couvertures », nombre
de tomes MangaUpdates, repli AniList → MangaUpdates.
- [ ] **SR-01** Plus → Qualité → « Compléter les couvertures manquantes » : les tomes de Dreamland (4 et suivants) et
      d'Everdark reçoivent leur couverture française.
- [ ] **SR-02** Menu de la série Dreamland → « Nombre total de tomes… » : MangaUpdates propose 22 tomes (en cours).
      Paramètres → Sources : MangaDex et MangaUpdates désactivables.

## 25. Alertes de nouveautés (v4, phase 33)
**Avant d'installer** : appliquer `supabase/migrations/20261117180000_release_alerts.sql`. Automatisé : tomes suivants
(réponses BnF réelles), relevé d'un auteur, alerte unique et ignorée pour de bon, ajout aux envies. Simulées : BnF,
notifications.
- [ ] **AL-01** Plus → Nouveautés → « Vérifier maintenant » sur la vraie collection : les tomes parus après ton dernier
      tome d'une série suivie apparaissent (pas de déluge pour une série abandonnée : 3 au plus) ; notification
      « N nouveautés dans tes séries » ; « Ajouter aux envies » range le tome dans sa série. Dès la première
      vérification (recette 2026-11-20), les tomes et livres d'auteurs suivis parus cette année ou l'an dernier
      apparaissent ; une réédition (poche, club) d'un livre déjà vu ou possédé n'est pas annoncée.
      *2026-11-20 : une notification de nouveauté reçue sur le téléphone (le reste est encore à vérifier).*
- [ ] **AL-02** Cloche sur la page d'un auteur → Paramètres → Nouveautés : « 1 auteur suivi ». Une alerte ignorée sur le
      téléphone ne revient pas sur le PC après synchro (et pas en double si les deux vérifient).
- [ ] **AL-03** Tâche de fond (Android, 2026-11-20) : l'appli **fermée** (balayée des applis récentes) depuis plus
      d'un jour, en Wi-Fi, une nouveauté d'une série suivie donne la notification sans ouvrir l'appli ; l'alerte est
      dans Plus → Nouveautés à l'ouverture et passe sur le PC après synchro. Couper « Nouveautés » dans Paramètres →
      plus aucune vérification en fond. Automatisé : la tâche (vérifie, notifie, attend un jour, respecte le Wi-Fi) et
      sa planification ; simulés : WorkManager, BnF, notifications. Certains téléphones (Xiaomi) bloquent les tâches
      de fond : autoriser le démarrage automatique de Dupe si rien n'arrive.

## 26. Compte : code par e-mail (v4, phase 34)
Sans SMTP personnalisé, les e-mails Supabase n'ont qu'un lien : le **copier (appui long) sans l'ouvrir** et le coller
dans le champ « Code ou lien ». Automatisé : confirmation par code (faux puis bon, renvoi), mot de passe oublié avec
lien collé. Simulé : Supabase.
- [ ] **K2-01** Créer un compte avec une nouvelle adresse : coller le lien de l'e-mail de confirmation dans l'appli →
      connecté, synchro lancée.
- [ ] **K2-02** Déconnecté : « Mot de passe oublié ? » → e-mail reçu → coller son lien + nouveau mot de passe →
      connecté ; l'ancien mot de passe ne marche plus sur l'autre appareil.

## 27. Que lire maintenant ? et Série complète ! (2026-11-21, avant la 1.0)
Automatisé : choix d'un tome par série (le premier non lu, pas une série en cours de lecture, exemplaire lu compté),
tirage pondéré, « Un autre », « Je le commence », pile vide ; série complète annoncée après un ajout ici, pas après une
synchro ni un ajout en masse (plus de 5 séries). Simulé : rien (base en mémoire).
- [ ] **NR-01** Plus → « Que lire maintenant ? » sur la vraie collection : la proposition est un livre possédé non
      commencé, le tome suivant d'une série déjà commencée le dit ; « Un autre » change de livre ; « Je le commence »
      le passe « En cours » ; « Voir la fiche » ouvre sa fiche.
- [ ] **NR-02** Ajouter (scan, appui long sur une pastille, formulaire) le dernier tome manquant d'une série dont le
      nombre de tomes est connu → « Série complète : … ! 🎉 ». L'autre appareil, après synchro, n'affiche rien.

## 28. Journal de la tâche de fond (v5, phase 39)
- [ ] **BG-01** Téléphone, nouveautés activées : laisser l'appli fermée une journée → Paramètres → Nouveautés :
  « Dernier passage appli fermée » donne une date récente et un résultat (nouveautés, rien à faire ou échec).
- [ ] **BG-02** Couper le Wi-Fi avec « Wi-Fi seulement » actif, attendre un passage → résultat « rien à faire » ;
  puis Plus → À propos → Journal : les entrées de la tâche portent « tâche de fond » ; « Copier » les inclut.
- [ ] **BG-03** Journal → « Vider » : les entrées de la tâche disparaissent aussi et ne reviennent pas à la
  réouverture.

## 29. Sauvegardes vérifiées (v5, phase 40)
- [ ] **BV-01** Paramètres → « Vérifier un fichier de sauvegarde » sur une sauvegarde JSON exportée, puis sur une
  archive complète (téléphone et PC) : date, nombres d'ouvrages / séries / prêts et de photos plausibles ; rien n'a
  changé dans la collection.
  — OK partiel 2026-12-05 (Redmi Note 12 Pro+) : JSON lisible, date et nombres justes (lignes supprimées exclues), collection inchangée ; archive .zip et PC non testés.
- [x] **BV-02** Copier une sauvegarde sur le PC, en couper la fin dans un éditeur, la vérifier : « Ce fichier n'est
  pas une sauvegarde Dupe ».
  — OK 2026-12-05 (Redmi Note 12 Pro+, fichier coupé de moitié) : « Ce fichier n’est pas une sauvegarde Dupe ».
- [x] **BV-03** Paramètres → Sauvegardes automatiques → icône « Vérifier les sauvegardes » : toutes lisibles,
  « N sur N sauvegardes lisibles » ; les nouvelles affichent aussi le nombre de séries.
  — OK 2026-12-05 (Redmi Note 12 Pro+) : « 3 sur 3 sauvegardes lisibles », séries affichées sur la plus récente.

## 30. Doublons probables (v5, phase 41)
- [x] **DB-01** Plus → Qualité → « Doublons probables » (masqué quand il est à 0) sur la vraie collection : chaque groupe est un vrai doublon
  (même ISBN, ou même tome saisi deux fois) ; aucune autre édition (autre ISBN ou autre éditeur) n'y figure.
  — OK 2026-12-05 (Redmi Note 12 Pro+) : 0 doublon sur la vraie collection (aucun faux positif).
- [ ] **DB-02** Supprimer un livre d'un groupe → « Annuler » le remet ; supprimé pour de bon, il disparaît aussi sur
  l'autre appareil après synchro.
  — OK téléphone 2026-12-05 (exemplaire de test Gokurakugai tome 6) : supprimer puis « Annuler » le remet ; synchro PC restante.
- [ ] **DB-03** « Ce sont des exemplaires voulus » : le groupe ne revient plus (même après redémarrage) sur cet
  appareil ; sur l'autre appareil il est encore proposé (choix local).
  — OK téléphone 2026-12-05 : plus proposé après redémarrage forcé ; reste à voir sur le PC.

## 31. Raccourcis clavier (v5, phase 43)
Automatisé (Linux simulé, `keyboard_shortcuts_test.dart`) : Ctrl+1…5, Ctrl+F, Ctrl+N (rien dans Plus), Échap (aussi
pendant une saisie, rien sur la racine d'un onglet), F1, Ctrl+E et Suppr sur la fiche, F5, champ ISBN focalisé à
l'ouverture du scan, après le choix du mode et après chaque code, aucun raccourci sur Android. Simulé : le clavier.
- [ ] **KB-01** PC (Linux puis Windows), clavier AZERTY : Ctrl+1 à Ctrl+5 changent d'onglet **sans Maj** ; Ctrl+F ouvre la
  recherche, Échap y revient ; Ctrl+N dans l'onglet BD ouvre « Nouvel ouvrage » en BD ; F1 et Ctrl+/ (Maj+: sur
  AZERTY) ouvrent la liste des raccourcis.
- [ ] **KB-02** Douchette : Scanner → « Rafale » à la souris, puis dix livres à la douchette sans toucher la souris : chaque
  code part dans la file et le champ reste prêt ; Échap ferme le scan.
- [ ] **KB-03** Fiche d'un livre : Ctrl+E ouvre la modification, Échap revient ; Suppr demande confirmation, Échap annule.
  Pendant une saisie (formulaire, recherche), Suppr et les lettres restent du texte.
- [ ] **KB-04** Connecté : F5 lance la synchro (icône de la barre de recherche).

## 32. Grosse collection (v5, phase 44)
Automatisé : temps de calcul des onglets, de Qualité, des statistiques et de « Que lire maintenant ? » sur 5 300
livres et 400 séries (`large_collection_test.dart`, seuils) ; temps d'image du défilement d'un onglet et de
l'ouverture d'une série de 170 tomes en mode profil sur le téléphone (`integration_test/large_collection_perf_test.dart`,
lancé avec `flutter drive --profile`, voir son en-tête ; sauté en CI). Simulé : les couvertures (aucune image).
- [ ] **PF-01** Téléphone : `flutter test tool/large_collection_backup_test.dart`, puis installer l'APK de profil et
  copier `build/dupe-large-collection.json` dans Téléchargements (commandes en tête de ce fichier). L'appli
  « Dupe profil » s'installe **à côté** de Dupe (la vraie collection reste intacte) ; y restaurer le fichier
  (Plus → Paramètres → « Restaurer une sauvegarde » → Fusionner) : le défilement des onglets reste fluide, « Grande
  série » s'ouvre sans à-coup (ses lignes de pastilles apparaissent pendant l'animation, sans saut gênant), ses pastilles sont alignées en colonnes régulières (« HS » et numéros à trois
  chiffres lisibles, titres des tomes sous leur pastille), cocher un tome met les compteurs à jour tout de suite. Désinstaller ensuite
  « Dupe profil » (`adb uninstall dev.dupe.dupe.profile`).

## 33. Changer d'onglet (2026-12-05, hors plan)
Automatisé : déplacement d'une série et de ses tomes, fusion avec la série du même titre, livre hors série, depuis la
fiche et le menu de la série (`type_move_test.dart` ×2) ; « Tome I » rangé avec le tome 1 (`volume_grid_test.dart`).
- [ ] **OT-01** Téléphone, synchro active : ouvrir un tome d'une série mal classée (ex. une BD dans Mangas) →
  bouton « Changer d'onglet » (dossier avec flèche) → BD : « Déplacé dans BD », la fiche s'ouvre dans l'onglet BD,
  la série n'est plus dans Mangas et ses tomes sont tous dans BD. Sur le PC après synchro : même classement.

## 34. Même couverture servie par deux sources (v5, phase 45)
Automatisé : empreinte d'image (dHash) sur de vraies couvertures Google Books / Open Library (`cover_hash_test.dart` :
même couverture reconnue, autres couvertures distinctes), refus enregistré avec son empreinte et image identique
d'une autre source plus proposée (`cover_proposals_test.dart`). Simulées : les sources.
- [ ] **RC-01** Plus → Qualité → « Compléter les couvertures manquantes », puis « Couvertures proposées » : refuser
  une image ; relancer plusieurs fois « Compléter… » : la même image ne revient pas, même trouvée chez une autre
  source (vérifier « Trouvée via … ») ; une image vraiment différente peut encore être proposée. Sur l'autre appareil
  après synchro : idem (le refus voyage avec l'ouvrage, sans migration).

## 35. Accessibilité (v5, phase 47)
Automatisé : contraste du texte et boutons libellés sur 8 écrans (`accessibility_test.dart`), contraste des
pastilles en thème clair et sombre (`volume_slot_colors_test.dart`), icône et libellé TalkBack de chaque statut.
- [x] **AX-01** Téléphone, TalkBack activé : ouvrir une série ; chaque pastille est lue « Tome N, statut » avec
  lu / dédicacé / exemplaires / sans ISBN quand c'est le cas ; les boutons-icônes (Effacer une date, Rechercher
  du catalogue) annoncent leur rôle ; la barre de progression d'une série est annoncée.
  — OK 2026-12-06 (Redmi Note 12 Pro+, arbre d'accessibilité lu par adb, TalkBack non allumé) : « Tome 1,
  Possédé, Lu, 2 exemplaires », « Tome 2, Envie », « Tome 3, Manquant » ; « Effacer », « Rechercher » ;
  « 33, Tomes possédés sur le total de la série ». Pas de tome prêté ni dédicacé dans la vraie collection.
- [x] **AX-02** Sans les couleurs (Android : Accessibilité → Correction des couleurs → Nuances de gris) : dans une
  série, on distingue possédé (plein), prêté (poignée de main), envie (cœur), manquant (contour), lu (coche) ; la
  légende montre les mêmes icônes.
  — OK 2026-12-06 (Redmi Note 12 Pro+, capture passée en gris : la capture d'écran précède le filtre Android) :
  possédé, envie (cœur), manquant et lu distincts, légende avec les icônes, en portrait et en paysage.

## 36. Toucher une notification ouvre son écran (v6, phase 48)
Automatisé : table lien → écran (`app_links_test.dart`) ; lancement depuis une notification des nouveautés ou d'un
prêt, toucher appli ouverte, pas de second écran si déjà ouvert, lien inconnu sans effet
(`notification_taps_test.dart`). Simulé : le plugin des notifications (le lien qu'il remonte au toucher).
- [ ] **NT-01** Téléphone, appli **fermée** (balayée des applis récentes) : toucher la notification « Nouveautés »
  (tâche de fond ou vérification du jour) → l'écran Nouveautés s'ouvre ; « retour » mène à Plus.
- [ ] **NT-02** Même chose appli **en arrière-plan** (ouverte sur un autre onglet, puis écran d'accueil) : toucher
  la notification → Nouveautés.
- [ ] **NT-03** Rappel de prêt (le jour de retour à 10 h) ou « prêts en retard » : toucher la notification, appli
  fermée puis en arrière-plan → écran Prêts.
- [ ] **NT-04** Linux / Windows : toucher la notification « prêts en retard » du démarrage (ou son bouton
  « Ouvrir ») → écran Prêts, si le système remonte le toucher ; sinon l'appli passe seulement au premier plan
  (noter lequel).


## 37. Lectures en ligne (v6, phase 49)
Automatisé : numéro de chapitre trouvé dans l'adresse ou le titre, faux positifs (années, saisons, identifiants),
motif d'adresse appris (`chapter_share_test.dart`) ; règles de confirmation, +1, retard (`chapter_rules_test.dart`) ;
repository, partage reconnu ou à confirmer, presse-papiers, chapitres parus (`online_reads_repository_test.dart`) ;
synchro (`online_reads_sync_test.dart`, et Supabase local : `online_reads_supabase_test.dart`) ; migration v7 → v8 ;
écrans : trois partages de suite dont seul le premier demande, saut de plus de 20 chapitres, autre site associé,
numéro absent (`online_share_test.dart`), liste, +1 et « Annuler », retard MangaUpdates, fiche liée à une série,
suppression, presse-papiers sur PC (`online_reads_screen_test.dart`). Simulés : le partage Android (canal
`dev.dupe.dupe/share`), MangaUpdates, le presse-papiers.
Migration Supabase `20261206120000_online_reads.sql` à appliquer **avant** d'installer cette version.
- [ ] **OL-01** Téléphone, Chrome : sur la page d'un chapitre, ⋮ → Partager → Dupe. Premier partage : écran
  « Chapitre partagé » (titre et numéro devinés) → « Créer la lecture ». Lire le chapitre suivant, partager → pas
  d'écran, message « « Titre » : chapitre N » avec Annuler ; idem au troisième (**critère de la phase**). Chrome
  reste ouvert derrière ; une seule Dupe dans les applis récentes.
  — Relais vérifié 2026-12-06 (Redmi Note 12 Pro+, « Dupe profil », partage simulé par `am start` vers
  `ShareActivity`) : appli fermée → écran de confirmation ; appli ouverte puis en arrière-plan → mise à jour
  directe, une seule tâche. Reste à faire depuis la vraie feuille de partage de Chrome.
- [ ] **OL-02** Même chose avec un site de webtoons (adresse `…/episode-12/viewer?title_no=…`) et un site dont le
  numéro n'est que dans le titre : noter ce qui est reconnu ou demandé.
- [ ] **OL-03** Partager un chapitre plus ancien que le dernier lu, puis un chapitre 30 plus loin : l'écran demande
  confirmation avec la raison ; « Mettre à jour » applique.
- [ ] **OL-04** « Reprendre » ouvre la dernière adresse dans le navigateur ; « +1 chapitre » puis « Annuler ».
- [ ] **OL-05** Fiche → « MangaUpdates » → chercher la série, l'associer ; Plus → Lectures en ligne → ⋮ →
  « Vérifier les chapitres parus » : le retard s'affiche (« N chapitres de retard ») s'il y en a.
- [ ] **OL-06** Lier une lecture à une série de la collection : la page de la série affiche « Lu en ligne :
  chapitre N » ; la toucher ouvre la lecture.
- [ ] **OL-07** Synchro réelle (migration appliquée) : une lecture créée sur le téléphone apparaît sur le PC ; un +1
  sur le PC revient sur le téléphone.
- [ ] **OL-08** Linux / Windows : ⋮ → « Proposer l'adresse du presse-papiers » ; copier l'adresse du chapitre
  suivant dans le navigateur, revenir dans Dupe → message « Presse-papiers : … » → « Mettre à jour ». Réglage
  coupé : rien n'est proposé.
