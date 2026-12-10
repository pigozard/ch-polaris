require "test_helper"

# Plan de l'établissement : la couleur d'un bâtiment est celle de son pôle en base,
# comme dans la légende et l'annuaire (une seule source de vérité).
class CarteTest < ActionDispatch::IntegrationTest
  setup do
    @orion = Pole.create!(name: "Pôle Orion", slug: "orion", color: "#8B5CF6", position: 2)
    Unit.create!(pole: @orion, name: "Bételgeuse", unit_type: "ward_open", svg_zone_id: "zone-betelgeuse")
  end

  test "un bâtiment prend la couleur de son pôle" do
    get carte_path
    assert_select "g.carte-bldg-grp[data-svg-id=zone-betelgeuse][style=?]", "--pole: #8B5CF6"
  end

  test "un bâtiment sans unité prend la couleur des services généraux" do
    get carte_path
    assert_select "g.carte-bldg-grp[data-svg-id=zone-administration][style=?]",
                  "--pole: #{PagesController::CARTE_SERVICES_COLOR}"
  end

  test "chaque bâtiment du plan a une couleur" do
    get carte_path
    assert_select "g.carte-bldg-grp:not([style])", 0
  end

  test "la légende dessinée sur le plan suit aussi la couleur des pôles" do
    get carte_path
    assert_select "rect.carte-legend-sq[style=?]", "--pole: #8B5CF6"
  end


  # Sur téléphone, le plan défile dans son cadre : une liste des bâtiments, en dessous,
  # permet de choisir sans chercher sur le plan. T6 : écrite par le serveur, groupée par pôle ;
  # chaque bâtiment est un lien vers la fiche (sans JavaScript), que le contrôleur montre sur le plan.
  test "le plan propose une liste des bâtiments dessinés, avec un lien vers chaque fiche" do
    Unit.create!(pole: @orion, name: "CMP en ville", unit_type: "cmp", svg_zone_id: "zone-cmp-electre")
    get carte_path
    assert_select "section.carte-list[aria-labelledby=carte-list-title]" do
      assert_select "h2#carte-list-title", "Liste des bâtiments"
      assert_select "h3.carte-list-pole-name", "Pôle Orion"
      assert_select "a.carte-list-btn[href=?][data-svg-id=zone-betelgeuse][data-action=?]",
                    "/annuaire/betelgeuse", "carte#showFromList", text: /Bételgeuse/
      assert_select "a.carte-list-btn", { text: /CMP en ville/, count: 0 }, "unité hors du site : pas de bâtiment sur le plan"
    end
    assert_select ".carte-mobile-hint", /faites glisser le plan/i
  end

  # ── T6 : le plan est un contrôleur Stimulus, comme le reste du site ──

  test "plus de script écrit dans la page du plan" do
    assert_no_match(/<script/, Rails.root.join("app/views/pages/carte.html.erb").read)
  end

  test "le contrôleur reçoit les unités dessinées, avec l'adresse de leur fiche (C7)" do
    get carte_path
    root = css_select("[data-controller=carte]").first
    assert root, "élément du contrôleur carte"
    units = JSON.parse(root["data-carte-units-value"])
    assert_equal "Bételgeuse", units.dig("zone-betelgeuse", "name")
    assert_equal "/annuaire/betelgeuse", units.dig("zone-betelgeuse", "url")
    assert_equal "orion", units.dig("zone-betelgeuse", "pole")
  end

  # A7 : la légende filtre par pôle ; c'était une rangée de div cliquables, inatteignables au clavier
  test "la légende est une rangée de boutons qui annoncent leur état" do
    get carte_path
    assert_select ".carte-legend-bar[role=group][aria-label=?]", "Filtrer le plan par pôle" do
      assert_select "button.carte-leg[type=button][aria-pressed=false][data-pole=orion][data-action=?]", "carte#filterPole", text: "Pôle Orion" do
        assert_select ".carte-leg-sq[style=?]", "--pole: #8B5CF6"
      end
      assert_select "button.carte-leg[data-pole=services]", text: "Services généraux"
    end
  end

  test "les bâtiments sont des boutons atteignables au clavier, nommés par leur unité" do
    get carte_path
    assert_select "g.carte-bldg-grp[data-svg-id=zone-betelgeuse][role=button][tabindex='0'][aria-label=?]", "Bételgeuse"
    assert_select "g.carte-bldg-grp[data-carte-target=building]", PagesController::CARTE_BUILDINGS.size
  end

  test "la fiche du panneau est un gabarit HTML, rempli sans assembler de HTML" do
    get carte_path
    assert_select "template[data-carte-target=panelTemplate]"
    assert_no_match(/innerHTML/, Rails.root.join("app/javascript/controllers/carte_controller.js").read)
  end

  test "la liste des bâtiments déclarée correspond au dessin du plan" do
    drawn = Rails.root.join("app/views/pages/carte.html.erb").read.scan(/data-svg-id="([^"]+)"/).flatten
    assert_equal drawn.sort, PagesController::CARTE_BUILDINGS.sort
  end

  # ── T6, étape 2 : un dessin sans couleurs écrites en dur, des styles dans la feuille du site ──

  def buildings_markup
    Rails.root.join("app/views/pages/carte.html.erb").read.scan(/<g class="carte-bldg-grp".*?<\/g>/m)
  end

  test "les bâtiments ne portent plus de couleur écrite en dur : tout vient de --pole" do
    assert_equal PagesController::CARTE_BUILDINGS.size, buildings_markup.size
    buildings_markup.each do |building|
      id = building[/data-svg-id="([^"]+)"/, 1]
      assert_no_match(/(fill|stroke)="#/, building, "couleur en dur dans #{id}")
      assert_equal 1, building.scan('class="carte-bldg-rect"').size, "#{id} : contour"
      assert_operator building.scan('class="carte-bldg-inner"').size, :>=, 1, "#{id} : cadre intérieur"
      assert_equal 1, building.scan('class="carte-bldg-tag"').size, "#{id} : étiquette du numéro"
    end
  end

  test "les teintes du plan sont choisies par classe, plus par la taille d'un rectangle" do
    svg_style = Rails.root.join("app/views/pages/carte.html.erb").read[%r{<svg.*?<style>(.*?)</style>}m, 1]
    assert_no_match(/width="22"|:not\(\.carte-bldg-rect\)/, svg_style)
    assert_match(/\.carte-bldg-inner/, svg_style)
    assert_match(/\.carte-bldg-tag/, svg_style)
  end

  test "les styles de la page du plan sont dans la feuille du site" do
    view = Rails.root.join("app/views/pages/carte.html.erb").read
    assert_equal 1, view.scan("<style>").size, "seul le dessin SVG garde ses styles (texte mis à l'échelle avec lui)"
    css = Rails.root.join("app/assets/stylesheets/polaris.css").read
    %w[.carte-main-wrap .carte-leg .cp-name .carte-list-btn].each { |rule| assert_includes css, rule }
  end

  test "les états éclairé et estompé ne sont définis qu'une fois, dans la feuille du site" do
    svg_style = Rails.root.join("app/views/pages/carte.html.erb").read[%r{<svg.*?<style>(.*?)</style>}m, 1]
    assert_no_match(/is-dimmed|is-lit/, svg_style, "un doublon dans le SVG gagnerait sur la feuille du site")
    assert_includes Rails.root.join("app/assets/stylesheets/polaris.css").read, ".carte-bldg-grp.is-dimmed { opacity: .18"
  end
end
