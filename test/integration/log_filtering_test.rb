require "test_helper"

# Le code postal tapé dans « Trouver mon CMP » n'apparaît pas en clair dans les logs de l'application
class LogFilteringTest < ActionDispatch::IntegrationTest
  test "le code postal est masqué dans les paramètres et dans l'adresse journalisés" do
    filter = ActiveSupport::ParameterFilter.new(Rails.application.config.filter_parameters)
    assert_equal "[FILTERED]", filter.filter("postal_code" => "99999")["postal_code"]

    get trouver_mon_cmp_path(postal_code: "99999", audience: "adult")
    assert_includes request.filtered_path, "postal_code=[FILTERED]"
  end
end
