# DOPER

Application d'entraînement hybride (force, volume, course, rameur, Hyrox) avec progression automatique des charges et des allures.

Anciennement APEX, récupérée depuis l'artifact claude.ai « APEX » pour être développée ici.

## Lancer

Fichier unique, sans build : ouvrir `index.html` dans un navigateur, ou servir le dossier :

```sh
python3 -m http.server 8000
# puis http://localhost:8000
```

Les données sont stockées dans `localStorage` (clé `apex3`, conservée depuis APEX pour ne pas perdre les données). Publiée comme artifact claude.ai, l'app synchronise aussi l'état via `window.claude.use('db')` / `('user')` ; hors claude.ai ce bloc est ignoré.

## Version ordinateur

Même app, même adresse : au-delà de 1000 px de large, menu latéral et page d'accueil **Tableau de bord** (`viewDash()`) : grille de 12 colonnes avec 4 indicateurs (prépa, semaine, mouvement clé, 3 km), grande courbe, prochaine séance, zones ATHX, volume, semaine et dernières séances. Menu : Tableau de bord, Aujourd'hui, Calendrier, Progrès, Historique, Réglages), séance du jour en deux colonnes, Progrès et Réglages en colonnes. **Historique** liste toutes les séances enregistrées ; cliquer une ligne ouvre la séance pour la modifier et la réenregistrer (la progression se recalcule). Les données viennent du même compte Supabase que le téléphone.

## Mobilité

Une routine guidée par séance (`MOB`, `MOVES`, `mobFor()`) : épaules avant Push, hanches et chaîne arrière avant Pull, chevilles et squat avant Legs, activation avant les runs, corps entier avant le MetCon, récupération les jours de repos et après la sortie longue. Lecteur plein écran avec minuteur, côtés gauche et droit, bips de transition.

## Sauvegarde en ligne (Supabase)

Réglages → « Sauvegarde en ligne » : compte e-mail + mot de passe. Chaque profil est une ligne de `doper_profiles` (`user_id`, `profile_id`, `state` jsonb), protégée par RLS : chacun ne voit que ses lignes. Schéma à coller une fois dans le SQL Editor : `supabase/schema.sql`.

- Chaque modification est envoyée 1,5 s après (`cloudPush`), et une synchro complète a lieu à l'ouverture, au retour du réseau et au retour dans l'app (`cloudSync`). Profil par profil, la version la plus récente gagne, sauf un profil sans séance face à un historique en ligne.
- Sur un nouveau téléphone : « J'ai déjà un compte » dès l'écran d'accueil récupère tout.
- Hors ligne, l'app fonctionne comme avant ; le service worker ne met jamais en cache les requêtes Supabase.
- Exporter / Restaurer une sauvegarde `.json`, avec ou sans compte.

## Profils et partage

- **Profils** : toucher l'avatar en haut à droite pour passer d'un profil à l'autre ou en ajouter un. Chaque profil a son prénom, ses records (charges max, poids, 10 km), son programme et son historique. Index des profils dans `doper-profiles` ; le premier profil garde la clé `apex3`, les suivants `apex3:<id>`.
- **Partager** : Réglages → « Partager DOPER avec un ami » envoie le lien de l'app. Sur son téléphone, l'ami crée son propre profil ; ses données restent chez lui.

## Objectif force

Réglages → « Objectif force », par profil : discipline (Force athlétique, Haltérophilie, Streetlifting), 1RM visé par mouvement et date de compétition. Les mouvements de la discipline passent en principal dans les séances de force (`sessItems()`) : Force → squat, développé couché, soulevé de terre en 5 séries ; Street → tractions et dips lestés en tête du lundi ; Haltéro → snatch et clean (lundi), clean & jerk (mercredi), total = snatch + clean & jerk, avec un cycle dédié en séries courtes (`WAVE_OLY`). Les 10 derniers jours avant la compétition, moins de séries à même intensité. L'onglet Progrès affiche le total et chaque mouvement face à l'objectif.

## Prépa ATHX

Réglages → Programme → « Prépa ATHX », par profil (les autres profils gardent le programme hybride). Semaine en push / pull / legs, un seul entraînement par jour :

- **Lundi Push** : push press / jerk (1RM au-dessus de la tête de la zone force), développé couché, dips lestés, incliné haltères, élévations latérales, triceps.
- **Mardi 3 km + SkiErg** : fractionné à l'allure 3 km (Riegel depuis l'allure 10 km, ou objectif 3 km), puis relais de SkiErg calibrés sur un test de 10 min. Fichier Garmin pour la partie course.
- **Mercredi Pull** : soulevé de terre (3RM), tractions lestées, rowing buste appuyé, soulevé de terre roumain, shrugs, face pull, curl marteau. Zone 2 en option.
- **Jeudi Legs** : squat (2RM), fentes bulgares, hip thrust, leg curl, mollets debout.
- **Samedi MetCon X** (rameur, DB ground-to-overhead, DB bench, sandbag squats et carry, burpees par-dessus le banc), en duo. **Dimanche** sortie longue.

