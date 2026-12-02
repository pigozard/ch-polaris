# Content Security Policy : le navigateur ne charge que ce que cette liste autorise.
# Si du code malveillant était injecté dans une page, il ne pourrait ni s'exécuter
# ni envoyer de données ailleurs. Le site n'utilise aucun service tiers : tout vient de lui-même.
# https://guides.rubyonrails.org/security.html#content-security-policy-header

Rails.application.configure do
  config.content_security_policy do |policy|
    policy.default_src     :self
    # Scripts : fichiers du site, plus les scripts écrits dans la page s'ils portent le nonce (voir plus bas)
    policy.script_src      :self
    # Styles : 'unsafe-inline' est nécessaire pour les attributs style="" des vues et du JS
    policy.style_src       :self, :unsafe_inline
    # data: pour les petites images SVG intégrées au CSS de Bootstrap
    policy.img_src         :self, :data
    policy.font_src        :self, :data
    policy.connect_src     :self
    policy.object_src      :none
    policy.base_uri        :self
    policy.form_action     :self
    # Le site ne peut pas être affiché dans une iframe d'un autre site
    policy.frame_ancestors :none
  end

  # Nonce : jeton aléatoire ajouté aux scripts écrits dans la page (importmap, plan du site).
  # Il est gardé en session pour rester le même d'une page à l'autre avec Turbo
  # (request.session.id serait vide à la première visite : les scripts seraient bloqués).
  # Seulement pour les scripts : avec un nonce, les navigateurs ignoreraient 'unsafe-inline' des styles.
  config.content_security_policy_nonce_generator = ->(request) { request.session[:csp_nonce] ||= SecureRandom.base64(16) }
  config.content_security_policy_nonce_directives = %w[script-src]
end
