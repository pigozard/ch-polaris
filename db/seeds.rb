puts "🧹 Cleaning database..."
News.destroy_all
EtpSession.destroy_all
EtpProgram.destroy_all
UnitRegulation.destroy_all
Sector.destroy_all
Schedule.destroy_all
Unit.destroy_all
Pole.destroy_all

puts "⭐ Creating poles..."

cassiopee = Pole.create!(
  name: "Pôle Cassiopée",
  slug: "cassiopee",
  description: "Le Pôle Cassiopée assure la prise en charge psychiatrique des adultes du secteur nord du territoire de Novapolis. Il regroupe trois unités d'hospitalisation, le CMP de secteur, un hôpital de jour et un CATTP de proximité.",
  color: "#3B82F6",
  position: 1,
  transversal: false
)

orion = Pole.create!(
  name: "Pôle Orion",
  slug: "orion",
  description: "Le Pôle Orion couvre le secteur sud du territoire de Novapolis. Il propose une offre complète de soins psychiatriques adultes, de l'hospitalisation complète aux soins ambulatoires, avec trois unités d'hospitalisation et des structures de proximité.",
  color: "#8B5CF6",
  position: 2,
  transversal: false
)

lyra = Pole.create!(
  name: "Pôle Lyra",
  slug: "lyra",
  description: "Le Pôle Lyra est dédié aux prises en charge spécialisées en addictologie et réhabilitation psychosociale. Il accueille des patients adultes orientés par les équipes de secteur sur l'ensemble du territoire.",
  color: "#F97316",
  position: 3,
  transversal: false
)

pleiades = Pole.create!(
  name: "Pôle Pléiades",
  slug: "pleiades",
  description: "Le Pôle Pléiades assure la prise en charge psychiatrique des enfants et adolescents de 0 à 17 ans sur l'ensemble du territoire de Novapolis. Il dispose d'unités d'hospitalisation, d'hôpitaux de jour et de CMP dédiés par tranche d'âge.",
  color: "#22C55E",
  position: 4,
  transversal: false
)

polaris_pole = Pole.create!(
  name: "Pôle Polaris",
  slug: "polaris-transversal",
  description: "Le Pôle Polaris regroupe les structures transversales de l'établissement : CUMP, centres experts, UTEP, Maison des Usagers et équipes mobiles. Il intervient en appui et en ressource pour l'ensemble des pôles et du territoire.",
  color: "#94A3B8",
  position: 5,
  transversal: true
)

puts "🏥 Creating units..."

# ── PÔLE CASSIOPÉE ──────────────────────────────────────
andromede = Unit.create!(
  pole: cassiopee,
  name: "Unité Andromède",
  slug: "andromede",
  unit_type: "ward_open",
  capacity: 20,
  phone: "05 36 49 01 01",
  email: "andromede@ch-polaris.fictif",
  description: "Unité d'hospitalisation complète ouverte accueillant des adultes en soins libres. L'équipe pluridisciplinaire propose un accompagnement individualisé orienté vers le rétablissement et la préparation active de la sortie.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P1 — accès par l'entrée principale",
  svg_zone_id: "zone-andromede",
  position: 1
)

persee = Unit.create!(
  pole: cassiopee,
  name: "Unité Persée",
  slug: "persee",
  unit_type: "ward_closed",
  capacity: 15,
  phone: "05 36 49 01 02",
  email: "persee@ch-polaris.fictif",
  description: "Unité d'hospitalisation complète fermée accueillant des adultes en soins sans consentement et en situation de crise aiguë. Cadre sécurisé, soins intensifs et évaluation clinique approfondie.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P1 — accès par l'entrée principale",
  svg_zone_id: "zone-persee",
  position: 2
)

shedar = Unit.create!(
  pole: cassiopee,
  name: "Unité Shédar",
  slug: "shedar",
  unit_type: "ward_open",
  capacity: 20,
  phone: "05 36 49 01 03",
  email: "shedar@ch-polaris.fictif",
  description: "Unité d'hospitalisation complète ouverte spécialisée dans la prise en charge des troubles de l'humeur et des dépressions sévères. Approche thérapeutique intégrative et soutien à la réinsertion.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P1 — accès par l'entrée principale",
  svg_zone_id: "zone-shedar",
  position: 3
)

cmp_cassiopee = Unit.create!(
  pole: cassiopee,
  name: "CMP Val-Nord",
  slug: "cmp-val-nord",
  unit_type: "cmp",
  audience: "adult",
  capacity: nil,
  phone: "05 36 49 01 04",
  email: "cmp.valnord@ch-polaris.fictif",
  description: "Centre Médico-Psychologique du secteur nord. Lieu pivot du soin ambulatoire, il assure les consultations psychiatriques, le suivi infirmier et l'orientation vers les structures adaptées pour les habitants du secteur nord de Novapolis.",
  address: "45 avenue de la Nébuleuse, 99997 Novapolis-Nord",
  pmr_accessible: true,
  parking_info: "Stationnement en voirie — zone bleue",
  svg_zone_id: "zone-cmp-valnord",
  position: 4
)

Unit.create!(
  pole: cassiopee,
  name: "HDJ Céphée",
  slug: "hdj-cephee",
  unit_type: "hdj",
  capacity: 20,
  phone: "05 36 49 01 05",
  email: "hdj.cephee@ch-polaris.fictif",
  description: "Hôpital de Jour proposant des soins à temps partiel pour les adultes du secteur nord. Activités thérapeutiques groupales, ateliers de réhabilitation et suivi médical ambulatoire.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P1 — accès par l'entrée principale",
  svg_zone_id: "zone-hdj-cephee",
  position: 5
)

Unit.create!(
  pole: cassiopee,
  name: "CATTP Pégase",
  slug: "cattp-pegase",
  unit_type: "cattp",
  capacity: 12,
  phone: "05 36 49 01 06",
  email: "cattp.pegase@ch-polaris.fictif",
  description: "Centre d'Accueil Thérapeutique à Temps Partiel proposant des activités de soutien et de socialisation pour les patients stabilisés du secteur nord.",
  address: "8 rue de la Voie Lactée, 99996 Saint-Astre",
  pmr_accessible: false,
  parking_info: "Parking municipal à 200m",
  svg_zone_id: "zone-cattp-pegase",
  position: 6
)

