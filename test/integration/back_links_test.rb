require "test_helper"

# Les pages ouvertes depuis la navbar avec l'en-tête des espaces (hub-hero)
# proposent toutes un retour à l'accueil, comme Patients et Professionnels
class BackLinksTest < ActionDispatch::IntegrationTest
  test "les pages de premier niveau ont un lien retour à l'accueil" do
    [patients_path, professionnels_path, annuaire_path, carte_path].each do |path|
      get path
      assert_select ".hub-hero a.hub-switch-link[href=?]", root_path, { text: "← Retour à l'accueil" },
                    "lien retour absent sur #{path}"
    end
  end
end
