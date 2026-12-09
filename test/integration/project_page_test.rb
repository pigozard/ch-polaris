require "test_helper"

# C5 : le projet se présente (qui, pourquoi, avec quoi, comment faire un retour).
# C6 : un aperçu au partage (Open Graph), puisque le site ne vit que par les liens partagés.
class ProjectPageTest < ActionDispatch::IntegrationTest
  test "GET /projet présente l'auteur, l'intention, les technologies et le retour" do
    get projet_path
    assert_response :success
    assert_select "h1", /projet/i
    assert_select "a[href=?]", "https://pierre-gozard.com"
    assert_select "a[href=?]", "https://github.com/pigozard"
    assert_select "a[href=?]", "https://github.com/pigozard/ch-polaris"
    assert_select "a[href=?]", "https://www.linkedin.com/in/pierregozard/", minimum: 2
    assert_includes response.body, "Pierre Gozard"
    assert_includes response.body, "Ruby on Rails"
    assert_select "h2", /Pourquoi/
    assert_select "h2", /retour/i
  end

  # C3 : ce qui était annoncé par des cartes « À venir » est regroupé ici
  test "la page projet présente les prochaines étapes" do
    get projet_path
    assert_select "section#prochaines-etapes h2", /Prochaines étapes/
    %w[Questions\ fréquentes contacter HAD Hamilton EVA séance].each do |item|
      assert_select "#prochaines-etapes li", { text: /#{item}/i }, item
    end
  end

  test "le bandeau de démonstration et le pied de page mènent à la page projet" do
    get root_path
    assert_select ".demo-banner a[href=?]", projet_path, minimum: 1
    assert_select "footer a[href=?]", projet_path
  end

  test "chaque page a un aperçu de partage complet" do
    get root_path
    assert_select "meta[property='og:title'][content=?]", "CH Polaris — Centre Hospitalier Psychiatrique"
    assert_select "meta[property='og:type'][content=website]"
    assert_select "meta[property='og:locale'][content=fr_FR]"
    assert_select "meta[property='og:url'][content=?]", "http://www.example.com/"
    assert_select "meta[property='og:image'][content*=?]", "og-ch-polaris"
    assert_select "meta[property='og:image'][content^=http]"
    assert_select "meta[name='twitter:card'][content=summary_large_image]"
  end

  test "la page projet a son propre titre et sa propre description de partage" do
    get projet_path
    assert_select "meta[property='og:title'][content=?]", "Le projet — CH Polaris"
    description = css_select("meta[name=description]").first["content"]
    assert_match(/démonstration/i, description)
    assert_select "meta[property='og:description'][content=?]", description
    get root_path
    assert_not_equal description, css_select("meta[name=description]").first["content"]
  end
end