# ── PÔLE ORION ──────────────────────────────────────────
betelgeuse = Unit.create!(
  pole: orion,
  name: "Unité Bételgeuse",
  slug: "betelgeuse",
  unit_type: "ward_open",
  capacity: 20,
  phone: "05 36 49 02 01",
  email: "betelgeuse@ch-polaris.fictif",
  description: "Unité d'hospitalisation complète ouverte du secteur sud. Accueil en soins libres, projet thérapeutique individualisé et préparation active de la sortie en lien avec le CMP de secteur.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P2 — accès par l'entrée sud",
  svg_zone_id: "zone-betelgeuse",
  position: 1
)

rigel = Unit.create!(
  pole: orion,
  name: "Unité Rigel",
  slug: "rigel",
  unit_type: "ward_closed",
  capacity: 15,
  phone: "05 36 49 02 02",
  email: "rigel@ch-polaris.fictif",
  description: "Unité d'hospitalisation complète fermée du secteur sud. Prise en charge des situations de crise aiguë et des soins sans consentement, avec évaluation clinique et orientation vers la suite du parcours.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P2 — accès par l'entrée sud",
  svg_zone_id: "zone-rigel",
  position: 2
)

saiph = Unit.create!(
  pole: orion,
  name: "Unité Saiph",
  slug: "saiph",
  unit_type: "ward_open",
  capacity: 20,
  phone: "05 36 49 02 03",
  email: "saiph@ch-polaris.fictif",
  description: "Unité d'hospitalisation complète ouverte du secteur sud, spécialisée dans la prise en charge des troubles psychotiques stabilisés et des programmes de réhabilitation précoce.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P2 — accès par l'entrée sud",
  svg_zone_id: "zone-saiph",
  position: 3
)

cmp_orion = Unit.create!(
  pole: orion,
  name: "CMP Belvédère",
  slug: "cmp-belvedere",
  unit_type: "cmp",
  audience: "adult",
  capacity: nil,
  phone: "05 36 49 02 04",
  email: "cmp.belvedere@ch-polaris.fictif",
  description: "Centre Médico-Psychologique du secteur sud. Consultations psychiatriques, suivi infirmier et coordination du parcours de soins ambulatoire pour les adultes résidant dans le secteur sud de Novapolis.",
  address: "3 boulevard des Étoiles, 99995 Belvédère",
  pmr_accessible: true,
  parking_info: "Parking gratuit attenant",
  svg_zone_id: "zone-cmp-belvedere",
  position: 4
)

Unit.create!(
  pole: orion,
  name: "HDJ Bellatrix",
  slug: "hdj-bellatrix",
  unit_type: "hdj",
  capacity: 20,
  phone: "05 36 49 02 05",
  email: "hdj.bellatrix@ch-polaris.fictif",
  description: "Hôpital de Jour du secteur sud. Soins à temps partiel, ateliers thérapeutiques groupaux et accompagnement vers l'autonomie pour les patients du secteur sud.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P2 — accès par l'entrée sud",
  svg_zone_id: "zone-hdj-bellatrix",
  position: 5
)

Unit.create!(
  pole: orion,
  name: "CATTP Mintaka",
  slug: "cattp-mintaka",
  unit_type: "cattp",
  capacity: 12,
  phone: "05 36 49 02 06",
  email: "cattp.mintaka@ch-polaris.fictif",
  description: "Centre d'Accueil Thérapeutique à Temps Partiel du secteur sud. Activités groupales de soutien et accompagnement à la réinsertion sociale et professionnelle.",
  address: "17 rue du Méridien, 99998 Novapolis-Sud",
  pmr_accessible: true,
  parking_info: "Stationnement en voirie",
  svg_zone_id: "zone-cattp-mintaka",
  position: 6
)

# ── PÔLE LYRA ───────────────────────────────────────────
vega = Unit.create!(
  pole: lyra,
  name: "Unité Véga",
  slug: "vega",
  unit_type: "ward_open",
  capacity: 20,
  phone: "05 36 49 03 01",
  email: "vega@ch-polaris.fictif",
  description: "Unité de réhabilitation psychosociale en hospitalisation complète ouverte. Programme structuré visant le rétablissement fonctionnel, la remédiation cognitive et la réinsertion socioprofessionnelle.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P1 — accès par l'entrée principale",
  svg_zone_id: "zone-vega",
  position: 1
)

altair = Unit.create!(
  pole: lyra,
  name: "Unité Altaïr",
  slug: "altair",
  unit_type: "ward_closed",
  capacity: 15,
  phone: "05 36 49 03 02",
  email: "altair@ch-polaris.fictif",
  description: "Unité d'addictologie en hospitalisation complète. Prise en charge des sevrages complexes, des comorbidités psychiatriques et élaboration du projet thérapeutique personnalisé.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P1 — accès par l'entrée principale",
  svg_zone_id: "zone-altair",
  position: 2
)

Unit.create!(
  pole: lyra,
  name: "CSAPA Lyra",
  slug: "csapa-lyra",
  unit_type: "csapa",
  capacity: nil,
  phone: "05 36 49 03 03",
  email: "csapa.lyra@ch-polaris.fictif",
  description: "Centre de Soins, d'Accompagnement et de Prévention en Addictologie. Accueil ambulatoire, consultations médicales et sociales, accompagnement au sevrage et réduction des risques.",
  address: "18 rue de la Comète, 99994 Bellerive",
  pmr_accessible: true,
  parking_info: "Stationnement en voirie",
  svg_zone_id: "zone-csapa-lyra",
  position: 3
)

Unit.create!(
  pole: lyra,
  name: "HDJ Deneb",
  slug: "hdj-deneb",
  unit_type: "hdj",
  capacity: 18,
  phone: "05 36 49 03 04",
  email: "hdj.deneb@ch-polaris.fictif",
  description: "Hôpital de Jour de réhabilitation psychosociale. Programme intensif d'ateliers thérapeutiques, remédiation cognitive et entraînement aux habiletés sociales.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P1 — accès par l'entrée principale",
  svg_zone_id: "zone-hdj-deneb",
  position: 4
)

