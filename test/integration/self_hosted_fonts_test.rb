require "test_helper"

# Polices hébergées sur le site : aucune requête vers Google (l'adresse IP des visiteurs n'est pas transmise)
class SelfHostedFontsTest < ActionDispatch::IntegrationTest
  test "aucun fichier n'appelle Google Fonts" do
    Dir[Rails.root.join("app/{assets/stylesheets,views}/**/*.{css,scss,erb}")].each do |file|
      assert_no_match(/fonts\.(googleapis|gstatic)\.com/, File.read(file), "Google Fonts appelé dans #{file}")
    end
  end

  test "le CSS compilé sert les polices depuis le pipeline d'assets" do
    css = Rails.application.assets["application.css"].to_s
    assert_match %r{url\(/assets/dm-sans-latin-wght-normal-\h+\.woff2\)}, css
    assert_no_match %r{url\(/fonts/}, css, "police introuvable dans app/assets/fonts"
  end

  # T9 : polices variables, un fichier couvre toutes les graisses (avant : 10 fichiers, 9 chargés, 177 Ko)
  VARIABLE_FONTS = %w[dm-sans-latin-wght-normal cormorant-garamond-latin-wght-normal cormorant-garamond-latin-wght-italic].freeze

  test "les polices sont variables : trois fichiers en tout, légers" do
    fonts = Rails.root.glob("app/assets/fonts/*.woff2").map { |f| f.basename(".woff2").to_s }
    assert_equal VARIABLE_FONTS.sort, fonts.sort
    total = Rails.root.glob("app/assets/fonts/*.woff2").sum(&:size)
    assert_operator total, :<, 120.kilobytes
  end

  test "chaque police variable est déclarée une fois, avec sa plage de graisses" do
    scss = Rails.root.join("app/assets/stylesheets/config/_fonts.scss").read
    assert_equal 3, scss.scan("@font-face").size
    assert_match(/font-family: "DM Sans";\s*font-style: normal;\s*font-weight: 100 1000;/, scss)
    assert_match(/font-family: "Cormorant Garamond";\s*font-style: normal;\s*font-weight: 300 700;/, scss)
    assert_match(/font-family: "Cormorant Garamond";\s*font-style: italic;\s*font-weight: 300 700;/, scss)
    VARIABLE_FONTS.each { |font| assert_includes scss, "#{font}.woff2" }
  end
end
