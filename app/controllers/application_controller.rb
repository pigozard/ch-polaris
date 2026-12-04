class ApplicationController < ActionController::Base
  CANONICAL_HOST = "ch-polaris.eu"

  before_action :redirect_to_canonical_domain, if: -> { Rails.env.production? }

  private

  # Redirige l'ancien domaine (herokuapp) et www vers ch-polaris.eu
  def redirect_to_canonical_domain
    return if request.host == CANONICAL_HOST

    redirect_to "https://#{CANONICAL_HOST}#{request.fullpath}",
                status: :moved_permanently, allow_other_host: true
  end
end
