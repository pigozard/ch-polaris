require "test_helper"

# Obligation légale (LCEN, art. 6) : éditeur et hébergeur identifiés, page accessible depuis chaque page
class LegalNoticeTest < ActionDispatch::IntegrationTest
  test "la page indique l'éditeur, l'hébergeur et le caractère fictif du site" do
    get mentions_legales_path
    assert_response :success
    assert_select "h2", "Éditeur et directeur de la publication"
    assert_select "h2", "Hébergeur"
    assert_match "Salesforce, Inc.", response.body
    assert_match "Le Centre Hospitalier Polaris n'existe pas", response.body
  end

  test "le pied de page renvoie vers les mentions légales" do
    get patients_path
    assert_select "footer.site-footer a[href=?]", mentions_legales_path, text: "Mentions légales"
  end
end
