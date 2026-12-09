require "application_system_test_case"

# Parcours réel dans Chrome : recherche, ouverture de la fiche dans le panneau, adresse, Précédent.
class AnnuaireTest < ApplicationSystemTestCase
  setup do
    pole = Pole.create!(name: "Pôle Lyra", slug: "lyra", color: "#F97316", position: 1)
    Unit.create!(pole: pole, name: "CSAPA Lyra", slug: "csapa-lyra", unit_type: "csapa",
                 description: "Consultations en addictologie.", phone: "05 36 49 30 30")
    Unit.create!(pole: pole, name: "CMP Électre", slug: "cmp-electre", unit_type: "cmp")
  end

  test "chercher, ouvrir une fiche dans le panneau, puis revenir à la liste" do
    visit annuaire_path
    assert_selector ".annuaire-card", count: 2

    fill_in "Rechercher une unité", with: "alcoolique"
    assert_selector ".annuaire-card", count: 1, text: "CSAPA Lyra"
    assert_text "Proposé pour : Addictions"

    click_on "CSAPA Lyra"
    within("[role=dialog]") { assert_text "Consultations en addictologie." }
    assert_current_path "/annuaire/csapa-lyra"

    go_back
    assert_current_path "/annuaire?q=alcoolique"   # R8 : la recherche est gardée
    assert_no_selector "[role=dialog]", visible: true
  end

  test "fermer le panneau rend l'adresse de la liste" do
    visit annuaire_path
    click_on "CMP Électre"
    assert_current_path "/annuaire/cmp-electre"
    find("button[aria-label='Fermer le panneau']").click
    assert_current_path "/annuaire"
    assert_no_selector "[role=dialog]", visible: true
  end

  test "sans le panneau, l'adresse d'une fiche ouvre la page de l'unité" do
    visit "/annuaire/csapa-lyra"
    assert_selector "h1", text: "CSAPA Lyra"
  end

  test "R8 : la recherche s'écrit dans l'adresse et survit à l'ouverture d'une fiche" do
    visit annuaire_path
    fill_in "Rechercher une unité", with: "alcoolique"
    assert_current_path "/annuaire?q=alcoolique"

    click_on "CSAPA Lyra"
    assert_current_path "/annuaire/csapa-lyra"
    go_back
    assert_current_path "/annuaire?q=alcoolique"
    assert_field "Rechercher une unité", with: "alcoolique"
    assert_selector ".annuaire-card", count: 1
  end

  test "R8 : une adresse de recherche partagée affiche la recherche" do
    visit "/annuaire?q=alcoolique"
    assert_selector ".annuaire-card", count: 1, text: "CSAPA Lyra"
  end
end