# ── PÔLE PLÉIADES ────────────────────────────────────────
maia = Unit.create!(
  pole: pleiades,
  name: "Unité Maia",
  slug: "maia",
  unit_type: "ward_open",
  capacity: 12,
  phone: "05 36 49 04 01",
  email: "maia@ch-polaris.fictif",
  description: "Unité d'hospitalisation complète ouverte pour adolescents de 12 à 17 ans. Soins libres, scolarisation maintenue sur site et accompagnement familial intensif.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P3 — accès par l'entrée pédiatrique",
  svg_zone_id: "zone-maia",
  position: 1
)

alcyone = Unit.create!(
  pole: pleiades,
  name: "Unité Alcyone",
  slug: "alcyone",
  unit_type: "ward_closed",
  capacity: 10,
  phone: "05 36 49 04 02",
  email: "alcyone@ch-polaris.fictif",
  description: "Unité d'hospitalisation complète fermée pour adolescents. Accueil en situation de crise, soins sans consentement à la demande d'un tiers et évaluations diagnostiques approfondies.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P3 — accès par l'entrée pédiatrique",
  svg_zone_id: "zone-alcyone",
  position: 2
)

cmp_pleiades = Unit.create!(
  pole: pleiades,
  name: "CMP Les Comètes",
  slug: "cmp-les-cometes",
  unit_type: "cmp",
  audience: "child",
  capacity: nil,
  phone: "05 36 49 04 03",
  email: "cmp.cometes@ch-polaris.fictif",
  description: "CMP de pédopsychiatrie pour enfants de 0 à 11 ans. Consultations diagnostiques, bilans développementaux, suivis thérapeutiques et guidance parentale sur l'ensemble du territoire.",
  address: "5 allée des Comètes, 99993 Hauterive",
  pmr_accessible: true,
  parking_info: "Parking gratuit attenant",
  svg_zone_id: "zone-cmp-cometes",
  position: 3
)

cmp_electre = Unit.create!(
  pole: pleiades,
  name: "CMP Électre",
  slug: "cmp-electre",
  unit_type: "cmp",
  audience: "teen",
  capacity: nil,
  phone: "05 36 49 04 04",
  email: "cmp.electre@ch-polaris.fictif",
  description: "CMP dédié aux adolescents de 12 à 17 ans. Consultations psychiatriques, suivis psychologiques, groupes thérapeutiques et coordination avec les établissements scolaires du territoire.",
  address: "22 rue des Pléiades, 99992 Val-Serein",
  pmr_accessible: true,
  parking_info: "Parking gratuit attenant",
  svg_zone_id: "zone-cmp-electre",
  position: 4
)

Unit.create!(
  pole: pleiades,
  name: "HDJ Méropé",
  slug: "hdj-merope",
  unit_type: "hdj",
  capacity: 15,
  phone: "05 36 49 04 05",
  email: "hdj.merope@ch-polaris.fictif",
  description: "Hôpital de Jour pour enfants de 6 à 11 ans. Soins intensifs à temps partiel, ateliers thérapeutiques, soutien aux apprentissages et travail avec les familles.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P3 — accès par l'entrée pédiatrique",
  svg_zone_id: "zone-hdj-merope",
  position: 5
)

Unit.create!(
  pole: pleiades,
  name: "HDJ Taygète",
  slug: "hdj-taygete",
  unit_type: "hdj",
  capacity: 15,
  phone: "05 36 49 04 06",
  email: "hdj.taygete@ch-polaris.fictif",
  description: "Hôpital de Jour pour adolescents de 12 à 17 ans. Programme thérapeutique structuré, groupes de pairs, préparation à l'autonomie et articulation avec les dispositifs de droit commun.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P3 — accès par l'entrée pédiatrique",
  svg_zone_id: "zone-hdj-taygete",
  position: 6
)

Unit.create!(
  pole: pleiades,
  name: "CATTP Astérope",
  slug: "cattp-asterope",
  unit_type: "cattp",
  capacity: 8,
  phone: "05 36 49 04 07",
  email: "cattp.asterope@ch-polaris.fictif",
  description: "CATTP adolescents. Activités thérapeutiques groupales, soutien à la socialisation et accompagnement vers les dispositifs de droit commun.",
  address: "9 impasse de la Grande Ourse, 99991 Fontmerle",
  pmr_accessible: false,
  parking_info: "Parking gratuit attenant",
  svg_zone_id: "zone-cattp-asterope",
  position: 7
)

Unit.create!(
  pole: pleiades,
  name: "SESSAD Célène",
  slug: "sessad-celene",
  unit_type: "sessad",
  capacity: 10,
  phone: "05 36 49 04 08",
  email: "sessad.celene@ch-polaris.fictif",
  description: "Service d'Éducation Spéciale et de Soins À Domicile. Accompagnement des enfants et adolescents présentant des troubles psychiques dans leur milieu de vie naturel.",
  address: "30 avenue de la Lune, 99996 Saint-Astre",
  pmr_accessible: true,
  parking_info: "Parking gratuit attenant",
  svg_zone_id: "zone-sessad-celene",
  position: 8
)

Unit.create!(
  pole: pleiades,
  name: "CAMSP Étoile",
  slug: "camsp-etoile",
  unit_type: "camsp",
  capacity: nil,
  phone: "05 36 49 04 09",
  email: "camsp@ch-polaris.fictif",
  description: "Centre d'Action Médico-Sociale Précoce. Dépistage, diagnostic et accompagnement précoce des enfants de 0 à 6 ans présentant des troubles du développement ou des risques de handicap.",
  address: "2 rue de l'Aurore, 99994 Bellerive",
  pmr_accessible: true,
  parking_info: "Parking gratuit attenant",
  svg_zone_id: "zone-camsp",
  position: 9
)

Unit.create!(
  pole: pleiades,
  name: "Unité Calypso",
  slug: "unite-calypso",
  unit_type: "expert_center",
  capacity: nil,
  phone: "05 36 49 04 10",
  email: "calypso@ch-polaris.fictif",
  description: "Unité spécialisée dans la prise en charge des enfants et adolescents présentant des Troubles du Spectre Autistique (TSA). Bilans diagnostiques, guidance parentale et programmes d'intervention comportementale.",
  address: "5 allée des Comètes, 99993 Hauterive",
  pmr_accessible: true,
  parking_info: "Parking gratuit attenant",
  svg_zone_id: "zone-calypso",
  position: 10
)

