require "test_helper"

class UnitTest < ActiveSupport::TestCase
  setup do
    @pole = Pole.create!(name: "Pôle Test", slug: "pole-test", color: "#3B82F6", position: 99)
    @unit = Unit.create!(
      pole: @pole, name: "CMP Test", unit_type: "cmp",
      phone: "04 00 00 00 00", email: "cmp@test.fr", pmr_accessible: true
    )
  end

  test "type_label retourne la traduction française" do
    assert_equal "Centre Médico-Psychologique", Unit.type_label("cmp")
    assert_equal "Hôpital de jour", Unit.type_label("hdj")
    assert_equal "Hospitalisation ouverte", Unit.type_label("ward_open")
    assert_equal "Hospitalisation fermée", Unit.type_label("ward_closed")
  end

  test "type_label retourne le type brut si inconnu" do
    assert_equal "unknown_type", Unit.type_label("unknown_type")
  end

  # Le navigateur ne reçoit que ce qui sert à la recherche : la liste et la fiche sont
  # rendues par le serveur (C1). Avant : horaires, secteurs et règlement, ~41 Ko (T7).
  test "to_annuaire_json ne contient que les données de recherche" do
    json = @unit.to_annuaire_json(@pole)

    assert_equal %i[id name type type_label pole_slug needs], json.keys
    assert_equal @unit.id,                      json[:id]
    assert_equal "CMP Test",                    json[:name]
    assert_equal "cmp",                         json[:type]
    assert_equal "Centre Médico-Psychologique", json[:type_label]
    assert_equal "pole-test",                   json[:pole_slug]
  end
end
