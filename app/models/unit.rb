class Unit < ApplicationRecord
  belongs_to :pole
  has_many :schedules, dependent: :destroy
  has_many :sectors, dependent: :destroy
  has_one :unit_regulation, dependent: :destroy
  has_many :etp_programs, dependent: :destroy

  UNIT_TYPES = %w[
    ward_open
    ward_closed
    cmp
    hdj
    cattp
    sessad
    empp
    mobile_team
    ulpsy
    cump
    expert_center
    utep
    users_house
    long_stay
    csapa
    mas
    camsp
    crisis_unit
    perinatal
  ].freeze

  UNIT_TYPE_LABELS = {
    "ward_open"     => "Hospitalisation ouverte",
    "ward_closed"   => "Hospitalisation fermée",
    "cmp"           => "Centre Médico-Psychologique",
    "hdj"           => "Hôpital de jour",
    "cattp"         => "CATTP",
    "sessad"        => "SESSAD",
    "empp"          => "Équipe mobile précarité",
    "mobile_team"   => "Équipe mobile",
    "ulpsy"         => "Unité de liaison psychiatrique",
    "cump"          => "Cellule d'urgence médico-psychologique",
    "expert_center" => "Centre expert",
    "utep"          => "Unité transversale ETP",
    "users_house"   => "Maison des usagers",
    "long_stay"     => "Séjour longue durée",
    "csapa"         => "CSAPA",
    "mas"           => "Maison d'accueil spécialisée",
    "camsp"         => "CAMSP",
    "crisis_unit"   => "Unité de crise",
    "perinatal"     => "Unité périnatale"
  }.freeze

  AUDIENCE_LABELS = {
    "adult" => "Adultes",
    "child" => "Enfants (0–11 ans)",
    "teen"  => "Adolescents (12–17 ans)"
  }.freeze

  # Unités où le patient séjourne (hors urgences, consultations et équipes mobiles)
  HOSPITALIZATION_TYPES = %w[ward_open ward_closed long_stay perinatal].freeze
  # Unités de soins à temps partiel, avec des places (les CMP sont des consultations, sans places)
  AMBULATORY_TYPES = %w[hdj cattp sessad camsp csapa].freeze

  # « Parking P1 — accès par l'entrée principale » → ["Parking P1", "Accès par l'entrée principale"]
  def self.split_parking_info(info)
    name, access = info.to_s.split(" — ", 2)
    [name, access&.upcase_first]
  end

  def self.type_label(type)
    UNIT_TYPE_LABELS.fetch(type, type)
  end

  # unit_path(unit) → /annuaire/persee
  def to_param
    slug
  end

  def audience_label
    AUDIENCE_LABELS[audience]
  end

  # Données de recherche envoyées à l'annuaire (le reste est rendu par le serveur, voir units/_details)
  def to_annuaire_json(pole)
    {
      id:         id,
      name:       name,
      type:       unit_type,
      type_label: Unit.type_label(unit_type),
      pole_slug:  pole.slug,
      needs:      Orientation.needs_for(self)
    }
  end

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true
  validates :unit_type, presence: true, inclusion: { in: UNIT_TYPES }
  validates :audience, inclusion: { in: AUDIENCE_LABELS.keys }, allow_nil: true

  before_validation :generate_slug

  scope :ordered, -> { order(:position) }
  scope :by_type, ->(type) { where(unit_type: type) }
  scope :hospitalization, -> { where(unit_type: HOSPITALIZATION_TYPES) }
  scope :ambulatory, -> { where(unit_type: AMBULATORY_TYPES) }

  private

  def generate_slug
    self.slug ||= name&.parameterize
  end
end