# ── PÔLE POLARIS (TRANSVERSAL) ───────────────────────────
Unit.create!(
  pole: polaris_pole,
  name: "CUMP Polaris",
  slug: "cump-polaris",
  unit_type: "cump",
  capacity: nil,
  phone: "05 36 49 05 01",
  email: "cump@ch-polaris.fictif",
  description: "Cellule d'Urgence Médico-Psychologique. Intervient lors d'événements traumatiques collectifs pour assurer le soutien psychologique immédiat des victimes, des témoins et des professionnels.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P1 — accès par l'entrée principale",
  svg_zone_id: "zone-cump",
  position: 1
)

Unit.create!(
  pole: polaris_pole,
  name: "Centre Expert Sirius",
  slug: "centre-expert-sirius",
  unit_type: "expert_center",
  capacity: nil,
  phone: "05 36 49 05 02",
  email: "sirius@ch-polaris.fictif",
  description: "Centre Expert en dépression résistante. Évaluation pluridisciplinaire et prise en charge des patients en situation d'échec thérapeutique, avec accès à des protocoles spécialisés.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P1 — accès par l'entrée principale",
  svg_zone_id: "zone-sirius",
  position: 2
)

Unit.create!(
  pole: polaris_pole,
  name: "Centre Expert Arcturus",
  slug: "centre-expert-arcturus",
  unit_type: "expert_center",
  capacity: nil,
  phone: "05 36 49 05 03",
  email: "arcturus@ch-polaris.fictif",
  description: "Centre Expert Autisme Adulte. Bilans diagnostiques approfondis, accompagnement thérapeutique spécialisé et soutien à l'inclusion professionnelle des personnes autistes adultes.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P1 — accès par l'entrée principale",
  svg_zone_id: "zone-arcturus",
  position: 3
)

Unit.create!(
  pole: polaris_pole,
  name: "Centre Expert Capella",
  slug: "centre-expert-capella",
  unit_type: "expert_center",
  capacity: nil,
  phone: "05 36 49 05 04",
  email: "capella@ch-polaris.fictif",
  description: "Centre Expert Troubles Bipolaires. Éducation thérapeutique spécialisée, prévention des rechutes et optimisation des traitements de stabilisation de l'humeur.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P1 — accès par l'entrée principale",
  svg_zone_id: "zone-capella",
  position: 4
)

utep = Unit.create!(
  pole: polaris_pole,
  name: "UTEP Étoile Polaire",
  slug: "utep-etoile-polaire",
  unit_type: "utep",
  capacity: nil,
  phone: "05 36 49 05 05",
  email: "utep@ch-polaris.fictif",
  description: "Unité Transversale d'Éducation du Patient. Coordonne et développe les programmes d'éducation thérapeutique du patient pour l'ensemble de l'établissement, en lien avec les équipes soignantes des cinq pôles.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P1 — accès par l'entrée principale",
  svg_zone_id: "zone-utep",
  position: 5
)

Unit.create!(
  pole: polaris_pole,
  name: "La Maison Boussole",
  slug: "maison-boussole",
  unit_type: "users_house",
  capacity: nil,
  phone: "05 36 49 05 06",
  email: "boussole@ch-polaris.fictif",
  description: "Maison des Usagers ouverte à tous les patients, familles et proches. Espace d'information, d'écoute et de soutien animé par des associations de patients et de familles partenaires de l'établissement.",
  address: "1 place de l'Étoile, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P1 — accès par l'entrée principale",
  svg_zone_id: "zone-boussole",
  position: 6
)

Unit.create!(
  pole: polaris_pole,
  name: "EMPP Lumière",
  slug: "empp-lumiere",
  unit_type: "empp",
  capacity: nil,
  phone: "05 36 49 05 07",
  email: "empp.lumiere@ch-polaris.fictif",
  description: "Équipe Mobile Psychiatrie Précarité. Intervient auprès des personnes en situation de grande précarité présentant des troubles psychiques, en lien étroit avec les acteurs sociaux du territoire.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: false,
  parking_info: "Parking P1 — accès par l'entrée principale",
  svg_zone_id: "zone-empp-lumiere",
  position: 7
)

Unit.create!(
  pole: polaris_pole,
  name: "EMPP Aurore",
  slug: "empp-aurore",
  unit_type: "empp",
  capacity: nil,
  phone: "05 36 49 05 08",
  email: "empp.aurore@ch-polaris.fictif",
  description: "Équipe Mobile Psychiatrie Personne Âgée. Évaluations et interventions à domicile ou en EHPAD pour les personnes âgées présentant des troubles psychiques, en coordination avec les équipes gériatriques.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: false,
  parking_info: "Parking P1 — accès par l'entrée principale",
  svg_zone_id: "zone-empp-aurore",
  position: 8
)

Unit.create!(
  pole: polaris_pole,
  name: "ULPSY Polaris",
  slug: "ulpsy-polaris",
  unit_type: "ulpsy",
  capacity: nil,
  phone: "05 36 49 05 09",
  email: "ulpsy@ch-polaris.fictif",
  description: "Unité de Liaison Psychiatrique. Intervient dans les services de médecine et de chirurgie du territoire pour les patients présentant des comorbidités psychiatriques nécessitant une expertise spécialisée.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P1 — accès par l'entrée principale",
  svg_zone_id: "zone-ulpsy",
  position: 9
)

Unit.create!(
  pole: polaris_pole,
  name: "Unité Polaris Longue Durée",
  slug: "polaris-longue-duree",
  unit_type: "long_stay",
  capacity: 25,
  phone: "05 36 49 05 10",
  email: "longue-duree@ch-polaris.fictif",
  description: "Unité de soins de longue durée pour patients nécessitant une prise en charge psychiatrique au long cours dans un cadre hospitalier sécurisé et adapté.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P1 — accès par l'entrée principale",
  svg_zone_id: "zone-longue-duree",
  position: 10
)

