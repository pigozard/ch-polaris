# Outils ETP des professionnels : tout se remplit dans le navigateur (Stimulus), rien n'est enregistré
class EtpToolsController < ApplicationController
  before_action :set_programs, only: [:index, :bep]

  def index
  end

  # Bilan éducatif partagé : entretien initial avant l'entrée dans un programme
  def bep
  end

  # Outils de séance d'un programme (ajoutés programme par programme)
  def program
    @etp_program = EtpProgram.find_by!(slug: params[:id])
  end

  private

  def set_programs
    @etp_programs = EtpProgram.order(:name)
  end
end
