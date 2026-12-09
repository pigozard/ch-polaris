require "test_helper"

# Les fichiers de /assets/ ont une empreinte dans leur nom (application-3f5a….css) :
# le nom change à chaque version, on peut donc les garder en cache un an.
# Les autres fichiers de public/ (favicon, robots.txt, pages d'erreur) n'en ont pas :
# un cache long les figerait chez le visiteur après une modification.
class AssetsCacheControlTest < ActiveSupport::TestCase
  def call(path, status: 200)
    app = ->(_env) { [status, { "content-type" => "text/css" }, ["body"]] }
    AssetsCacheControl.new(app).call(Rack::MockRequest.env_for(path))
  end

  test "un fichier de /assets/ est mis en cache un an, sans revalidation" do
    _status, headers, _body = call("/assets/application-abc123.css")
    assert_equal "public, max-age=31536000, immutable", headers["cache-control"]
  end

  test "les fichiers sans empreinte de public/ ne sont pas mis en cache long" do
    %w[/favicon.ico /robots.txt /404.html /].each do |path|
      _status, headers, _body = call(path)
      assert_nil headers["cache-control"], path
    end
  end

  test "un fichier de /assets/ introuvable n'est pas mis en cache" do
    _status, headers, _body = call("/assets/absent.css", status: 404)
    assert_nil headers["cache-control"]
  end

  test "la production branche le cache long et garde la consigne noindex" do
    production = Rails.root.join("config/environments/production.rb").read
    assert_includes production, "config.middleware.insert_before ActionDispatch::Static, AssetsCacheControl"
    assert_includes production, '"X-Robots-Tag" => "noindex, nofollow"'
  end
end
