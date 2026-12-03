require "test_helper"

# Site en lecture seule : l'éditeur de texte Trix (Action Text) ne sert à rien côté visiteur,
# on ne le charge donc pas. Le contenu des actualités reste affiché par Action Text côté serveur.
class NoRichTextEditorTest < ActionDispatch::IntegrationTest
  test "les pages ne chargent ni Trix ni le JavaScript d'Action Text" do
    get root_path
    assert_no_match(/trix|actiontext/, response.body)
  end
end
