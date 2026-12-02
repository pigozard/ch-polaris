require "test_helper"

# Site fictif : il ne doit pas apparaître dans les moteurs de recherche
class NoIndexingTest < ActionDispatch::IntegrationTest
  test "les pages demandent aux moteurs de ne pas les indexer, par balise meta et par en-tête" do
    get root_path
    assert_select "meta[name=robots][content='noindex, nofollow']"
    assert_equal "noindex, nofollow", response.headers["X-Robots-Tag"]
  end

  # Un robot bloqué par robots.txt ne lit pas la page, donc ne voit jamais la consigne noindex
  test "robots.txt laisse les robots lire les pages" do
    robots = Rails.public_path.join("robots.txt").read
    assert_match(/^User-agent: \*$/, robots)
    assert_no_match(%r{^Disallow: /}, robots)
  end
end
