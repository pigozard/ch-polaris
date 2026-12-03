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
end
