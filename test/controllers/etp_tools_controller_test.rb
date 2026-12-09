require "test_helper"

class EtpToolsControllerTest < ActionDispatch::IntegrationTest
  setup do
    pole = Pole.create!(name: "Pôle Test", slug: "pole-test", color: "#3B82F6", position: 99)
    utep = Unit.create!(pole: pole, name: "UTEP Test", unit_type: "utep")
    @bipolar = EtpProgram.create!(unit: utep, name: "Vivre avec un trouble bipolaire",
                                  pathology: "bipolar", modality: "group",
                                  prerequisites: "Entretien préalable.")
    @anxiety = EtpProgram.create!(unit: utep, name: "Apprivoiser mon anxiété",
                                  pathology: "anxiety", modality: "individual",
                                  prerequisites: "Suivi en cours.")
  end

  # ── Espace professionnels ─────────────────────────────

  test "GET /professionnels relie les outils ETP, pas le catalogue patient" do
    get professionnels_path
    assert_select "a.hub-card--live[href=?]", etp_tools_path, text: /Outils ETP/
    assert_select "a[href=?]", etp_programs_path, count: 0
    assert_not_includes response.body, "Catalogue ETP"
  end

  test "le catalogue /etp reste accessible côté patients" do
    get patients_path
    assert_select "a.hub-card--live[href=?]", etp_programs_path
  end

  # ── Liste des outils ETP ──────────────────────────────

  test "GET /professionnels/outils-etp propose le BEP et une carte par programme" do
    get etp_tools_path
    assert_response :success
    assert_select "h1", /Outils ETP/
    assert_select "a.hub-card--live[href=?]", bep_tool_path, text: /Bilan éducatif partagé/
    assert_select "a.hub-switch-link[href=?]", professionnels_path
  end

  # C3 : tant qu'aucun programme n'a d'outil de séance, une phrase les nomme, sans cartes vides
  test "GET /professionnels/outils-etp nomme les programmes dont les outils sont en préparation" do
    get etp_tools_path
    assert_select "a[href=?]", etp_program_tools_path(@bipolar), 0
    assert_select ".hub-card--soon", 0
    assert_select ".etp-tools-pending", /en préparation/ do
      assert_select "li", text: /Vivre avec un trouble bipolaire/
    end
    assert_select ".etp-tools-pending a[href=?]", projet_path(anchor: "prochaines-etapes")
  end

  # ── Outils d'un programme ─────────────────────────────

  test "GET /professionnels/outils-etp/programmes/:id annonce les outils à venir" do
    get etp_program_tools_path(@bipolar)
    assert_response :success
    assert_select "h1", /Vivre avec un trouble bipolaire/
    assert_select ".hub-card--soon", 0
    assert_select "p", /en préparation/
    # Le BEP est commun à tous les programmes : il est sur la page Outils ETP, pas répété ici
    assert_select "a[href=?]", bep_tool_path, 0
    assert_select "a.hub-switch-link[href=?]", etp_tools_path
  end

  test "programme inconnu : 404" do
    get "/professionnels/outils-etp/programmes/inconnu"
    assert_response :not_found
  end

  # ── Bilan éducatif partagé ────────────────────────────

  test "GET /professionnels/outils-etp/bep affiche le bilan" do
    get bep_tool_path
    assert_response :success
    assert_select "h1", /Bilan éducatif partagé/
    assert_select "[data-controller=bep]"
    ["Mon histoire", "Ma situation", "Ma santé", "Mes projets", "Participation à l'ETP"].each do |legend|
      assert_select "legend", /#{legend}/
    end
    assert_select "a.hub-switch-link[href=?]", etp_tools_path
  end

  test "le BEP propose les programmes du site" do
    get bep_tool_path
    assert_select "input[type=checkbox][value=?]", @bipolar.name
    assert_select "input[type=checkbox][value=?]", @anxiety.name
  end

  test "le BEP n'envoie rien au serveur et le dit" do
    get bep_tool_path
    assert_includes response.body, "Rien n'est enregistré"
    # Les champs n'ont pas d'attribut name : même un envoi accidentel du formulaire ne transmettrait rien
    assert_select "form[data-controller=bep] textarea[name], form[data-controller=bep] input[type=text][name]", 0
    assert_select "form[data-controller=bep][action]", 0
  end

  test "le BEP ne cite aucun établissement réel" do
    get bep_tool_path
    assert_no_match(/Perrens|UTEP —/, response.body)
  end

  # Poste de soins partagé : ni Turbo ni le navigateur ne doivent réafficher
  # la saisie précédente quand on revient sur la page (Précédent).
  test "le BEP n'est pas restauré au retour sur la page" do
    get bep_tool_path
    assert_select "meta[name=turbo-cache-control][content=no-cache]"
    assert_select "form[data-controller=bep][autocomplete=off]"
  end
end
