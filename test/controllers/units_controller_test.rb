require "test_helper"

# C1 : chaque unité a sa propre adresse (/annuaire/:slug), partageable,
# lisible sans JavaScript, et vers laquelle les autres pages peuvent renvoyer.
class UnitsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @pole = Pole.create!(name: "Pôle Cassiopée", slug: "cassiopee", color: "#3B82F6", position: 1)
    @unit = Unit.create!(pole: @pole, name: "Unité Persée", slug: "persee", unit_type: "ward_closed",
                         description: "Unité fermée pour adultes.", phone: "05 36 49 10 10",
                         email: "persee@ch-polaris.fictif", address: "Bâtiment 6",
                         parking_info: "Parking P1 — accès par l'entrée principale", pmr_accessible: true)
    Schedule.create!(unit: @unit, schedule_type: "visiting",
                     opens_at: "14:00", closes_at: "19:00", note: "Sur rendez-vous")
    Sector.create!(unit: @unit, postal_code: "99991", city: "Novapolis-Nord")
    UnitRegulation.create!(unit: @unit, max_visitors: 2, allowed_items: ["Livres"],
                           forbidden_items: ["Briquet"], visiting_notes: "Pas de visite le matin.")
  end

  test "GET /annuaire/persee affiche la fiche complète de l'unité" do
    get unit_path(@unit)
    assert_response :success
    assert_equal "/annuaire/persee", unit_path(@unit)
    assert_select "h1", /Unité Persée/
    assert_select ".unit-pole-badge", "Pôle Cassiopée"
    assert_includes response.body, "Unité fermée pour adultes."
    assert_select "a[href=?]", "tel:0536491010", "05 36 49 10 10"
    assert_select "a[href=?]", "mailto:persee@ch-polaris.fictif"
    assert_includes response.body, "Bâtiment 6"
    assert_includes response.body, "Parking P1"
    assert_includes response.body, "14:00 – 19:00"
    assert_includes response.body, "Novapolis-Nord (99991)"
    assert_select "li", "Livres"
    assert_select "li", "Briquet"
  end

  test "la fiche a son titre d'onglet et ramène à l'annuaire" do
    get unit_path(@unit)
    assert_select "title", "Unité Persée — CH Polaris"
    assert_select "a.hub-switch-link[href=?]", annuaire_path
  end

  # Le panneau de l'annuaire charge cette même fiche (étape 2) : un seul gabarit
  test "la fiche est enveloppée dans le cadre Turbo du panneau" do
    get unit_path(@unit)
    assert_select "turbo-frame#unit-panel h2", /Unité Persée/
  end

  test "une unité inconnue renvoie une erreur 404" do
    get "/annuaire/inconnue"
    assert_response :not_found
  end

  # C2 et C7 : les autres pages renvoient vers la fiche
  test "le résultat de Trouver mon CMP renvoie vers la fiche du CMP" do
    cmp = Unit.create!(pole: @pole, name: "CMP Val-Nord", slug: "cmp-val-nord", unit_type: "cmp")
    Sector.create!(unit: cmp, postal_code: "99992", city: "Novapolis")
    get trouver_mon_cmp_path, params: { postal_code: "99992" }
    assert_select "a[href=?]", unit_path(cmp)
  end

  test "Préparer mon séjour relie chaque unité à sa fiche" do
    get preparer_mon_sejour_path
    assert_select ".sejour-parking-units a[href=?]", unit_path(@unit), "Unité Persée"
  end
end
