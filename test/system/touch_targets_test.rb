require "application_system_test_case"

# U1 : les numéros d'urgence se touchent du doigt : au moins 44 × 44 px, à toutes les largeurs.
# Chrome ne réduit pas sa fenêtre sous ~500 px : l'écran de téléphone est émulé (CDP).
class TouchTargetsTest < ApplicationSystemTestCase
  WIDTHS = { "téléphone" => 375, "grand téléphone" => 480, "tablette" => 768, "ordinateur" => 1280 }.freeze
  SELECTOR = "a[href='tel:15'], a[href='tel:112'], a[href='tel:3114']"

  setup do
    pole = Pole.create!(name: "Pôle Lyra", slug: "lyra", color: "#F97316", position: 1)
    Unit.create!(pole: pole, name: "CSAPA Lyra", unit_type: "csapa")
  end

  teardown { page.driver.browser.execute_cdp("Emulation.clearDeviceMetricsOverride") }

  def emulate(width)
    page.driver.browser.execute_cdp("Emulation.setDeviceMetricsOverride",
                                    width: width, height: 800, deviceScaleFactor: 1, mobile: width < 600)
  end

  test "chaque lien 15 / 112 / 3114 visible fait au moins 44 × 44 px" do
    WIDTHS.each do |name, width|
      emulate(width)
      [root_path, annuaire_path, patients_path].each do |path|
        visit path
        assert_equal width, evaluate_script("innerWidth"), "émulation #{name}"
        small = evaluate_script(<<~JS)
          [...document.querySelectorAll("#{SELECTOR.gsub('"', '\"')}")].filter(a => a.offsetParent)
            .map(a => { const r = a.getBoundingClientRect(); return [a.getAttribute('href'), Math.round(r.width), Math.round(r.height)] })
            .filter(([, w, h]) => w < 44 || h < 44)
        JS
        assert_empty small, "#{name} (#{width} px), #{path} : #{small.map { |h, w, ht| "#{h} #{w}×#{ht}" }.join(', ')}"
      end
    end
  end
end
