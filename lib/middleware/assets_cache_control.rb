# Cache long pour les fichiers de /assets/ uniquement.
#
# Leur nom contient une empreinte (application-3f5a….css) qui change à chaque version :
# le navigateur peut les garder un an sans redemander. Les autres fichiers de public/
# (favicon, robots.txt, pages d'erreur) n'ont pas d'empreinte et gardent le comportement par défaut.
#
# Branché en production devant ActionDispatch::Static (config/environments/production.rb).
class AssetsCacheControl
  IMMUTABLE = "public, max-age=31536000, immutable".freeze

  def initialize(app)
    @app = app
  end

  def call(env)
    status, headers, body = @app.call(env)
    if status == 200 && env["PATH_INFO"].start_with?("/assets/")
      headers["cache-control"] = IMMUTABLE
    end
    [status, headers, body]
  end
end
