require "test_helper"

# Site fictif : il ne doit pas apparaître dans les moteurs de recherche
class NoIndexingTest < ActionDispatch::IntegrationTest
  test "les pages demandent aux moteurs de ne pas les indexer" do
    get root_path
    assert_select "meta[name=robots][content='noindex, nofollow']"
  end

  test "robots.txt interdit tout le site" do
    robots = Rails.public_path.join("robots.txt").read
    assert_match(%r{^User-agent: \*$}, robots)
    assert_match(%r{^Disallow: /$}, robots)
  end
end
