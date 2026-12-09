require "test_helper"

class ToolsControllerTest < ActionDispatch::IntegrationTest
  # ── Liste des outils ──────────────────────────────────

  test "GET /patients/outils liste la cohérence cardiaque" do
    get tools_path
    assert_response :success
    assert_select "h1", "Outils"
    assert_select "a.hub-card--live[href=?]", cardiac_coherence_tool_path
  end

  # Tant qu'il n'y a qu'un outil, la carte y mène directement (pas de page intermédiaire)
  test "GET /patients relie directement la cohérence cardiaque" do
    get patients_path
    assert_select "a.hub-card--live[href=?]", cardiac_coherence_tool_path, text: /Cohérence cardiaque/
    assert_select "a[href=?]", tools_path, 0
    assert_not_includes response.body, "Outils bien-être"
  end

  # ── Cohérence cardiaque ───────────────────────────────

  test "GET /patients/outils/coherence-cardiaque affiche l'exercice avec Clara" do
    get cardiac_coherence_tool_path
    assert_response :success
    assert_select "h1", /Cohérence cardiaque/
    assert_select "h2", "Respirez avec Clara"
    assert_select "[data-controller=breathing]"
  end

  test "GET /patients/outils/coherence-cardiaque propose 3, 5 et 10 minutes" do
    get cardiac_coherence_tool_path
    %w[3 5 10].each do |minutes|
      assert_select "input[type=radio][value=?]", minutes
    end
  end

  test "GET /patients/outils/coherence-cardiaque précise que ce n'est pas un soin" do
    get cardiac_coherence_tool_path
    assert_includes response.body, "Outil de bien-être, pas un soin"
    assert_includes response.body, "3114"
  end

  test "GET /patients/outils/coherence-cardiaque ramène à l'espace patients" do
    get cardiac_coherence_tool_path
    assert_select "a.hub-switch-link[href=?]", patients_path
  end

  # La barre d'espace ne lance la séance que si l'exercice est à l'écran : on le dit
  test "GET /patients/outils/coherence-cardiaque indique le raccourci clavier" do
    get cardiac_coherence_tool_path
    assert_select ".breath-actions .breath-hint", /barre d'espace/i
  end

  # C11 : l'exercice se pratique les yeux fermés : repère sonore et vibration, désactivés par défaut
  test "GET /patients/outils/coherence-cardiaque propose un repère sonore désactivé par défaut" do
    get cardiac_coherence_tool_path
    assert_select ".breath-actions button.breath-cue[type=button][aria-pressed=false]", /Son et vibration/ do |button|
      assert_equal "breathing#toggleCue", button.first["data-action"]
      assert_equal "cue", button.first["data-breathing-target"]
    end
  end
end
