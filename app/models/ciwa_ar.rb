# CIWA-Ar : évaluation du syndrome de sevrage alcoolique (10 items, score sur 67)
# Traduit de la version anglaise d'origine : Sullivan JT et al., Br J Addict 1989;84(11):1353-1357.
# L'échelle n'est pas protégée par le droit d'auteur (« not copyrighted and may be used freely »).
# Pas de table : le contenu est fixe, il vit ici et la page le lit.
module CiwaAr # rubocop:disable Metrics/ModuleLength -- contenu de l'échelle, pas de logique
  # Hallucinations : mêmes niveaux 4 à 7 pour les items tactiles, auditifs et visuels
  HALLUCINATIONS = {
    4 => "Hallucinations modérément sévères",
    5 => "Hallucinations sévères",
    6 => "Hallucinations très sévères",
    7 => "Hallucinations continues"
  }.freeze

  # levels : score => libellé (nil = niveau intermédiaire, sans libellé dans l'original)
  ITEMS = [
    {
      title: "Nausées et vomissements",
      ask: "« Avez-vous mal au cœur ? Avez-vous vomi ? »",
      note: "Et observer.",
      max: 7,
      levels: {
        0 => "Ni nausées ni vomissements",
        1 => "Nausées légères, sans vomissements",
        4 => "Nausées intermittentes avec haut-le-cœur",
        7 => "Nausées constantes, haut-le-cœur fréquents et vomissements"
      }
    },
    {
      title: "Tremblements",
      note: "Bras tendus et doigts écartés. Observer.",
      max: 7,
      levels: {
        0 => "Pas de tremblement",
        1 => "Invisible, mais perceptible au toucher, du bout des doigts",
        4 => "Modéré, bras du patient tendus",
        7 => "Sévère, même bras non tendus"
      }
    },
    {
      title: "Sueurs paroxystiques",
      note: "Observer.",
      max: 7,
      levels: {
        0 => "Pas de sueurs visibles",
        1 => "Sueurs à peine perceptibles, paumes moites",
        4 => "Gouttes de sueur nettes sur le front",
        7 => "Sueurs profuses, trempé"
      }
    },
    {
      title: "Anxiété",
      ask: "« Vous sentez-vous nerveux ? »",
      note: "Et observer.",
      max: 7,
      levels: {
        0 => "Pas d'anxiété, détendu",
        1 => "Légèrement anxieux",
        4 => "Modérément anxieux, ou sur la réserve, l'anxiété est alors déduite",
        7 => "Équivalent d'un état de panique aiguë, comme dans un délire sévère ou une réaction psychotique aiguë"
      }
    },
    {
      title: "Agitation",
      note: "Observer.",
      max: 7,
      levels: {
        0 => "Activité normale",
        1 => "Activité un peu supérieure à la normale",
        4 => "Modérément agité, ne tient pas en place",
        7 => "Fait les cent pas pendant la plus grande partie de l'entretien, ou se débat sans arrêt"
      }
    },
    {
      title: "Troubles tactiles",
      ask: "« Avez-vous des démangeaisons, des fourmillements, des brûlures, des engourdissements, " \
           "ou la sensation que des insectes vous courent sur ou sous la peau ? »",
      note: "Et observer.",
      max: 7,
      levels: {
        0 => "Aucun",
        1 => "Démangeaisons, fourmillements, brûlures ou engourdissements très légers",
        2 => "Démangeaisons, fourmillements, brûlures ou engourdissements légers",
        3 => "Démangeaisons, fourmillements, brûlures ou engourdissements modérés"
      }.merge(HALLUCINATIONS)
    },
    {
      title: "Troubles auditifs",
      ask: "« Êtes-vous plus sensible aux bruits autour de vous ? Vous paraissent-ils durs ? Vous font-ils peur ? " \
           "Entendez-vous quelque chose qui vous dérange ? " \
           "Entendez-vous des choses dont vous savez qu'elles ne sont pas là ? »",
      note: "Et observer.",
      max: 7,
      levels: {
        0 => "Absents",
        1 => "Bruits très légèrement durs ou effrayants",
        2 => "Bruits légèrement durs ou effrayants",
        3 => "Bruits modérément durs ou effrayants"
      }.merge(HALLUCINATIONS)
    },
    {
      title: "Troubles visuels",
      ask: "« La lumière vous paraît-elle trop vive ? Sa couleur est-elle différente ? Vous fait-elle mal aux yeux ? " \
           "Voyez-vous quelque chose qui vous dérange ? " \
           "Voyez-vous des choses dont vous savez qu'elles ne sont pas là ? »",
      note: "Et observer.",
      max: 7,
      levels: {
        0 => "Absents",
        1 => "Sensibilité très légère",
        2 => "Sensibilité légère",
        3 => "Sensibilité modérée"
      }.merge(HALLUCINATIONS)
    },
    {
      title: "Céphalées, tête lourde",
      ask: "« Sentez-vous votre tête différente ? Avez-vous l'impression d'avoir la tête serrée dans un étau ? »",
      note: "Ne pas coter les vertiges ni les sensations de tête vide. Sinon, coter l'intensité.",
      max: 7,
      levels: {
        0 => "Absentes",
        1 => "Très légères",
        2 => "Légères",
        3 => "Modérées",
        4 => "Modérément sévères",
        5 => "Sévères",
        6 => "Très sévères",
        7 => "Extrêmement sévères"
      }
    },
    {
      title: "Orientation et obnubilation",
      ask: "« Quel jour sommes-nous ? Où êtes-vous ? Qui suis-je ? »",
      max: 4,
      levels: {
        0 => "Orienté, et peut faire des additions en série",
        1 => "Ne peut pas faire d'additions en série, ou hésite sur la date",
        2 => "Désorienté dans le temps, de 2 jours au plus",
        3 => "Désorienté dans le temps, de plus de 2 jours",
        4 => "Désorienté dans l'espace et/ou quant aux personnes"
      }
    }
  ].freeze

  MAX_SCORE = ITEMS.sum { |item| item[:max] }

  # Seuils usuels ; la conduite à tenir dépend du protocole de chaque service
  BANDS = [
    { min: 0,  max: 9,         level: "low",      label: "Sevrage absent ou léger" },
    { min: 10, max: 15,        level: "moderate", label: "Sevrage modéré" },
    { min: 16, max: MAX_SCORE, level: "severe",   label: "Sevrage sévère" }
  ].freeze
end
