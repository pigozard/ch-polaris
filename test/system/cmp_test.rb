require "application_system_test_case"

# « Trouver mon CMP » (/patients) : le résultat, inséré par Turbo, dans un vrai navigateur.
class CmpSystemTest < ApplicationSystemTestCase
  TEAL_DARK = "rgba(31, 94, 92, 1)"   # --teal-dark (#1f5e5c)

  setup do
    pole = Pole.create!(name: "Pôle Lyra", slug: "lyra", color: "#F97316", position: 1)
    cmp = Unit.create!(pole: pole, name: "CMP Électre", unit_type: "cmp", audience: "adult",
                       phone: "05 36 49 30 30", email: "electre@ch-polaris.fictif")
    Sector.create!(unit: cmp, postal_code: "99991", city: "Polaris")
  end

  test "les liens du résultat sont aux couleurs du site, plus le bleu par défaut du navigateur" do
    visit patients_path
    find("input[aria-label='Code postal']").set("99991")
    click_on "Rechercher"

    within(".cmp-result-card") do
      ["CMP Électre", "05 36 49 30 30", "electre@ch-polaris.fictif"].each do |text|
        assert_equal TEAL_DARK, find_link(text).style("color")["color"], text
      end
    end
  end
end
