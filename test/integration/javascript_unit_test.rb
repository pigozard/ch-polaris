require "test_helper"
require "open3"

# Lance les tests JavaScript purs (test/javascript/*.test.mjs) avec Node,
# pour qu'un simple `bin/rails test` les couvre aussi.
class JavascriptUnitTest < ActiveSupport::TestCase
  test "les tests JavaScript passent" do
    skip "Node n'est pas installé" unless system("node", "--version", out: File::NULL, err: File::NULL)

    files = Rails.root.glob("test/javascript/*.test.mjs").map(&:to_s)
    # --experimental-detect-module : les fichiers .js de app/javascript sont des modules ES
    # sans package.json (Node 20) ; inutile à partir de Node 22
    output, status = Open3.capture2e("node", "--experimental-detect-module", "--test", *files)
    assert status.success?, output
  end
end
