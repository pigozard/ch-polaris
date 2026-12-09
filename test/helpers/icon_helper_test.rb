require "test_helper"

# T4 : icônes en SVG dans la page, au lieu de la police Font Awesome (155 Ko chargés sur chaque page)
class IconHelperTest < ActionView::TestCase
  test "une icône est un SVG décoratif, de la couleur du texte" do
    html = Nokogiri::HTML.fragment(icon("phone"))
    i = html.at_css("i.icon[aria-hidden=true]")
    assert i, "enveloppe <i class=\"icon\" aria-hidden=\"true\">"
    svg = i.at_css("svg")
    assert_equal "0 0 512 512", svg["viewbox"] || svg["viewBox"]
    assert_equal "currentColor", svg["fill"]
    assert_equal "false", svg["focusable"]
    assert_equal "1em", svg["height"]
    assert svg.at_css("path[d]")
    assert_no_match(/<!--/, i.to_html, "le commentaire de licence n'est pas répété dans chaque page")
  end

  test "la largeur suit les proportions du dessin" do
    svg = Nokogiri::HTML.fragment(icon("location-dot")).at_css("svg")   # viewBox 384 × 512
    assert_equal "0.75em", svg["width"]
  end

  test "des classes en plus, et les logos de marque" do
    assert_match(/class="icon icon-allowed"/, icon("circle-check", class: "icon-allowed"))
    assert Nokogiri::HTML.fragment(icon("github", set: :brands)).at_css("svg path")
  end

  test "une icône inconnue est une erreur, pas un trou silencieux" do
    assert_raises(ArgumentError) { icon("nexiste-pas") }
  end
end
