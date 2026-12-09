require "test_helper"

class ScalesControllerTest < ActionDispatch::IntegrationTest
  # ── Espace professionnels ─────────────────────────────

  test "GET /professionnels relie les échelles cliniques" do
    get professionnels_path
    assert_select "a.hub-card--live[href=?]", scales_path, text: /Échelles cliniques/
  end

  # ── Liste des échelles ────────────────────────────────

  test "GET /professionnels/echelles propose la CIWA-Ar" do
    get scales_path
    assert_response :success
    assert_select "h1", /Échelles/
    assert_select "a.hub-card--live[href=?]", ciwa_ar_scale_path, text: /CIWA-Ar/
    assert_select "a.hub-switch-link[href=?]", professionnels_path
  end

  # ── CIWA-Ar ───────────────────────────────────────────

  test "GET /professionnels/echelles/ciwa-ar affiche les 10 items" do
    get ciwa_ar_scale_path
    assert_response :success
    assert_select "h1", /CIWA-Ar/
    assert_select "[data-controller=scale]"
    assert_select "fieldset[data-scale-item]", 10
    ["Nausées et vomissements", "Tremblements", "Orientation"].each do |title|
      assert_select "fieldset[data-scale-item] legend", /#{title}/
    end
    assert_select "a.hub-switch-link[href=?]", scales_path
  end

  test "la CIWA-Ar est notée sur 67 : 9 items de 0 à 7, l'orientation de 0 à 4" do
    get ciwa_ar_scale_path
    radios = css_select("fieldset[data-scale-item] input[type=radio]")
    assert_equal (9 * 8) + 5, radios.size
    assert_equal 67, CiwaAr::MAX_SCORE
    assert_select "[data-scale-max-value=?]", "67"
  end

  test "la CIWA-Ar cite sa source et ses droits" do
    get ciwa_ar_scale_path
    assert_includes response.body, "Sullivan JT"
    assert_includes response.body, "1989;84(11):1353-1357"
    assert_includes response.body, "not copyrighted"
    assert_includes response.body, "Traduction française"
  end

  test "la CIWA-Ar n'envoie rien au serveur et le dit" do
    get ciwa_ar_scale_path
    assert_includes response.body, "Rien n'est enregistré"
    assert_select "form[data-controller=scale][action]", 0
    assert_select "form[data-controller=scale] input[type=text][name]", 0
  end

  # Sans autocomplete="off", le navigateur restaure les boutons cochés au retour
  # (Précédent, rechargement) : la cotation d'un patient réapparaît et le score affiché est faux.
  test "le navigateur ne restaure pas la cotation de la CIWA-Ar" do
    get ciwa_ar_scale_path
    assert_select "form[data-controller=scale][autocomplete=off]"
  end

  # Sans cette balise, Turbo garde une copie de la page et la réaffiche au retour
  # (Précédent) : la saisie du soignant précédent réapparaît sur un poste partagé.
  test "la CIWA-Ar est exclue du cache de Turbo" do
    get ciwa_ar_scale_path
    assert_select "meta[name=turbo-cache-control][content=no-cache]"
  end

  test "les seuils d'interprétation couvrent tout le score" do
    assert_equal 0, CiwaAr::BANDS.first[:min]
    assert_equal 67, CiwaAr::BANDS.last[:max]
    CiwaAr::BANDS.each_cons(2) { |a, b| assert_equal a[:max] + 1, b[:min] }
  end
end