Unit.create!(
  pole: polaris_pole,
  name: "EPIC Aurèle",
  slug: "epic-aurele",
  unit_type: "crisis_unit",
  capacity: nil,
  phone: "05 36 49 05 11",
  email: "epic@ch-polaris.fictif",
  description: "Équipe Psychiatrique d'Intervention et de Crise. Intervient 24h/24 pour toute situation de crise psychiatrique aiguë, en lien avec le SAMU, les urgences générales et les partenaires du territoire.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P1 — accès par l'entrée principale",
  svg_zone_id: "zone-epic",
  position: 11
)

Unit.create!(
  pole: polaris_pole,
  name: "Urgences Psy Polaris",
  slug: "urgences-psy-polaris",
  unit_type: "crisis_unit",
  capacity: nil,
  phone: "05 36 49 05 12",
  email: "urgences-psy@ch-polaris.fictif",
  description: "Service d'Évaluation de Crise et d'Orientation Psychiatrique. Assure l'évaluation clinique des patients en situation de crise et leur orientation vers la structure de soins la plus adaptée.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P1 — accès par l'entrée principale",
  svg_zone_id: "zone-urgences-psy",
  position: 12
)

Unit.create!(
  pole: polaris_pole,
  name: "Unité Éclipse",
  slug: "unite-eclipse",
  unit_type: "ward_open",
  capacity: 12,
  phone: "05 36 49 05 13",
  email: "eclipse@ch-polaris.fictif",
  description: "Unité Post-Urgence. Accueille les patients en sortie de crise aiguë pour une stabilisation à court terme avant orientation vers le parcours de soins adapté.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P1 — accès par l'entrée principale",
  svg_zone_id: "zone-eclipse",
  position: 13
)

Unit.create!(
  pole: polaris_pole,
  name: "Unité Aube",
  slug: "unite-aube",
  unit_type: "perinatal",
  capacity: nil,
  phone: "05 36 49 05 14",
  email: "aube@ch-polaris.fictif",
  description: "Unité de Psychiatrie Périnatale. Accompagnement des femmes enceintes et des mères présentant des troubles psychiques en période périnatale, en lien avec les maternités du territoire.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P1 — accès par l'entrée principale",
  svg_zone_id: "zone-aube",
  position: 14
)

Unit.create!(
  pole: polaris_pole,
  name: "Centre Ressources Autisme Novapolis",
  slug: "cra-novapolis",
  unit_type: "expert_center",
  capacity: nil,
  phone: "05 36 49 05 15",
  email: "cra@ch-polaris.fictif",
  description: "Centre Ressources Autisme du territoire de Novapolis. Bilans diagnostiques, accompagnement des familles, formation des professionnels et coordination des parcours pour les personnes autistes.",
  address: "12 rue des Astres, 99999 Novapolis",
  pmr_accessible: true,
  parking_info: "Parking P1 — accès par l'entrée principale",
  svg_zone_id: "zone-cra",
  position: 16
)

Unit.create!(
  pole: polaris_pole,
  name: "MAS Les Étoiles",
  slug: "mas-les-etoiles",
  unit_type: "mas",
  capacity: 30,
  phone: "05 36 49 05 18",
  email: "mas@ch-polaris.fictif",
  description: "Maison d'Accueil Spécialisée. Accueille des adultes en situation de handicap psychique sévère nécessitant un accompagnement permanent et une surveillance médicale continue.",
  address: "7 chemin des Nébuleuses, 99997 Novapolis-Nord",
  pmr_accessible: true,
  parking_info: "Parking dédié sur site",
  svg_zone_id: "zone-mas",
  position: 19
)

puts "🕐 Creating schedules..."

[andromede, shedar, betelgeuse, saiph, vega, maia].each do |unit|
  Schedule.create!(
    unit: unit,
    schedule_type: "visiting",
    opens_at: "14:00",
    closes_at: "19:00",
    note: "2 visiteurs maximum par patient — présentation obligatoire à l'accueil de l'unité"
  )
end

[persee, rigel, altair, alcyone].each do |unit|
  Schedule.create!(
    unit: unit,
    schedule_type: "visiting",
    opens_at: "14:00",
    closes_at: "18:00",
    note: "Visites soumises à validation préalable par l'équipe soignante — modalités communiquées lors de l'admission"
  )
end

[cmp_cassiopee, cmp_orion, cmp_pleiades, cmp_electre].each do |unit|
  Schedule.create!(
    unit: unit,
    schedule_type: "consultation",
    opens_at: "08:30",
    closes_at: "17:30",
    note: "Sur rendez-vous — lundi au vendredi"
  )
  Schedule.create!(
    unit: unit,
    schedule_type: "phone",
    opens_at: "08:30",
    closes_at: "17:30",
    note: "Accueil téléphonique du lundi au vendredi"
  )
end

Unit.where(unit_type: "hdj").each do |unit|
  Schedule.create!(
    unit: unit,
    schedule_type: "consultation",
    opens_at: "08:30",
    closes_at: "16:30",
    note: "Du lundi au vendredi — sur orientation médicale"
  )
end

Unit.where(unit_type: "cattp").each do |unit|
  Schedule.create!(
    unit: unit,
    schedule_type: "consultation",
    opens_at: "09:00",
    closes_at: "16:00",
    note: "Du lundi au vendredi"
  )
end

Unit.where(unit_type: %w[utep users_house empp ulpsy cump expert_center csapa]).each do |unit|
  Schedule.create!(
    unit: unit,
    schedule_type: "consultation",
    opens_at: "09:00",
    closes_at: "17:00",
    note: "Du lundi au vendredi — sur rendez-vous"
  )
end

puts "📍 Creating sectors..."

sectors_nord = [
  { postal_code: "99999", city: "Novapolis" },
  { postal_code: "99997", city: "Novapolis-Nord" },
  { postal_code: "99996", city: "Saint-Astre" },
  { postal_code: "99994", city: "Bellerive" },
  { postal_code: "99993", city: "Hauterive" }
]
sectors_sud = [
  { postal_code: "99998", city: "Novapolis-Sud" },
  { postal_code: "99995", city: "Belvédère" },
  { postal_code: "99992", city: "Val-Serein" },
  { postal_code: "99991", city: "Fontmerle" }
]

sectors_nord.each { |s| Sector.create!(unit: cmp_cassiopee, **s) }
sectors_sud.each { |s| Sector.create!(unit: cmp_orion, **s) }

