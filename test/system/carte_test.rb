require "application_system_test_case"

# T6 : le plan de l'établissement, piloté par le contrôleur Stimulus carte, dans un vrai navigateur.
class CarteSystemTest < ApplicationSystemTestCase
  TEAL_DARK = "rgba(31, 94, 92, 1)"   # --teal-dark (#1f5e5c)

  setup do
    @orion = Pole.create!(name: "Pôle Orion", slug: "orion", color: "#8B5CF6", position: 1)
    @lyra  = Pole.create!(name: "Pôle Lyra", slug: "lyra", color: "#F97316", position: 2)
    Unit.create!(pole: @orion, name: "Bételgeuse", unit_type: "ward_open", svg_zone_id: "zone-betelgeuse",
                 description: "Hospitalisation <b>adulte</b>.", phone: "05 36 49 20 20",
                 email: "betelgeuse@ch-polaris.fictif", pmr_accessible: true)
    Unit.create!(pole: @orion, name: "Rigel", unit_type: "ward_closed", svg_zone_id: "zone-rigel")
    Unit.create!(pole: @lyra, name: "Unité Véga", unit_type: "hdj", svg_zone_id: "zone-vega")
  end

  def lit = all(".carte-bldg-grp.is-lit", visible: :all).map { |g| g["data-svg-id"] }
  def visible_buildings = all(".carte-bldg-grp:not(.is-dimmed)", visible: :all).map { |g| g["data-svg-id"] }
  def building(id) = find(".carte-bldg-grp[data-svg-id='#{id}']", visible: :all)

  test "cliquer un bâtiment l'éclaire et affiche sa fiche dans le panneau" do
    visit carte_path
    building("zone-betelgeuse").click

    assert_equal ["zone-betelgeuse"], lit
    within("#carte-panel") do
      assert_link "Bételgeuse", href: "/annuaire/betelgeuse"
      assert_selector ".cp-badge", text: "Pôle Orion"
      assert_link "05 36 49 20 20", href: "tel:0536492020"
      assert_link "betelgeuse@ch-polaris.fictif", href: "mailto:betelgeuse@ch-polaris.fictif"
      assert_text "Accès PMR disponible"
      # Liens aux couleurs du site (plus le bleu par défaut) ; fauteuil pour l'accès PMR (plus une horloge)
      assert_equal TEAL_DARK, find_link("05 36 49 20 20").style("color")["color"]
      pmr_icon = find("[data-field=pmr]").find(:xpath, "..").find("path", visible: :all)
      assert_equal IconHelper.svg(:solid, "wheelchair")[/ d="([^"]+)"/, 1], pmr_icon["d"]
      # Le texte venu de la base est affiché tel quel, jamais interprété comme du HTML
      assert_text "Hospitalisation <b>adulte</b>."
      assert_no_selector ".cp-desc b"
      # Les autres bâtiments du même pôle
      click_on "Rigel"
    end
    assert_equal ["zone-rigel"], lit

    within("#carte-panel") { find("button[aria-label='Fermer la fiche']").click }
    assert_empty lit
    assert_text "Cliquez sur un bâtiment"
  end

  test "B6 : la recherche ignore les accents" do
    visit carte_path
    fill_in "Rechercher sur le plan", with: "betelgeuse"
    assert_equal ["zone-betelgeuse"], visible_buildings
    within("#carte-panel") { assert_link "Bételgeuse" }   # un seul résultat : sa fiche s'ouvre

    fill_in "Rechercher sur le plan", with: "orion"
    assert_equal %w[zone-betelgeuse zone-rigel], visible_buildings.sort

    find("button[aria-label='Effacer la recherche']").click
    assert_field "Rechercher sur le plan", with: ""
    assert_empty all(".carte-bldg-grp.is-dimmed", visible: :all)
  end

  test "A7 : la légende filtre au clavier et annonce son état" do
    visit carte_path
    legend = find("button.carte-leg[data-pole=lyra]")
    legend.send_keys(:enter)
    assert_equal "true", legend["aria-pressed"]
    assert_equal ["zone-vega"], visible_buildings

    legend.send_keys(:space)
    assert_equal "false", legend["aria-pressed"]
    assert_empty all(".carte-bldg-grp.is-dimmed", visible: :all)
  end

  test "A7 : Espace ou Entrée sur un bâtiment l'ouvre, sans faire défiler la page" do
    visit carte_path
    execute_script("document.documentElement.style.scrollBehavior = 'auto'")
    building("zone-vega").send_keys(:space)
    within("#carte-panel") { assert_link "Unité Véga" }
    before = evaluate_script("scrollY")
    building("zone-rigel").send_keys(:space)
    within("#carte-panel") { assert_link "Rigel" }
    assert_equal before, evaluate_script("scrollY")
  end

  test "sur téléphone, la liste montre le bâtiment sur le plan au lieu de quitter la page" do
    page.driver.browser.execute_cdp("Emulation.setDeviceMetricsOverride", width: 375, height: 800, deviceScaleFactor: 1, mobile: true)
    visit carte_path
    within(".carte-list") { click_on "Unité Véga" }
    assert_current_path carte_path
    assert_equal ["zone-vega"], lit
    within("#carte-panel") { assert_link "Unité Véga" }
  ensure
    page.driver.browser.execute_cdp("Emulation.clearDeviceMetricsOverride")
  end
end
