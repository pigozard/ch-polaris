require "application_system_test_case"

# C11 : repère sonore et vibration de la cohérence cardiaque, dans un vrai navigateur
class BreathingTest < ApplicationSystemTestCase
  # Le choix est gardé dans localStorage, que la remise à zéro de Capybara n'efface pas ici
  # (voir application_system_test_case.rb) : chaque test repart d'un navigateur vierge
  setup do
    visit cardiac_coherence_tool_path
    execute_script("localStorage.clear()")
  end

  test "le repère s'active, reste choisi au rechargement et part à la première inspiration" do
    visit cardiac_coherence_tool_path
    cue = find("button.breath-cue")
    assert_equal "false", cue["aria-pressed"]

    cue.click
    assert_selector "button.breath-cue[aria-pressed=true]"   # « activé » est affiché par le CSS, d'après aria-pressed
    visit cardiac_coherence_tool_path
    assert_selector "button.breath-cue[aria-pressed=true]"

    # On remplace la vibration par un espion (Chrome de bureau n'a pas de vibreur)
    execute_script("window.vibrations = []; navigator.vibrate = (p) => { window.vibrations.push(p); return true }")
    click_on "Commencer"
    # 4 s de préparation (« Videz l'air »), puis la première inspiration
    assert_selector ".breath-phase", text: "Inspirez", wait: 8
    assert_equal [[60]], evaluate_script("window.vibrations")
  end

  test "désactivé, aucun repère ne part" do
    visit cardiac_coherence_tool_path
    execute_script("window.vibrations = []; navigator.vibrate = (p) => { window.vibrations.push(p); return true }")
    click_on "Commencer"
    assert_selector ".breath-phase", text: "Inspirez", wait: 8
    assert_equal [], evaluate_script("window.vibrations")
  end
end
