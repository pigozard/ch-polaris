require "test_helper"

# Numéros d'urgence réels (seuls numéros réels du site) : partout où ils sont affichés,
# on donne le 15 (SAMU), le 112 (numéro d'urgence européen) et le 3114 (prévention du suicide)
class EmergencyNumbersTest < ActiveSupport::TestCase
  # Exception : le bouton de l'en-tête est un raccourci vers le seul 3114 (place limitée) ;
  # les trois numéros restent sur les bandeaux d'urgence des pages.
  NAVBAR = Rails.root.join("app/views/shared/_navbar.html.erb")
  FILES = Rails.root.glob("{app/views/**/*.erb,public/*.html}")
                    .select { |f| f.read.include?("3114") } - [NAVBAR]

  test "chaque page qui affiche le 3114 affiche aussi le 15 et le 112" do
    # Le bandeau des pages est écrit une seule fois (shared/_urgence) : 8 fichiers au total
    assert_operator FILES.size, :>=, 8
    FILES.each do |file|
      assert_match(/\b15\b/, file.read, "15 absent de #{file.relative_path_from(Rails.root)}")
      assert_match(/\b112\b/, file.read, "112 absent de #{file.relative_path_from(Rails.root)}")
    end
  end
end
