require "test_helper"

# T7 : objets autorisés et interdits. Avant : du JSON dans une colonne texte, que les seeds encodaient
# une seconde fois (.to_json) : la fiche affichait une seule puce avec le texte brut ["livres…","…"].
class UnitRegulationTest < ActiveSupport::TestCase
  setup do
    pole = Pole.create!(name: "Pôle Test", slug: "pole-test", color: "#3B82F6", position: 1)
    @unit = Unit.create!(pole: pole, name: "Unité Test", unit_type: "ward_closed")
  end

  test "les listes sont des colonnes jsonb, pas du texte" do
    %w[allowed_items forbidden_items].each do |column|
      assert_equal :jsonb, UnitRegulation.columns_hash[column].type, column
    end
  end

  test "une liste enregistrée se relit comme une liste" do
    reg = UnitRegulation.create!(unit: @unit, allowed_items: ["Livres", "Photos"], forbidden_items: ["Briquet"])
    reg.reload
    assert_equal ["Livres", "Photos"], reg.allowed_items
    assert_equal ["Briquet"], reg.forbidden_items
  end

  test "sans liste, on lit une liste vide" do
    reg = UnitRegulation.create!(unit: @unit).reload
    assert_equal [], reg.allowed_items
    assert_equal [], reg.forbidden_items
  end

  test "une liste déjà encodée en texte JSON est refusée" do
    reg = UnitRegulation.new(unit: @unit, allowed_items: ["Livres"].to_json)
    assert_not reg.valid?
    assert reg.errors.added?(:allowed_items, :not_a_list)
  end

  test "les seeds donnent des listes, sans les encoder" do
    seeds = Rails.root.join("db/seeds.rb").read
    assert_no_match(/\]\.to_json/, seeds)
  end
end
