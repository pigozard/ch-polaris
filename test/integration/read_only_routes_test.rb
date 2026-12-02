require "test_helper"

# Site en lecture seule : aucune route ne permet d'écrire (formulaire, envoi de fichier, email entrant)
class ReadOnlyRoutesTest < ActionDispatch::IntegrationTest
  test "toutes les routes de l'application sont en GET" do
    verbs = Rails.application.routes.routes.map(&:verb).reject(&:empty?).uniq
    assert_equal ["GET"], verbs
  end

  test "l'envoi de fichiers Active Storage n'est pas accessible" do
    post "/rails/active_storage/direct_uploads"
    assert_response :not_found
  end
end
