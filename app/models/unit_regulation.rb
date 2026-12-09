class UnitRegulation < ApplicationRecord
  belongs_to :unit

  # T7 : allowed_items et forbidden_items sont des colonnes jsonb (listes de textes) :
  # Rails les lit et les écrit directement comme des tableaux Ruby, sans serialize.
  ITEM_LISTS = %i[allowed_items forbidden_items].freeze

  validate :item_lists_are_lists

  private

  # Une liste déjà encodée ('["Livres"]') serait enregistrée comme une simple chaîne
  def item_lists_are_lists
    ITEM_LISTS.each do |list|
      value = self[list]
      errors.add(list, :not_a_list, message: "doit être une liste de textes") unless value.is_a?(Array) && value.all?(String)
    end
  end
end
