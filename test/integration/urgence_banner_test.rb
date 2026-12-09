require "test_helper"

# Un seul bandeau d'urgence (partiel shared/_urgence), identique partout,
# avec des numéros cliquables pour appeler directement depuis un téléphone
class UrgenceBannerTest < ActionDispatch::IntegrationTest
  PAGES = %i[root_path patients_path mes_droits_path preparer_mon_sejour_path cardiac_coherence_tool_path].freeze

  test "le même bandeau d'urgence, avec des numéros cliquables, sur chaque page concernée" do
    PAGES.each do |page|
      get send(page)
      assert_select "aside.hub-urgence[aria-label=?]", "Numéros d'urgence", 1, "bandeau absent sur #{page}" do
        # Vrais boutons d'appel (au moins 44 px de haut, voir .hub-urgence-call), pas des liens de 18 px
        %w[15 112 3114].each do |number|
          assert_select "a.hub-urgence-call[href=?]", "tel:#{number}", /#{number}/
        end
      end
    end
  end

  # Sur téléphone, le bloc d'urgence doit arriver sans défiler un écran et demi
  test "sur l'accueil, le bloc d'urgence vient avant les chiffres clés" do
    get root_path
    body = response.body
    assert_operator body.index("hub-urgence"), :<, body.index("stats-band")
    assert_operator body.index("hero-doors"), :<, body.index("hub-urgence")
  end

  # Le bouton d'appel le plus visible du site doit servir une personne en détresse :
  # le 3114 dans l'en-tête, le standard (fictif) reste dans le pied de page
  test "le bouton d'appel de l'en-tête compose le 3114, le standard est dans le pied de page" do
    get annuaire_path
    assert_select "nav.site-nav a.nav-phone[href=?]", "tel:3114", 1 do
      assert_select ".nav-phone-number", "3114"
    end
    assert_select "nav.site-nav a.nav-phone[aria-label*=?]", "prévention du suicide"
    assert_select "nav.site-nav a[href=?]", "tel:0536490000", 0
    assert_select "footer a[href=?]", "tel:0536490000"
  end

  test "l'ancienne bande d'urgence de l'accueil a disparu" do
    get root_path
    assert_select ".urgences-banner", 0
  end

  test "la carte urgence de Notre établissement a des numéros cliquables" do
    get hopital_path
    assert_select ".hopital-contact-card--urgence" do
      %w[15 112 3114].each { |number| assert_select "a[href=?]", "tel:#{number}" }
    end
  end
end
