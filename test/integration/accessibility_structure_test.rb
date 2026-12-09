require "test_helper"

# A4 : titres sur les cartes (un lecteur d'écran saute de carte en carte par les titres).
# A5 : les contenus qui changent sont annoncés.
# A8 : cibles tactiles d'au moins 44 px.
class AccessibilityStructureTest < ActionDispatch::IntegrationTest
  setup do
    pole = Pole.create!(name: "Pôle Test", slug: "pole-test", color: "#3B82F6", position: 1,
                        description: "Psychiatrie adulte. Secteur nord.")
    Unit.create!(pole: pole, name: "CMP Test", unit_type: "cmp")
  end

  test "les cartes des espaces ont un titre de niveau 2, sous le h1" do
    [patients_path, professionnels_path].each do |path|
      get path
      cards = css_select(".hub-card").size
      assert_operator cards, :>, 0
      assert_select ".hub-card h2.hub-card-title", cards, "chaque carte de #{path} doit avoir un h2"
    end
  end

  test "les cartes placées sous un h2 ont un titre de niveau 3" do
    [tools_path, scales_path, etp_tools_path].each do |path|
      get path
      assert_select ".hub-card h3.hub-card-title", css_select(".hub-card").size, path
    end
  end

  test "aucun titre de carte n'est un simple span" do
    Rails.root.glob("app/views/**/*.erb").each do |file|
      assert_no_match(/<span class="hub-card-title"/, file.read, file.relative_path_from(Rails.root).to_s)
    end
  end

  test "sur l'accueil, chaque pôle a un titre" do
    get root_path
    assert_select ".pole-mini-card h3.pole-mini-name", "Pôle Test"
  end

  test "le résultat de Trouver mon CMP est annoncé quand il s'affiche" do
    get patients_path
    assert_select "turbo-frame#cmp-result[aria-live=polite]"
  end

  test "le score de la CIWA-Ar est annoncé quand il change" do
    get ciwa_ar_scale_path
    assert_select ".scale-result[role=status]"
    assert_select ".scale-result [aria-live]", 0   # role=status suffit, pas de double annonce
  end

  test "les pastilles de filtre et le bouton de fermeture font au moins 44 px" do
    css = Rails.root.join("app/assets/stylesheets/polaris.css").read
    chip = css[/^\.annuaire-chip \{[^}]*\}/m]
    assert_match(/min-height:\s*44px/, chip)
    close = css[/^\.annuaire-panel-close \{[^}]*\}/m]
    assert_match(/width:\s*44px/, close)
    assert_match(/height:\s*44px/, close)
  end
end
