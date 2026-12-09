# Fiche d'une unité : /annuaire/:slug (C1).
# Page complète partageable ; le panneau de l'annuaire charge la même fiche
# dans le cadre Turbo « unit-panel » (un seul gabarit : units/_details).
class UnitsController < ApplicationController
  def show
    @unit = Unit.includes(:pole, :schedules, :sectors, :unit_regulation).find_by!(slug: params[:slug])
  end
end
