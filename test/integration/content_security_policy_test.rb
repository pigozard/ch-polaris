require "test_helper"

# Content Security Policy : le navigateur ne charge que les ressources du site lui-même
class ContentSecurityPolicyTest < ActionDispatch::IntegrationTest
  test "chaque page envoie une politique qui n'autorise que le site lui-même" do
    get root_path
    csp = response.headers["Content-Security-Policy"]
    assert_match(/default-src 'self'/, csp)
    assert_match(/object-src 'none'/, csp)
    assert_match(/frame-ancestors 'none'/, csp)
    assert_match(/script-src 'self' 'nonce-/, csp)
  end

  test "dès la première visite, le nonce n'est pas vide et reste le même d'une page à l'autre" do
    get root_path
    first = response.headers["Content-Security-Policy"][/'nonce-([^']*)'/, 1]
    assert_predicate first, :present?

    get patients_path
    assert_equal first, response.headers["Content-Security-Policy"][/'nonce-([^']*)'/, 1]
  end

  test "le script du plan porte le nonce de la politique" do
    get carte_path
    nonce = response.headers["Content-Security-Policy"][/'nonce-([^']+)'/, 1]
    assert_select "script[nonce=?]", nonce
  end
end
