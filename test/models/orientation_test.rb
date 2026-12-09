require "test_helper"

class OrientationTest < ActiveSupport::TestCase
  test "chaque unité citée dans config/orientation.yml existe dans les seeds" do
    seeds = Rails.root.join("db/seeds.rb").read
    Orientation.needs.flat_map { |need| need["unites"] }.uniq.each do |slug|
      assert_includes seeds, %(slug: "#{slug}"), "unité inconnue dans orientation.yml : #{slug}"
    end
  end

  test "chaque besoin a un libellé, des mots-clés et des unités" do
    Orientation.needs.each do |need|
      assert need["libelle"].present?, "besoin sans libellé : #{need.inspect}"
      assert need["mots"].present?, "besoin sans mots-clés : #{need['libelle']}"
      assert need["unites"].present?, "besoin sans unité : #{need['libelle']}"
    end
  end

  test "needs_for renvoie les besoins d'une unité avec leurs mots-clés" do
    unit = Unit.new(slug: "centre-expert-capella")
    bipolar = Orientation.needs_for(unit).find { |n| n[:label] == "Troubles bipolaires" }
    assert bipolar
    assert_includes bipolar[:keywords], "bipolaire"
  end

  test "needs_for renvoie une liste vide pour une unité non référencée" do
    assert_empty Orientation.needs_for(Unit.new(slug: "unite-inconnue"))
  end

  # R5 : une unité sans besoin n'apparaît que si l'on tape son nom ou son type
  test "chaque unité des seeds est reliée à au moins un besoin" do
    seeds = Rails.root.join("db/seeds.rb").read
    linked = Orientation.needs.flat_map { |need| need["unites"] }.uniq
    seeds.scan(/slug: "([^"]+)",\s*\n\s*unit_type:/).flatten.each do |slug|
      assert_includes linked, slug, "unité sans besoin : #{slug}"
    end
  end

  # R4 : « mon père est alcoolique » renvoyait vers la périnatalité
  test "père, papa et mère ne mènent plus à la périnatalité" do
    perinatal = Orientation.needs.find { |need| need["libelle"] == "Périnatalité" }
    assert_empty perinatal["mots"] & %w[pere papa mere]
  end

  # R3 : familles de besoins absentes, testées dans le rapport du 9 décembre 2026
  test "les besoins courants ont des mots-clés" do
    keywords = Orientation.needs.flat_map { |need| need["mots"] }
    %w[anxiete angoisse stress panique suicide idees\ noires mourir anorexie boulimie tca
       insomnie sommeil burn\ out toc phobie deuil viol ptsd voix cocaine tabac ecrans
       tdah hyperactif alzheimer memoire psychologue psychiatre consultation].each do |word|
      assert_includes keywords, word, "mot-clé manquant : #{word}"
    end
  end

  # U4 : le besoin « crise » déclenche l'encadré d'urgence rouge, même avec des résultats
  test "un besoin de crise oriente vers les urgences et est signalé comme tel" do
    crisis = Orientation.needs.select { |need| need["crise"] }
    assert_equal 1, crisis.size
    assert_includes crisis.first["mots"], "suicide"
    assert_includes crisis.first["unites"], "urgences-psy-polaris"
    need = Orientation.needs_for(Unit.new(slug: "urgences-psy-polaris")).find { |n| n[:crisis] }
    assert need, "needs_for doit transmettre crisis: true"
  end
end
