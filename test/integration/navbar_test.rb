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

  # Page active : aria-current="page" sur la page exacte,
  # aria-current="true" sur la rubrique quand on est sur une de ses sous-pages
  test "la navbar indique la page active" do
    {
      root_path            => [root_path, "page"],
      hopital_path         => [hopital_path, "page"],
      patients_path        => [patients_path, "page"],
      professionnels_path  => [professionnels_path, "page"],
      annuaire_path        => [annuaire_path, "page"],
      carte_path           => [carte_path, "page"],
      mes_droits_path      => [patients_path, "true"],
      tools_path           => [patients_path, "true"],
      etp_programs_path    => [patients_path, "true"],
      scales_path          => [professionnels_path, "true"],
      bep_tool_path        => [professionnels_path, "true"],
      news_index_path      => [hopital_path, "true"]
    }.each do |path, (active_href, value)|
      get path
      assert_select ".nav-links a[aria-current]", 1, "une seule rubrique active attendue sur #{path}"
      assert_select ".nav-links a[href=?][aria-current=?]", active_href, value, 1,
                    "#{active_href} devrait être actif (#{value}) sur #{path}"
    end
  end

  test "aucune rubrique active sur les mentions légales" do
    get mentions_legales_path
    assert_select ".nav-links a[aria-current]", 0
  end
end
