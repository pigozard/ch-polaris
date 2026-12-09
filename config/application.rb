require_relative "boot"

# Modules de Rails chargés un par un plutôt que "rails/all" :
# pas d'Action Mailbox (réception d'emails), qui ajoutait des routes POST inutiles,
# ni d'Action Cable (WebSockets), que le site n'utilise pas
require "active_record/railtie"
require "active_storage/engine"
require "action_controller/railtie"
require "action_view/railtie"
require "action_mailer/railtie"
require "active_job/railtie"
require "action_text/engine"
require "rails/test_unit/railtie"

require_relative "../lib/middleware/assets_cache_control"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module ChPolaris
  class Application < Rails::Application
    config.generators do |generate|
      generate.assets false
      generate.helper false
      generate.test_framework :test_unit, fixture: false
    end
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 7.1

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    # lib/middleware est chargé à la main (ci-dessus) : un middleware sert dès le démarrage
    config.autoload_lib(ignore: %w(assets middleware tasks))

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"
    config.i18n.default_locale = :fr
    config.i18n.available_locales = [:fr, :en]
    # Textes sans traduction française (messages par défaut de Rails) : on retombe sur l'anglais
    config.i18n.fallbacks = [:en]

    # Site en lecture seule : Active Storage reste chargé pour Action Text (contenu des actualités),
    # mais sans ses routes d'envoi de fichiers (direct_uploads, disk), accessibles à tout visiteur
    config.active_storage.draw_routes = false

    # Site fictif : chaque page demande aux moteurs de recherche de ne pas l'indexer (en plus de la balise meta)
    config.action_dispatch.default_headers["X-Robots-Tag"] = "noindex, nofollow"

    # config.eager_load_paths << Rails.root.join("extras")
  end
end
