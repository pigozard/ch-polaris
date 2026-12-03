require "test_helper"

# Sur mobile, les liens de la navbar se replient derrière un bouton « Menu ».
# Le bouton est caché sans JavaScript : les liens restent alors visibles (ils passent à la ligne).
class NavbarTest < ActionDispatch::IntegrationTest
  test "la navbar a un bouton menu accessible qui contrôle la liste des liens" do
    get root_path
    assert_select "nav.site-nav[data-controller=nav]" do
      assert_select "button.nav-toggle[hidden][aria-expanded=false][aria-controls=nav-menu]", 1
      assert_select "ul#nav-menu.nav-links", 1
    end
  end
end