# Les CMP de pédopsychiatrie couvrent l'ensemble du territoire (répartition par âge)
[cmp_pleiades, cmp_electre].each do |cmp|
  (sectors_nord + sectors_sud).each { |s| Sector.create!(unit: cmp, **s) }
end

puts "📋 Creating unit regulations..."

forbidden = ["téléphone portable", "ordinateur", "alcool", "médicaments personnels non validés par l'équipe", "objets tranchants", "cordons et lacets", "briquet"].to_json
allowed = ["livres et magazines", "vêtements personnels sans cordon", "photos de proches", "jeux de société", "produits d'hygiène non alcoolisés"].to_json

[andromede, shedar, betelgeuse, saiph, vega, maia].each do |unit|
  UnitRegulation.create!(
    unit: unit,
    max_visitors: 2,
    forbidden_items: forbidden,
    allowed_items: allowed,
    visiting_notes: "Les visites ont lieu tous les jours de 14h à 19h. Les mineurs de moins de 12 ans ne sont pas admis sans accord médical préalable. Merci de vous présenter à l'accueil de l'unité muni d'une pièce d'identité.",
    access_info: "Accès PMR par l'entrée principale. Ascenseur disponible. Interphone à l'entrée de l'unité."
  )
end

[persee, rigel, altair, alcyone].each do |unit|
  UnitRegulation.create!(
    unit: unit,
    max_visitors: 2,
    forbidden_items: forbidden,
    allowed_items: allowed,
    visiting_notes: "Les visites sont soumises à validation préalable par l'équipe soignante. Les horaires et modalités sont communiqués lors de l'admission. Fouille des effets personnels à l'entrée.",
    access_info: "Accès PMR disponible. Interphone sécurisé. Sas d'entrée obligatoire."
  )
end

puts "🎓 Creating ETP programs..."

# Conditions d'accès communes à tous les programmes : EtpProgram::ACCESS_CONDITIONS.
# prerequisites ne contient que les précisions propres à un programme.

prog_bipolaire = EtpProgram.create!(
  unit: utep,
  name: "Vivre avec un trouble bipolaire",
  description: "Mieux comprendre le trouble bipolaire et son traitement, apprendre à repérer les signes qui annoncent une rechute et construire, avec ses proches, sa propre façon de prévenir les crises.",
  target_audience: "Adultes vivant avec un trouble bipolaire, et leurs proches",
  pathology: "bipolar",
  objectives: [
    "Comprendre le trouble bipolaire et le rôle des traitements",
    "Repérer ses signes précoces de rechute, maniaque ou dépressive",
    "Préserver un rythme de vie régulier : sommeil, activités, repères",
    "Construire son plan de prévention des rechutes, avec ses proches"
  ],
  workshops: [
    "Le trouble bipolaire, c'est quoi ?",
    "Mon traitement au quotidien",
    "Mes signaux d'alerte",
    "Sommeil et rythme de vie",
    "Mon plan de prévention des rechutes",
    "En parler avec mes proches"
  ],
  open_to_relatives: true,
  duration: "6 séances de 2h",
  modality: "group",
  recruitment_months: [2, 10]
)

prog_depression = EtpProgram.create!(
  unit: utep,
  name: "Comprendre et agir sur ma dépression",
  description: "Comprendre ce qu'est la dépression et ce qui l'entretient, connaître ses traitements et retrouver, pas à pas, des activités qui font du bien.",
  target_audience: "Adultes vivant avec une dépression, en particulier lorsqu'elle revient",
  pathology: "depression",
  objectives: [
    "Comprendre la dépression et ce qui peut l'entretenir",
    "Connaître les traitements et leur rôle",
    "Repérer les signes d'une rechute",
    "Retrouver des activités et des liens qui font du bien"
  ],
  workshops: [
    "Comprendre la dépression",
    "Les traitements et moi",
    "Mes pensées, mes émotions",
    "Retrouver de l'élan au quotidien",
    "Prévenir la rechute"
  ],
  duration: "5 séances de 2h",
  modality: "group",
  recruitment_months: [3, 11]
)

prog_addiction = EtpProgram.create!(
  unit: utep,
  name: "Mon parcours de soins en addictologie",
  description: "Comprendre les mécanismes de la dépendance, repérer ses situations à risque et trouver ses propres ressources pour avancer dans son projet de soins.",
  target_audience: "Adultes accompagnés pour une addiction (alcool, cannabis, autres produits ou comportements)",
  pathology: "addiction",
  prerequisites: "Suivi en addictologie en cours.",
  objectives: [
    "Comprendre les mécanismes de la dépendance",
    "Repérer ses situations à risque",
    "Développer des stratégies face à l'envie de consommer",
    "Construire son projet et s'appuyer sur ses ressources"
  ],
  workshops: [
    "Comprendre la dépendance",
    "Mes situations à risque",
    "Faire face à l'envie de consommer",
    "Les traitements et les aides possibles",
    "Mon projet, mes ressources"
  ],
  duration: "5 séances de 2h30",
  modality: "mixed",
  recruitment_months: [1, 3, 5, 7, 9, 11]
)

prog_anxiete = EtpProgram.create!(
  unit: utep,
  name: "Apprivoiser mon anxiété",
  description: "Comprendre comment fonctionne l'anxiété, apprendre des techniques pour l'apaiser et faire face, progressivement, aux situations que l'on évite.",
  target_audience: "Adultes vivant avec un trouble anxieux : anxiété généralisée, trouble panique, phobie sociale, TOC…",
  pathology: "anxiety",
  objectives: [
    "Comprendre l'anxiété et ses manifestations",
    "Connaître les traitements possibles",
    "Apprendre des techniques pour l'apaiser : respiration, relaxation",
    "Faire face progressivement aux situations évitées"
  ],
  workshops: [
    "L'anxiété, à quoi ça sert ?",
    "Corps, pensées, comportements",
    "Respirer et se détendre",
    "Affronter pas à pas",
    "Ma boîte à outils"
  ],
  duration: "5 séances de 1h30",
  modality: "group",
  recruitment_months: [1, 5, 9]
)

