class PagesController < ApplicationController
  def home
    @poles = Pole.ordered
    @news = News.recent
    @beds_count = Unit.hospitalization.sum(:capacity)
    @ambulatory_places_count = Unit.ambulatory.sum(:capacity)
    @units_count = Unit.count
  end

  def patients
    # C2 : la plage de codes postaux desservis, pour qu'un testeur voie la sectorisation
    @postal_range = Sector.pick(Arel.sql("MIN(postal_code)"), Arel.sql("MAX(postal_code)"))&.compact.presence
  end

  def professionnels
  end

  def hopital
    @poles = Pole.ordered.includes(:units)
    @news  = News.recent.includes(:pole)
    @units_count = Unit.count
    @etp_programs_count = EtpProgram.count
    @cmp_count   = Unit.by_type("cmp").count
    @needs_count = Orientation.needs.size
  end

  # Bâtiments sans unité (restauration, pharmacie, administration)
  CARTE_SERVICES_COLOR = "#c8c3b8".freeze

  # Les 32 bâtiments dessinés sur le plan (data-svg-id du SVG de carte.html.erb ; un test vérifie qu'ils
  # correspondent). Les unités dont la zone n'y figure pas sont en ville (CMP, CATTP…) : pas de bâtiment.
  CARTE_BUILDINGS = %w[
    zone-longue-duree zone-empp-lumiere zone-empp-aurore zone-utep zone-andromede zone-persee zone-shedar
    zone-hdj-cephee zone-betelgeuse zone-rigel zone-saiph zone-hdj-bellatrix zone-restauration zone-pharmacie
    zone-vega zone-altair zone-hdj-deneb zone-maia zone-alcyone zone-hdj-merope zone-hdj-taygete zone-sirius
    zone-arcturus zone-capella zone-cra zone-urgences-psy zone-epic zone-cump zone-eclipse zone-ulpsy
    zone-aube zone-administration
  ].freeze

  def carte
    @poles = Pole.includes(:units).order(:position)
    # Couleur de chaque bâtiment = couleur de son pôle en base (comme la légende et l'annuaire)
    @zone_colors = @poles.flat_map { |pole| pole.units.map { |u| [u.svg_zone_id, pole.color] } }.to_h
    @pole_colors = @poles.to_h { |pole| [pole.slug, pole.color] }
    # T6 : unités dessinées sur le plan, par pôle (légende, liste des bâtiments, données du contrôleur)
    @carte_units = @poles.to_h { |pole| [pole, pole.units.select { |u| CARTE_BUILDINGS.include?(u.svg_zone_id) }.sort_by(&:name)] }
                         .reject { |_, units| units.empty? }
    @carte_unit_names = @carte_units.values.flatten.to_h { |u| [u.svg_zone_id, u.name] }
    @carte_units_json = @carte_units.flat_map { |pole, units|
      units.map { |u|
        [u.svg_zone_id, { name: u.name, url: unit_path(u), type_label: Unit.type_label(u.unit_type), cap: u.capacity,
                          phone: u.phone, email: u.email, pmr: u.pmr_accessible, desc: u.description,
                          pole: pole.slug, pole_name: pole.name, pole_color: pole.color }]
      }
    }.to_h.to_json
  end

  def annuaire
    @poles = Pole.ordered.includes(:units)
    # [[unité, pôle], …] dans l'ordre d'affichage : cartes rendues par le serveur
    @units = @poles.flat_map { |pole| pole.units.sort_by { |u| u.position.to_i }.map { |u| [u, pole] } }
    @units_json = @units.map { |unit, pole| unit.to_annuaire_json(pole) }.to_json
    @emergency_unit = Unit.find_by(slug: "urgences-psy-polaris")
    @needs = Orientation.needs
    # R8 : recherche et filtres lus dans l'adresse (/annuaire?q=ado&pole=pleiades&type=cmp)
    @query = params[:q].to_s.strip
    @active_pole = params[:pole].presence_in(@poles.map(&:slug)).to_s
    @active_type = params[:type].presence_in(Unit::UNIT_TYPE_LABELS.keys).to_s
  end

  def mentions_legales
  end

  def projet
  end

  def mes_droits
    @users_house = Unit.find_by(unit_type: "users_house")
  end

  def preparer_mon_sejour
    units = Unit.hospitalization.order(:name)
    # { "Parking P1 — accès par l'entrée principale" => [unités…], … }, unités sans parking en dernier
    @parkings = units.group_by(&:parking_info).sort_by { |info, _| info.presence || "~" }
    @all_pmr_accessible = units.all?(&:pmr_accessible?)
    @emergency_unit = Unit.find_by(slug: "urgences-psy-polaris")
  end

  def trouver_mon_cmp
    @postal_code = params[:postal_code].to_s.strip
    audience = params[:audience].presence_in(Unit::AUDIENCE_LABELS.keys)

    if @postal_code.match?(/\A\d{5}\z/)
      @cmps = find_cmps(@postal_code, audience)
      @not_found = @cmps.empty?
    else
      @invalid_format = true
      @cmps = []
    end

    render partial: "pages/cmp_result", layout: false
  end

  private

  def find_cmps(postal_code, audience)
    unit_ids = Sector.where(postal_code: postal_code).pluck(:unit_id)
    cmps = Unit.where(id: unit_ids, unit_type: "cmp").includes(:schedules, :pole)
    audience ? cmps.where(audience: audience) : cmps
  end
end
