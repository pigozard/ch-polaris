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

  test "le script reçoit la couleur des services généraux depuis le serveur" do
    get carte_path
    assert_select ".carte-main-wrap[data-services-color=?]", PagesController::CARTE_SERVICES_COLOR
  end

  # Sur téléphone, le plan défile dans son cadre : une liste des bâtiments, en dessous,
  # permet de choisir sans chercher sur le plan (remplie par le script, groupée par pôle).
  test "le plan propose une liste des bâtiments et une consigne pour petit écran" do
    get carte_path
    assert_select "section.carte-list[aria-labelledby=carte-list-title]" do
      assert_select "h2#carte-list-title", "Liste des bâtiments"
      assert_select "#carte-list-body"
    end
    assert_select ".carte-mobile-hint", /faites glisser le plan/i
  end

  # C7 : depuis le panneau du plan, on rejoint la fiche de l'unité
  test "le plan transmet au script l'adresse de la fiche de chaque unité" do
    get carte_path
    assert_includes response.body, "&quot;url&quot;:&quot;/annuaire/"
  end
end