prog_schizo = EtpProgram.create!(
  unit: utep,
  name: "Vivre avec la schizophrénie",
  description: "Mieux connaître la maladie et ses traitements, repérer les signes qui annoncent une rechute et développer ses propres stratégies pour mieux vivre au quotidien.",
  target_audience: "Adultes vivant avec une schizophrénie ou un trouble apparenté",
  pathology: "schizophrenia",
  objectives: [
    "Mieux connaître la maladie et ses traitements",
    "Repérer les signes qui annoncent une rechute",
    "Trouver ses stratégies face aux symptômes et au stress",
    "Prendre soin de sa santé et de ses liens"
  ],
  workshops: [
    "Comprendre ce qui m'arrive",
    "Mon traitement et moi",
    "Repérer mes signaux d'alerte",
    "Faire face au stress et aux symptômes",
    "Prendre soin de ma santé",
    "Mes ressources et mon entourage"
  ],
  duration: "6 séances de 2h",
  modality: "group",
  recruitment_months: [1, 4, 9]
)

puts "📅 Creating ETP sessions..."

EtpSession.create!(
  etp_program: prog_bipolaire,
  session_type: "recurring",
  recurrence: "Tous les mardis de 14h à 16h",
  max_participants: 8,
  current_participants: 6,
  location: "Salle Étoile — UTEP, Bâtiment principal",
  status: "open",
  registration_info: "Inscription sur entretien infirmier. Contacter l'UTEP au 05 36 49 05 05."
)

EtpSession.create!(
  etp_program: prog_bipolaire,
  session_type: "punctual",
  starts_on: Date.today + 45,
  ends_on: Date.today + 45 + 56,
  max_participants: 8,
  current_participants: 2,
  location: "Salle Étoile — UTEP, Bâtiment principal",
  status: "open",
  registration_info: "Nouvelle session. Inscriptions ouvertes jusqu'au #{(Date.today + 30).strftime('%d/%m/%Y')}. Contacter l'UTEP au 05 36 49 05 05."
)

EtpSession.create!(
  etp_program: prog_depression,
  session_type: "recurring",
  recurrence: "Tous les jeudis de 10h à 12h",
  max_participants: 8,
  current_participants: 8,
  location: "Salle Nébuleuse — UTEP, Bâtiment principal",
  status: "full",
  registration_info: "Groupe complet. Inscription sur liste d'attente au 05 36 49 05 05."
)

EtpSession.create!(
  etp_program: prog_depression,
  session_type: "punctual",
  starts_on: Date.today + 30,
  ends_on: Date.today + 30 + 42,
  max_participants: 8,
  current_participants: 3,
  location: "Salle Nébuleuse — UTEP, Bâtiment principal",
  status: "open",
  registration_info: "Inscriptions ouvertes jusqu'au #{(Date.today + 15).strftime('%d/%m/%Y')}. Contacter l'UTEP."
)

EtpSession.create!(
  etp_program: prog_addiction,
  session_type: "recurring",
  recurrence: "Tous les mercredis de 9h à 11h30",
  max_participants: 6,
  current_participants: 4,
  location: "Salle Lyra — CSAPA Lyra",
  status: "open",
  registration_info: "Sur orientation du CSAPA Lyra ou HDJ Deneb uniquement."
)

EtpSession.create!(
  etp_program: prog_anxiete,
  session_type: "punctual",
  starts_on: Date.today + 60,
  ends_on: Date.today + 60 + 35,
  max_participants: 10,
  current_participants: 1,
  location: "Salle Étoile — UTEP, Bâtiment principal",
  status: "open",
  registration_info: "Nouvelle session. Inscriptions ouvertes. Contacter l'UTEP au 05 36 49 05 05."
)

EtpSession.create!(
  etp_program: prog_schizo,
  session_type: "recurring",
  recurrence: "Tous les lundis de 14h à 16h",
  max_participants: 8,
  current_participants: 5,
  location: "Salle Étoile — UTEP, Bâtiment principal",
  status: "open",
  registration_info: "Sur orientation du psychiatre référent. Entretien préalable obligatoire avec l'UTEP."
)

puts "📰 Creating news..."

News.create!(
  pole: nil,
  title: "Journée Mondiale de la Santé Mentale — Le CH Polaris mobilisé",
  slug: "journee-mondiale-sante-mentale-2025",
  summary: "À l'occasion de la Journée Mondiale de la Santé Mentale du 10 octobre, le CH Polaris organise une journée portes ouvertes et des ateliers de sensibilisation ouverts au grand public.",
  content: "<p>De 10h à 17h, le hall principal accueille les visiteurs : présentation des unités, rencontres avec les équipes soignantes et stands des associations d'usagers partenaires.</p><p>Trois ateliers sont proposés au grand public : « Parler de santé mentale sans tabou », « Repérer les signes d'une souffrance psychique chez un proche » et une initiation à la cohérence cardiaque.</p><p>L'entrée est libre et gratuite. La Maison des Usagers tiendra un point d'information toute la journée.</p>",
  category: "health_day",
  published_at: Date.today - 10,
  published: true
)

News.create!(
  pole: polaris_pole,
  title: "Ouverture d'un nouveau groupe ETP dédié aux troubles bipolaires",
  slug: "nouveau-groupe-etp-bipolaire-2025",
  summary: "L'UTEP Étoile Polaire ouvre une nouvelle session du programme « Vivre avec un trouble bipolaire » à partir du mois prochain. Les inscriptions sont ouvertes sur entretien infirmier.",
  content: "<p>Le programme « Vivre avec un trouble bipolaire » se déroule en 8 séances de 2 heures, en petit groupe. Il aide à mieux connaître la maladie, à repérer les signes annonciateurs d'une rechute et à mieux vivre avec son traitement.</p><p>Avant d'intégrer le groupe, chaque participant rencontre une infirmière coordinatrice de l'UTEP lors d'un entretien individuel.</p><p>Patients, proches ou professionnels : pour toute question, contactez l'UTEP Étoile Polaire.</p>",
  category: "announcement",
  published_at: Date.today - 5,
  published: true
)

