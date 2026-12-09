require "test_helper"
require "capybara/selenium/driver_specializations/chrome_driver"

# Capybara 3.40 vide les données de Chrome entre deux tests avec Storage.clearDataForOrigin(origin: "*"),
# que Chrome 158 refuse (« * is not a valid URL ») : chaque test échouait au nettoyage.
# On vide alors les cookies autrement. Le site ne stocke rien d'autre dans le navigateur.
# À retirer quand Capybara corrigera ce point.
module ChromeResetWithoutWildcardOrigin
  def reset!
    super
  rescue Selenium::WebDriver::Error::InvalidArgumentError
    execute_cdp("Network.clearBrowserCookies")
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeResetWithoutWildcardOrigin)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :chrome, screen_size: [1400, 1400]
end
