require "test_helper"

# Bootstrap remplace le contour de focus des liens du menu par un halo bleu à 25 % d'opacité,
# presque invisible. Tous les éléments du menu doivent garder le contour net du site.
class FocusStylesTest < ActiveSupport::TestCase
  CSS = Rails.root.join("app/assets/stylesheets/polaris.css").read

  test "les liens du menu ont le même contour de focus que le reste du site" do
    rule = CSS[/\.nav-link:focus-visible[^{]*\{[^}]*\}/m]
    assert rule, "pas de règle .nav-link:focus-visible"
    assert_includes rule, "outline: 3px solid var(--teal)"
    assert_includes rule, "box-shadow: none"
  end
end
