require "test_helper"

# T4 : plus de police Font Awesome ; chaque icône utilisée existe en SVG dans vendor/icons
class IconsTest < ActionDispatch::IntegrationTest
  VIEWS = Rails.root.glob("app/views/**/*.erb")

  test "les vues n'utilisent plus les classes de la police Font Awesome" do
    VIEWS.each do |file|
      assert_no_match(/class="fa[ -]/, file.read, file.relative_path_from(Rails.root).to_s)
    end
  end

  test "la police Font Awesome n'est plus chargée" do
    assert_no_match(/font-awesome/, Rails.root.join("Gemfile").read)
    css = Rails.application.assets["application.css"].to_s
    assert_no_match(/font-family:\s*"Font Awesome|fa-solid-900/, css)
    assert_no_match(/font-family:\s*"Font Awesome/, Rails.root.join("app/assets/stylesheets/polaris.css").read)
  end

  test "chaque icône nommée dans les vues existe" do
    names = VIEWS.flat_map do |file|
      text = file.read
      text.scan(/\bicon[ (]"([a-z0-9-]+)"(, set: :brands)?/).map { |name, brands| [brands ? "brands" : "solid", name] } +
        text.scan(/icon_name: "([a-z0-9-]+)"/).map { |(name)| ["solid", name] }
    end
    assert_operator names.uniq.size, :>=, 50
    names.uniq.each do |set, name|
      assert Rails.root.join("vendor/icons/fontawesome/#{set}/#{name}.svg").exist?, "#{set}/#{name}.svg manquant"
    end
  end

  test "la licence des icônes est jointe" do
    assert Rails.root.join("vendor/icons/fontawesome/LICENSE.txt").exist?
  end
end