News.create!(
  pole: cassiopee,
  title: "Le Pôle Cassiopée obtient la certification HAS avec mention",
  slug: "pole-cassiopee-certification-has-2025",
  summary: "La Haute Autorité de Santé a certifié le Pôle Cassiopée avec mention, saluant la qualité de la prise en charge, la démarche qualité et l'implication des équipes soignantes.",
  content: "<p>La visite des experts-visiteurs s'est déroulée sur quatre jours. Ils ont rencontré les équipes, des patients et des représentants des usagers, et suivi plusieurs parcours de soins de bout en bout.</p><p>Le rapport souligne en particulier la qualité de l'accueil des familles, la traçabilité des décisions de soins et la dynamique des équipes autour de la démarche qualité.</p><p>La direction remercie l'ensemble des professionnels du pôle pour leur engagement tout au long de la préparation.</p>",
  category: "institutional",
  published_at: Date.today - 2,
  published: true
)

News.create!(
  pole: cassiopee,
  title: "Bienvenue au Dr Iris Solvanelle, nouvelle psychiatre à l'Unité Andromède",
  slug: "bienvenue-dr-solvanelle-andromede",
  summary: "Le CH Polaris accueille le Dr Iris Solvanelle, psychiatre spécialisée dans les troubles de l'humeur, qui rejoint l'équipe de l'Unité Andromède à compter du 1er novembre.",
  content: "<p>Formée au CHU de Novapolis, le Dr Solvanelle a exercé pendant six ans dans un centre expert des troubles bipolaires avant de rejoindre le CH Polaris.</p><p>Au sein de l'Unité Andromède, elle participera à la prise en charge des patients hospitalisés et développera des consultations de suivi en lien avec l'UTEP.</p><p>Toute l'équipe lui souhaite la bienvenue.</p>",
  category: "announcement",
  published_at: Date.today - 30,
  published: true
)

News.create!(
  pole: nil,
  title: "Le groupe de travail éthique remet son rapport à la direction",
  slug: "rapport-groupe-travail-ethique-2025",
  summary: "Le groupe de travail pluridisciplinaire sur l'éthique clinique a remis son rapport annuel à la direction du CH Polaris. Ce document aborde les enjeux de l'isolement thérapeutique et du consentement aux soins.",
  content: "<p>Composé de psychiatres, d'infirmiers, de psychologues, d'un juriste et de représentants des usagers, le groupe s'est réuni à huit reprises au cours de l'année.</p><p>Le rapport formule des recommandations concrètes : mieux informer le patient sur ses droits dès l'admission, associer davantage la personne de confiance et renforcer la traçabilité des mesures d'isolement.</p><p>Ces recommandations seront présentées en commission médicale d'établissement avant leur mise en œuvre.</p>",
  category: "institutional",
  published_at: Date.today - 45,
  published: true
)

News.create!(
  pole: nil,
  title: "La Semaine Culturelle du CH Polaris arrive — inscrivez-vous !",
  slug: "semaine-culturelle-ch-polaris-2025",
  summary: "Du 18 au 22 novembre, le CH Polaris organise sa Semaine Culturelle annuelle : expositions, concerts, ateliers créatifs ouverts aux patients, familles et professionnels. Programme complet disponible à l'accueil.",
  content: "<p>Au programme : une exposition des œuvres réalisées en atelier d'art-thérapie, deux concerts dans le parc, des ateliers d'écriture et une projection-débat.</p><p>Les activités sont ouvertes aux patients, à leurs proches et aux professionnels. Certaines nécessitent une inscription préalable auprès de l'accueil ou de la Maison des Usagers.</p><p>Cette semaine est l'occasion de faire de l'hôpital un lieu de rencontre et de création, ouvert sur la ville.</p>",
  category: "event",
  published_at: Date.today - 60,
  published: true
)

News.create!(
  pole: nil,
  title: "Le CH Polaris rejoint le GHT Côte des Astres",
  slug: "ch-polaris-ght-cote-des-astres",
  summary: "Le Centre Hospitalier Polaris intègre le Groupement Hospitalier de Territoire Côte des Astres, renforçant ainsi les coopérations territoriales et la continuité des parcours de soins.",
  content: "<p>Un groupement hospitalier de territoire réunit plusieurs établissements publics autour d'un projet médical partagé. Le CH Polaris y apporte son expertise en santé mentale.</p><p>Concrètement, cette adhésion facilite l'orientation des patients entre établissements, le partage de compétences et l'organisation de la psychiatrie de liaison dans les hôpitaux généraux du territoire.</p><p>Pour les patients, rien ne change dans leur suivi habituel : leur CMP et leurs équipes de soins restent les mêmes.</p>",
  category: "institutional",
  published_at: Date.today - 75,
  published: true
)

News.create!(
  pole: polaris_pole,
  title: "L'EMPP Lumière étend ses interventions au territoire de Val-Serein",
  slug: "empp-lumiere-extension-val-serein",
  summary: "Suite à un partenariat avec le CCAS de Val-Serein, l'Équipe Mobile Psychiatrie Précarité étend désormais ses maraudes et interventions au territoire de Val-Serein, en lien avec les équipes sociales locales.",
  content: "<p>L'Équipe Mobile Psychiatrie Précarité va à la rencontre des personnes en situation de précarité qui n'accèdent pas aux soins : dans la rue, en centre d'hébergement ou en accueil de jour.</p><p>Avec cette extension, l'équipe assure une permanence hebdomadaire au CCAS de Val-Serein et intervient à la demande des travailleurs sociaux du territoire.</p><p>Les professionnels qui souhaitent solliciter l'EMPP peuvent la joindre via l'annuaire des unités.</p>",
  category: "announcement",
  published_at: Date.today - 90,
  published: true
)

puts "✅ Seed completed!"
puts "   #{Pole.count} pôles"
puts "   #{Unit.count} unités"
puts "   #{Schedule.count} horaires"
puts "   #{Sector.count} secteurs"
puts "   #{UnitRegulation.count} règlements"
puts "   #{EtpProgram.count} programmes ETP"
puts "   #{EtpSession.count} sessions ETP"
puts "   #{News.count} actualités"
puts ""
puts "📊 Capacités :"
puts "   Lits hospitalisation : #{Unit.where(unit_type: %w[ward_open ward_closed long_stay]).sum(:capacity)}"
puts "   Places ambulatoires : #{Unit.where(unit_type: %w[hdj cattp sessad]).sum(:capacity)}"
