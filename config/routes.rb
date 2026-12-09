Rails.application.routes.draw do
  root to: "pages#home"

  get "patients",        to: "pages#patients"
  get "professionnels",  to: "pages#professionnels"
  get "hopital",         to: "pages#hopital"
  get "carte",           to: "pages#carte"
  get "annuaire",                 to: "pages#annuaire",        as: :annuaire
  get "annuaire/:slug",           to: "units#show",            as: :unit
  get "patients/trouver-mon-cmp", to: "pages#trouver_mon_cmp", as: :trouver_mon_cmp
  get "patients/preparer-mon-sejour", to: "pages#preparer_mon_sejour", as: :preparer_mon_sejour
  get "patients/mes-droits",          to: "pages#mes_droits",          as: :mes_droits
  get "mentions-legales",             to: "pages#mentions_legales",    as: :mentions_legales
  get "projet",                       to: "pages#projet",              as: :projet

  # Outils bien-être (un outil = une action de ToolsController)
  get "patients/outils",                     to: "tools#index",             as: :tools
  get "patients/outils/coherence-cardiaque", to: "tools#cardiac_coherence", as: :cardiac_coherence_tool

  # Outils ETP pour les professionnels : le BEP, puis les outils de séance de chaque programme
  get "professionnels/outils-etp",                to: "etp_tools#index",   as: :etp_tools
  get "professionnels/outils-etp/bep",            to: "etp_tools#bep",     as: :bep_tool
  get "professionnels/outils-etp/programmes/:id", to: "etp_tools#program", as: :etp_program_tools

  # Échelles cliniques pour les professionnels (une échelle = une action de ScalesController)
  get "professionnels/echelles",         to: "scales#index",   as: :scales
  get "professionnels/echelles/ciwa-ar", to: "scales#ciwa_ar", as: :ciwa_ar_scale

  resources :etp_programs, path: "etp", only: [:index, :show]
  resources :news, path: "actualites", only: [:index, :show]

  get "up" => "rails/health#show", as: :rails_health_check
end
