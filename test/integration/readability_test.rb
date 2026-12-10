require "test_helper"

# A1 : un public fatigué, âgé, ou dont le traitement trouble la vue.
# Corps de texte à 16 px, texte secondaire à 14 px au moins, libellés (capitales espacées) à 12 px au moins.
# A2 : badges de pôle en texte foncé sur teinte claire, pas en couleur vive sur fond pâle.
class ReadabilityTest < ActiveSupport::TestCase
  ROOT_PX = 16.0

  # [sélecteur, déclarations] de chaque règle CSS (hors <svg>, dont le texte est mis à l'échelle)
  def rules(css)
    css.gsub(%r{/\*.*?\*/}m, "").scan(/([^{}]+)\{([^{}]*)\}/)
  end

  def px(value)
    number = value.to_f
    value.end_with?("rem") ? number * ROOT_PX : number
  end

  def sources
    {
      # Les styles de la page du plan y sont aussi (T6). Ceux du dessin SVG restent dans le SVG :
      # leur texte est mis à l'échelle avec le dessin, la règle des 14 px ne s'y applique pas.
      "polaris.css" => Rails.root.join("app/assets/stylesheets/polaris.css").read
    }
  end

  test "le corps de texte est à 16 px" do
    body = rules(sources["polaris.css"]).find { |selector, _| selector.strip == "body" }
    assert_match(/font-size:\s*(16px|1rem)/, body[1])
  end

  test "aucun texte sous 12 px, et le texte secondaire à 14 px au moins" do
    sources.each do |file, css|
      rules(css).each do |selector, declarations|
        next unless (size = declarations[/font-size:\s*([\d.]+(?:rem|px))/, 1])

        label = declarations.match?(/text-transform:\s*uppercase|letter-spacing/)
        minimum = label ? 12 : 14
        assert_operator px(size), :>=, minimum,
                        "#{file} : « #{selector.strip} » à #{size} (minimum #{minimum} px#{' pour un libellé' if label})"
      end
    end
  end

  test "les badges de pôle sont en texte foncé sur teinte claire" do
    cmp = Rails.root.join("app/views/pages/_cmp_result.html.erb").read
    assert_includes cmp, "unit-pole-badge"
    assert_no_match(/color:<%= cmp\.pole\.color %>/, cmp)
    carte = Rails.root.join("app/views/pages/carte.html.erb").read
    assert_no_match(/function darkened/, carte)
  end
end
