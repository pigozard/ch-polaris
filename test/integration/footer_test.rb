require "test_helper"

class FooterTest < ActionDispatch::IntegrationTest
  test "le pied de page apparaît sur toutes les pages publiques" do
    [root_path, patients_path, professionnels_path, mes_droits_path,
     etp_programs_path, news_index_path, tools_path, cardiac_coherence_tool_path].each do |path|
      get path
      assert_select "footer.site-footer", 1, "pied de page absent ou en double sur #{path}"
    end
  end
end
