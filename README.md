# CH Polaris

[![CI](https://github.com/pigozard/ch-polaris/actions/workflows/ci.yml/badge.svg)](https://github.com/pigozard/ch-polaris/actions/workflows/ci.yml)

Site web du Centre Hospitalier Polaris — établissement public de psychiatrie adulte, pédopsychiatrique et addictologie.

> Projet personnel : l'établissement, ses unités et ses données sont fictifs. Un bandeau le rappelle en haut de chaque page (`shared/_demo_banner.html.erb`).

## Stack

- **Ruby on Rails 7.1** — backend, routing, modèles
- **PostgreSQL** — base de données
- **Hotwire (Turbo + Stimulus)** — interactions frontend sans SPA
- **Importmap** — gestion des modules JS sans bundler
- **Bootstrap 5 + SCSS (Sprockets)** — styles, avec Font Awesome pour les icônes
- **Action Text** — contenu riche des actualités (affichage seulement, sans l'éditeur Trix)
- **Active Storage** — chargé pour Action Text, sans ses routes d'envoi de fichiers
- **I18n** — français par défaut (`config/locales/fr.yml`), repli sur l'anglais pour les textes non traduits

## Fonctionnalités

### Pages publiques

| Page | URL | Description |
|------|-----|-------------|
| Accueil | `/` | Hero à deux portes d'entrée, chiffres clés lus en base, bandeau d'urgence |
| Notre établissement | `/hopital` | Offre de soins, pôles, dernières actualités, contact (nombres de pôles, d'unités et de programmes lus en base) |
| Patients & proches | `/patients` | Hub patients, widget CMP, numéros d'urgence |
| Professionnels | `/professionnels` | Hub professionnels : annuaire, outils ETP, échelles cliniques |
| Annuaire | `/annuaire` | Toutes les unités, recherche par nom ou par besoin, filtres et détails |
| Plan | `/carte` | Plan SVG interactif de l'établissement |
| Catalogue ETP | `/etp` | Programmes d'éducation thérapeutique et leurs mois de recrutement |
| Actualités | `/actualites` | Liste et détail des actualités publiées |
| Préparer mon séjour | `/patients/preparer-mon-sejour` | Admission, documents, accès et stationnement par unité |
| Mes droits | `/patients/mes-droits` | Droits des patients et soins sans consentement, sans jargon |
| Outils | `/patients/outils` | Liste des exercices à faire chez soi |
| Cohérence cardiaque | `/patients/outils/coherence-cardiaque` | Respiration guidée « Respirez avec Clara » |
| Outils ETP | `/professionnels/outils-etp` | Bilan éducatif partagé et programmes ETP |
| Bilan éducatif partagé | `/professionnels/outils-etp/bep` | Support de l'entretien initial, à imprimer ou enregistrer en PDF |
| Échelles cliniques | `/professionnels/echelles` | Liste des échelles |
| CIWA-Ar | `/professionnels/echelles/ciwa-ar` | Sevrage alcoolique : cotation, score et interprétation |
| Mentions légales | `/mentions-legales` | Éditeur, hébergeur, données personnelles, crédits (lien en bas de chaque page) |

### Navigation et composants communs

- **Navbar** (`shared/_navbar.html.erb`) : jusqu'à 1100 px de large, les liens se replient derrière un bouton « Menu » (`nav_controller.js`), qui se ferme avec Échap ou au changement de page. Sans JavaScript, le bouton reste caché et les liens passent sur une deuxième ligne. Le téléphone du standard reste toujours visible.
- **Page active** : le helper `nav_current` pose `aria-current="page"` sur le lien de la page exacte et `aria-current="true"` sur la rubrique d'une sous-page (ex. « Mes droits » allume « Patients »).
- **Bandeau d'urgence** (`shared/_urgence.html.erb`) : un seul partiel, affiché sur l'accueil, la page patients, « Mes droits », « Préparer mon séjour » et la cohérence cardiaque. Les numéros 15, 112 et 3114 sont des liens `tel:`.
- **Liens retour** : les sous-pages ont un bouton « ← Retour à… » vers leur page parente ; les pages patients, professionnels, annuaire et plan renvoient à l'accueil.
- **Cartes des hubs** : une carte `hub-card--live` est un lien ; une carte `hub-card--soon` (badge « À venir ») est grisée par des couleurs explicites, sans opacité, pour garder des contrastes AA.

### Annuaire des unités (`/annuaire`)

L'annuaire sert aussi d'**outil d'orientation**, pour les patients comme pour les professionnels qui adressent un patient.

- Filtrage par pôle (chips colorées), par type et par recherche textuelle
- Panneau latéral au clic : contacts, horaires, règlement visite, secteurs géographiques
- Données JSON embarquées côté serveur, rendu client via Stimulus

**Recherche par nom ou par besoin**

- On peut taper un nom (« Persée »), un type (« cmp », « hôpital de jour ») ou un besoin avec ses propres mots (« bipolaire », « alcool », « maman », « ado »…)
- Chaque fiche trouvée par besoin indique pourquoi elle est proposée : « Proposé pour : Troubles bipolaires »
- Comparaison sans accents ni majuscules, en mots entiers (« père » ne trouve pas « espère ») ou par début de mot pendant la saisie (« accouch » trouve « accouchement »)
- **Sécurité** : toute recherche, quel que soit le mot tapé, affiche un encadré « En cas d'urgence » (15, 112, 3114, urgences psy) annoncé aux lecteurs d'écran
- Aucun diagnostic : c'est la personne qui nomme son besoin, l'annuaire indique seulement où s'adresser

**Dictionnaire des besoins (`config/orientation.yml`)**

13 besoins (troubles bipolaires, dépression, addictions, autisme, périnatalité, enfants, adolescents, psychose, personnes âgées, précarité, traumatisme collectif, proches et aidants, éducation thérapeutique), chacun relié à des unités par leur slug :

```yaml
- libelle: Troubles bipolaires
  mots: [bipolaire, bipolarite, maniaco, maniaco-depressif, humeur]
  unites: [centre-expert-capella, shedar]
```

Ajouter un mot-clé ou un besoin : modifier ce fichier (mots sans accents), puis redémarrer le serveur, car le fichier est lu une seule fois au démarrage. Un test vérifie que chaque slug cité existe bien dans les seeds.

### Widget "Trouver mon CMP" (page patients)

- Choix du public (adultes, enfants, adolescents) et saisie d'un code postal → CMP de secteur via la table `sectors`
- Résultat en Turbo Frame (sans rechargement) : contacts + horaires de consultation

### Catalogue ETP (`/etp`)

- Adresse lisible et stable par slug (`/etp/vivre-avec-un-trouble-bipolaire`), qui ne change pas quand on relance les seeds
- Introduction avant le catalogue : ce qu'est l'éducation thérapeutique (définition de l'OMS), l'UTEP (équipe, missions, adresse et horaires lus en base) et les conditions d'accès communes à tous les programmes (`EtpProgram::ACCESS_CONDITIONS`)
- Chaque programme a ses objectifs, ses ateliers numérotés (`objectives`, `workshops`) et peut être ouvert aux proches ; `prerequisites` ne garde que les précisions propres au programme

- Filtre par pathologie (liens simples, fonctionne sans JavaScript)
- Fiche programme en deux colonnes : « L'essentiel » (durée, format, lieu, prochain recrutement) et le contact de l'UTEP à droite ; à gauche, le public concerné, les conditions en check-list (dont le diagnostic posé par un psychiatre et attesté par un courrier médical), « Comment participer ? » en 3 étapes et une frise des 12 mois de recrutement
- Prochain recrutement calculé à partir de la date du jour, pour que la page ne vieillisse jamais
- Contact de l'UTEP (lu en base) et bouton `mailto:` pré-rempli — aucune donnée stockée sur le site

### Actualités (`/actualites`)

- URL lisible par slug (`/actualites/journee-mondiale-sante-mentale-2025`)
- Seules les actualités publiées sont visibles ; un brouillon renvoie une 404
- Contenu riche via Action Text

### Préparer mon séjour (`/patients/preparer-mon-sejour`)

- Logigramme de l'admission (HTML/CSS, lisible par les lecteurs d'écran) : deux entrées, hospitalisation programmée (bureau des entrées) ou arrivée par les urgences psychiatriques (admission faite sur place), puis trois étapes communes numérotées
- Documents et affaires à apporter en check-lists illustrées ; renvoi vers l'annuaire pour le règlement propre à chaque unité
- Une carte par parking avec ses unités, générée depuis la base (scope `Unit.hospitalization`, regroupement par `parking_info`) ; accès PMR signalé

### Mes droits en psychiatrie (`/patients/mes-droits`)

- Questions en langage courant, chacune avec une réponse « En bref »
- Questions dépliables avec `<details>` : fonctionne au clavier et sans JavaScript
- Droits de tout patient, soins sans consentement, contacts (Maison des Usagers lue en base, recours extérieurs)

### Outils (`/patients/outils`)

Chaque outil est une action de `ToolsController`, avec sa propre vue dans `app/views/tools/`.

**Cohérence cardiaque — « Respirez avec Clara »**

- Rythme 5 s / 5 s (6 respirations par minute), séance de 3, 5 ou 10 minutes, règle 365
- Clara est dessinée en SVG et animée par un controller Stimulus (`breathing_controller.js`) : le disque grandit à l'inspiration, les cheveux flottent et des bulles montent à l'expiration
- Préparation « Videz l'air », pause et reprise, barre d'espace, pause automatique quand l'onglet est masqué, écran maintenu allumé (Wake Lock)
- Compteur de séances du jour stocké dans le `localStorage` : rien n'est envoyé au serveur
- Respecte `prefers-reduced-motion` ; boucle d'animation et écouteurs arrêtés dans `disconnect()` (navigation Turbo)
- CSS isolé sous le préfixe `breath-` / `--b-` pour ne pas entrer en conflit avec le reste du site

Ajouter un outil : une route sous `patients/outils/…`, une action dans `ToolsController`, une vue, une carte dans `tools/index.html.erb` et des tests.

### Outils ETP (`/professionnels/outils-etp`)

**Bilan éducatif partagé** (`/professionnels/outils-etp/bep`)

- Support de l'entretien initial, en 5 parties : mon histoire, ma situation, ma santé, mes projets, participation à l'ETP
- Formulaire sans action ni `name` : rien ne peut être envoyé au serveur, rien n'est gardé dans le navigateur (données de santé)
- Le controller Stimulus `bep_controller.js` prévient avant de quitter la page si le bilan est rempli, et adapte la hauteur des zones de texte pour l'impression
- Mise en page dédiée à l'impression, pour l'enregistrer en PDF

**Programmes** : chaque programme ETP a une carte grisée « À venir », non cliquable, tant qu'il n'a pas d'outil de séance. Pour en ajouter un : le coder dans `etp_tools/program.html.erb`, puis transformer la carte du programme en lien (commentaire dans `etp_tools/index.html.erb`).

### Échelles cliniques (`/professionnels/echelles`)

**CIWA-Ar — sevrage alcoolique** (`/professionnels/echelles/ciwa-ar`)

- 10 items, score sur 67, contenu dans le modèle sans table `CiwaAr` (`app/models/ciwa_ar.rb`)
- Score calculé en direct par `scale_controller.js` et interprétation selon trois seuils : absent ou léger (0–9), modéré (10–15), sévère (16 et plus)
- Comme le BEP : rien n'est enregistré, impression ou PDF pour reporter la cotation dans le dossier

Ajouter une échelle : une route sous `professionnels/echelles/…`, une action dans `ScalesController`, une vue, une carte dans `scales/index.html.erb` et des tests.

## Organisation du code

| Controller | Rôle |
|------------|------|
| `PagesController` | Pages éditoriales (accueil, hubs, annuaire, plan, séjour, droits) et widget CMP |
| `EtpProgramsController` | Catalogue ETP (`index`, `show`) |
| `NewsController` | Actualités (`index`, `show` par slug) |
| `ToolsController` | Outils pour les patients |
| `EtpToolsController` | Outils ETP des professionnels (BEP, outils par programme) |
| `ScalesController` | Échelles cliniques des professionnels |

| Modèle sans table | Rôle |
|-------------------|------|
| `Orientation` | Lit `config/orientation.yml` et fournit à chaque unité ses besoins (`Orientation.needs_for(unit)`), embarqués dans le JSON de l'annuaire |
| `CiwaAr` | Items, score maximal et seuils d'interprétation de l'échelle CIWA-Ar |

**Accès libre, sans compte** : le site est une démo, il n'a ni connexion, ni back-office, ni formulaire qui enregistre des données. Comme il ne collecte aucune donnée personnelle, il n'a pas d'obligations RGPD à gérer. Il n'utilise donc aucune gem d'authentification. Le contenu se met à jour via les seeds (`db/seeds.rb`).

Principes d'accessibilité suivis : contrastes AA, liens et boutons utilisables au clavier, filtres en simples liens, `aria-live` pour les contenus qui changent, numéros d'urgence (15, 112, 3114) cliquables sur les pages patients, page active signalée dans la navbar (`aria-current`), site utilisable sur mobile, un titre d'onglet propre à chaque page (`content_for :title`, suivi de « — CH Polaris »).

### Conventions du site

- **Données fictives** : numéros de téléphone dans la plage réservée à la fiction (05 36 49 xx xx), emails en `.fictif`, aucun nom de région ou de groupement hospitalier réel. Un test le vérifie dans les vues, les seeds, les pages d'erreur et ce README (`test/integration/fictional_contacts_test.rb`).
- **Polices hébergées sur le site** (DM Sans, Cormorant Garamond) dans `app/assets/fonts/` : aucun appel à Google Fonts, donc l'adresse IP des visiteurs n'est pas transmise.
- **Icônes** : Font Awesome, jamais d'emoji (sauf ✕ des boutons « Fermer » et ☕ du plan).
- **Pages d'erreur** (`public/404.html`, `422.html`, `500.html`) : statiques, en français, avec un retour à l'accueil, les numéros d'urgence et le bandeau « site fictif ».
- **Favicon et icône iPhone** dans `public/`.
- **JavaScript** : les contrôleurs Stimulus s'importent par leur nom dans l'importmap (`controllers/annuaire_controller`), jamais en relatif (`./annuaire_controller`), qui répond 404 en production. Un test le vérifie.

### Sécurité et confidentialité

- **Lecture seule** : toutes les routes sont en GET (Action Mailbox et Action Cable ne sont pas chargés, Active Storage n'expose pas ses routes d'envoi). Un test le vérifie (`test/integration/read_only_routes_test.rb`).
- **Content Security Policy** (`config/initializers/content_security_policy.rb`) : tout vient du site lui-même ; les scripts écrits dans une page portent un nonce gardé en session (`content_security_policy_nonce`).
- **Pas d'indexation** : balise `<meta name="robots">` et en-tête `X-Robots-Tag: noindex, nofollow`. `robots.txt` laisse les robots lire les pages, sinon ils ne verraient pas cette consigne.
- **Adresses autorisées en production** (`config.hosts`) : `*.herokuapp.com`, plus un nom de domaine éventuel dans la variable `APP_HOST`.
- **Logs** : le code postal tapé dans « Trouver mon CMP » est masqué (`[FILTERED]`).

## Modèles

```
Pole ─┬─ Unit ─┬─ Schedule
      │        ├─ Sector
      │        ├─ UnitRegulation
      │        └─ EtpProgram ── EtpSession
      └─ News (Action Text)

Orientation (config/orientation.yml, sans table) ── besoins → Unit (par slug)
```

## Installation

```bash
bundle install
bin/rails db:create db:migrate db:seed
bin/rails server
```

## Déploiement (Heroku)

```bash
heroku config:set RAILS_MASTER_KEY=$(cat config/master.key)   # une seule fois
heroku run bin/rails db:migrate                                # après un déploiement qui contient des migrations
heroku run bin/rails db:seed                                   # remplit (ou remet à zéro) le contenu de démonstration
```

Les dates des actualités et des sessions ETP sont calculées à partir du jour du seed : relancer `db:seed` de temps en temps pour qu'elles restent à jour.

## Qualité

```bash
bin/rails test           # tests (Minitest)
bundle exec rubocop      # style du code
bundle exec brakeman     # failles de sécurité
```

La CI GitHub (`.github/workflows/ci.yml`) lance ces trois vérifications à chaque push, avec une base PostgreSQL.

Points connus :
- Rails 7.1 n'est plus maintenu : l'alerte Brakeman correspondante est ignorée (`config/brakeman.ignore`) en attendant la montée de version.
- La gem `json` est bloquée sous la version 3, incompatible avec Rails 7.1.
- Le compilateur Sass (`sassc`) ne gère pas les fonctions CSS `min()` / `max()` mélangeant des unités : utiliser `width: 100%` + `max-width` à la place.
