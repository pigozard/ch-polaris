require "test_helper"

# Les chiffres affichés (pôles, unités, programmes ETP) viennent de la base :
# si on ajoute un pôle ou un programme, les textes suivent sans retoucher les vues
class LiveCountsTest < ActionDispatch::IntegrationTest
  setup do
    # 2 pôles, 3 unités, 3 programmes : des nombres différents de ceux qui étaient écrits en dur (5)
    lyra  = Pole.create!(name: "Pôle Lyra", slug: "pole-lyra", color: "#3B82F6", position: 1)
    orion = Pole.create!(name: "Pôle Orion", slug: "pole-orion", color: "#8B5CF6", position: 2)
    utep = Unit.create!(pole: lyra, name: "UTEP Test", unit_type: "utep")
    Unit.create!(pole: lyra, name: "CMP Test", unit_type: "cmp")
    Unit.create!(pole: orion, name: "HDJ Test", unit_type: "hdj")
    %w[bipolar anxiety depression].each do |pathology|
      EtpProgram.create!(unit: utep, name: "Programme #{pathology}", pathology: pathology,
                         modality: "group", prerequisites: "Entretien préalable.")
    end
  end

  test "Notre établissement affiche les nombres de la base" do
    get hopital_path
    assert_select "#poles-title", "2 pôles d'expertise"
    assert_select ".section-meta", "3 unités au total"
    assert_select ".tab-list li", "3 programmes ETP validés ARS"
    assert_select ".hopital-hero-lead", /2 pôles, 3 unités/
    assert_includes response.body, "en lien avec les 2 pôles"
  end

  test "l'accueil affiche les nombres de la base dans son texte" do
    get root_path
    assert_select ".etab-intro", /2 pôles coordonnés, 3 unités\./
  end

  test "aucune vue n'interroge la base directement avec Unit.count" do
    Rails.root.glob("app/views/**/*.erb").each do |file|
      assert_not file.read.include?("Unit.count"), "Unit.count dans #{file.relative_path_from(Rails.root)}"
    end
  end
end
