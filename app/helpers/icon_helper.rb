# T4 : icônes en SVG écrites dans la page, à la place de la police Font Awesome
# (155 Ko de police + son CSS chargés sur chaque page pour une soixantaine d'icônes).
#
#   <%= icon "phone" %>                          → <i class="icon" aria-hidden="true"><svg …></svg></i>
#   <%= icon "circle-check", class: "icon-allowed" %>
#   <%= icon "github", set: :brands %>
#
# Les dessins sont ceux de Font Awesome Free 6.7.2 (vendor/icons/fontawesome, licence CC BY 4.0) :
# pour ajouter une icône, copier son fichier .svg depuis le paquet @fortawesome/fontawesome-free.
# L'enveloppe <i> garde les règles CSS existantes (« .unit-details__contacts i { … } ») ;
# le SVG prend la couleur du texte (currentColor) et fait 1em de haut, comme un caractère.
module IconHelper
  ICON_DIR = Rails.root.join("vendor/icons/fontawesome")
  SVGS = {}   # lus une seule fois par icône

  def icon(name, set: :solid, **options)
    tag.i(IconHelper.svg(set, name), class: ["icon", options[:class]].compact.join(" "), "aria-hidden": "true")
  end

  def self.svg(set, name)
    SVGS[[set.to_s, name.to_s]] ||= begin
      file = ICON_DIR.join(set.to_s, "#{name}.svg")
      raise ArgumentError, "icône inconnue : #{set}/#{name} (fichier #{file} absent)" unless file.exist?

      source = file.read
      view_box = source[/viewBox="([^"]+)"/, 1]
      width, height = view_box.split.last(2).map(&:to_f)
      paths = source.scan(/<path [^>]*\/>/).join
      %(<svg xmlns="http://www.w3.org/2000/svg" viewBox="#{view_box}" width="#{(width / height).round(4).to_s.delete_suffix('.0')}em" height="1em" fill="currentColor" focusable="false">#{paths}</svg>).html_safe
    end
  end
end
