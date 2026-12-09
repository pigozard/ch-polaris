require "test_helper"

# Pages d'outil : l'en-tête ne doit pas occuper tout le premier écran,
# l'outil (bouton Commencer, première question) doit arriver vite.
class ToolPagesHeaderTest < ActionDispatch::IntegrationTest
  test "les pages d'outil ont un en-tête compact" do
    [cardiac_coherence_tool_path, ciwa_ar_scale_path, bep_tool_path].each do |path|
      get path
      assert_select "section.hub-hero.hub-hero--compact", 1, "en-tête compact attendu sur #{path}"
    end
  end
end
