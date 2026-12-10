module CarteHelper
  # T6 / A7 : un bâtiment qui abrite une unité est un bouton (clavier, lecteur d'écran) qui ouvre sa fiche.
  # Les bâtiments de services (restauration, pharmacie, administration) n'ont pas de fiche : ils restent du dessin.
  def carte_building_attributes(zone_id)
    name = @carte_unit_names[zone_id]
    return "" unless name

    tag.attributes(role: "button", tabindex: 0, "aria-label": name,
                   data: { action: "click->carte#select keydown->carte#selectWithKey" })
  end
end
