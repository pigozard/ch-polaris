require "test_helper"

# Avec importmap, un import relatif ("./mon_controller") fonctionne en développement
# mais répond 404 en production (les fichiers compilés ont une empreinte dans leur nom),
# ce qui casse tout le JavaScript du site. On importe donc toujours par le nom de l'importmap.
class JavascriptImportsTest < ActiveSupport::TestCase
  test "aucun import relatif dans app/javascript" do
    Rails.root.glob("app/javascript/**/*.js").each do |file|
      assert_no_match(/(from\s+|import\s*\(\s*)["']\.\.?\//, file.read,
                      "import relatif dans #{file.relative_path_from(Rails.root)}")
    end
  end

  # Les onglets, le menu et le panneau ont leurs propres contrôleurs Stimulus :
  # Bootstrap JS et Popper étaient chargés sur chaque page sans servir.
  test "Bootstrap JS et Popper ne sont plus chargés" do
    packages = Rails.application.importmap.packages.keys
    assert_not_includes packages, "bootstrap"
    assert_not_includes packages, "@popperjs/core"
    assert_no_match(/bootstrap|popper/, Rails.root.join("app/javascript/application.js").read)
  end

  test "aucune vue ne dépend de Bootstrap JS" do
    Rails.root.glob("app/views/**/*.erb").each do |file|
      assert_no_match(/data-bs-/, file.read, file.relative_path_from(Rails.root).to_s)
    end
  end

  test "le contrôleur d'exemple de Rails n'est plus livré" do
    assert_not Rails.root.join("app/javascript/controllers/hello_controller.js").exist?
  end
end