Phases calées sur la date de l'ATHX (`athxInfo()`) : base 4 semaines (cycle classique), spécifique 4 semaines (triples puis doubles lourds, `WAVE_SPEC`, simulation complète 2 semaines avant), affûtage (moins de séries, même intensité), semaine de course. L'onglet Progrès suit la zone force (1RM, 2RM, 3RM estimés), le 3 km et le SkiErg face aux objectifs.

## Objectif course

Réglages → « Objectif course », par profil : distance (5 km, 10 km, semi, marathon), temps visé et date. Le fractionné change de format selon la distance, les allures visent l'objectif (au plus 6 s/km plus vite que le niveau estimé depuis l'allure 10 km, formule de Riegel), la sortie longue et la zone 2 s'allongent pour semi et marathon, et les 2 dernières semaines avant la course le volume baisse de 40 % (affûtage). Sans objectif, le programme vise le 10 km comme avant. L'onglet Progrès affiche l'estimation actuelle face au temps visé.

## Widget iPhone

Les web apps ne peuvent pas créer de widget iOS : DOPER passe par l'app gratuite **Scriptable**. Réglages → « Widget pour l'écran d'accueil » copie un script pré-rempli (prénom, début du cycle, lien de l'app). Le widget affiche la séance du jour, la semaine du cycle et une phrase de motivation qui change chaque jour ; le toucher ouvre DOPER. Le code du widget est `doperWidget()` dans `index.html`.

## Installer sur iPhone

DOPER est une PWA : elle s'installe depuis Safari et s'ouvre en plein écran, hors ligne.

1. Héberger le dépôt avec GitHub Pages : Settings → Pages → Source « Deploy from a branch », branche `claude/apex-musculation-app-15najw`, dossier `/ (root)`.
2. Sur l'iPhone, ouvrir `https://cedricrobert2000-ship-it.github.io/Project/` dans **Safari**.
3. Partager → « Sur l'écran d'accueil » → Ajouter.

Pour publier une mise à jour, pousser sur la branche puis incrémenter `VERSION` dans `sw.js` ; l'app se met à jour à l'ouverture suivante (réseau d'abord).

## Séances de course sur Garmin

Chaque séance de run (fractionné, zone 2, sortie longue) a un bouton « Télécharger pour Garmin (.fit) ». Il génère un fichier FIT *workout* structuré (échauffement, répétitions avec allure cible, récup, retour au calme), validé avec le SDK FIT officiel de Garmin.

Mettre le fichier sur la montre (Forerunner 965) : brancher la montre en USB à un ordinateur et copier le `.fit` dans le dossier `GARMIN/NewFiles`. Au débranchement, la séance apparaît dans Entraînement → Mes entraînements. Sur Mac, la montre est en MTP : utiliser OpenMTP.

## Structure

- `index.html` — toute l'app (HTML, CSS, JS vanilla).
  - **Programme** : `LIFTS` (6 mouvements de force), `WAVE` (cycle de 4 semaines : 5×5 à 80 %, 5×4 à 85 %, 4×3 à 90 %, décharge), `HYP` (exercices de volume en double progression), `SESSIONS`, `SCHEDULE` (planning lundi → dimanche), `WODS` (Hyrox).
  - **Prescriptions** : `forcePresc`, `hypPresc`, `runPresc`, `ergoPresc`.
  - **Moteur de progression** : `finish()` ajuste les training max (Epley + AMRAP), les charges de volume, l'allure 10 km et la base rameur 2000 m ; réenregistrer une séance annule puis réapplique le delta.
  - **Vues** : Aujourd'hui, Semaine, Progrès, Réglages, onboarding.
- `manifest.webmanifest`, `sw.js`, `icons/` — installation PWA et cache hors ligne.
- `design/forerunner-965/` — maquettes de l'app montre Garmin Forerunner 965 (454×454, rond) pour une séance de force : séance du jour, exercice en cours, reps réalisées, repos, fin de séance. Format `.dc.html` du canvas Design claude.ai, `canvas.json` = index.

## Partage en lecture seule

Réglages → Sauvegarde en ligne → **Créer un lien lecture seule**. Le lien (`?voir=JETON`) ouvre l'app avec les données en ligne du profil : tableau de bord, calendrier, séances, progrès, historique. Rien n'est modifiable ni enregistré chez la personne qui regarde. **Désactiver le lien** coupe l'accès immédiatement.

À activer une fois : coller `supabase/share.sql` dans Supabase (SQL Editor → Run). Il crée la table `doper_shares` (un jeton par profil, RLS : le propriétaire seul gère ses liens) et la fonction `doper_shared(t)` qui ne renvoie un profil qu'avec le jeton exact.
