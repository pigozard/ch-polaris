require "test_helper"

# T8 : Bootstrap n'est plus importé en entier (2 000 classes, 53 Ko compressés pour 5 utilisées).
# Seuls restent sa remise à zéro (reboot), ses variables CSS et la classe visually-hidden.
class StylesheetWeightTest < ActiveSupport::TestCase
  def css = @css ||= Rails.application.assets["application.css"].to_s

  test "les composants de Bootstrap inutilisés ne sont plus dans la feuille de style" do
    %w[.btn-primary .modal .dropdown-menu .carousel .row .col-md-6 .navbar-expand-lg .card-body .d-flex .mt-3 .table-striped].each do |klass|
      assert_no_match(/#{Regexp.escape(klass)}\b/, css, "#{klass} encore livré")
    end
  end

  test "ce dont le site a besoin est toujours là" do
    assert_match(/\.visually-hidden\b/, css)
    assert_match(/--bs-body-font-family/, css)        # reboot et variables CSS
    assert_match(/box-sizing:\s*border-box/, css)
  end

  test "la feuille principale est légère" do
    gzipped = ActiveSupport::Gzip.compress(css).bytesize
    assert_operator gzipped, :<, 15.kilobytes, "application.css : #{gzipped / 1024} Ko compressés"
  end

  test "les styles hérités du gabarit Le Wagon, inutilisés, sont retirés" do
    %w[_alert _avatar _form_legend_clear _navbar].each do |partial|
      assert_not Rails.root.join("app/assets/stylesheets/components/#{partial}.scss").exist?, partial
    end
  end
end
