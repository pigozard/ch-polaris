require "test_helper"

# Relecture métier du contenu des seeds
class SeedsContentTest < ActiveSupport::TestCase
  SEEDS = Rails.root.join("db/seeds.rb").read

  test "aucun critère d'accès inventé dans les précisions des programmes ETP" do
    SEEDS.scan(/prerequisites: "([^"]*)"/).flatten.each do |text|
      assert_no_match(/stabilis|psychologue|sevrage/i, text)
    end
  end

  test "le programme d'addictologie demande un suivi en addictologie, sans imposer de structure" do
    assert_includes SEEDS, 'prerequisites: "Suivi en addictologie en cours."'
  end

  test "chaque programme ETP a des objectifs et des ateliers" do
    assert_equal 5, SEEDS.scan(/objectives: \[/).size
    assert_equal 5, SEEDS.scan(/workshops: \[/).size
  end

  # Les dates des actualités sont relatives (Date.today - n) : une année dans l'adresse
  # finit toujours par contredire la date affichée.
  test "aucune adresse d'actualité ne contient d'année" do
    SEEDS.scan(/slug: "([^"]*)"/).flatten.each do |slug|
      assert_no_match(/20\d\d/, slug)
    end
  end

  # Publiée quelques jours après le 10 octobre, l'actualité ne peut pas l'annoncer au présent
  test "la Journée mondiale de la santé mentale est racontée au passé" do
    assert_no_match(/le CH Polaris organise une journée portes ouvertes/, SEEDS)
  end
end
