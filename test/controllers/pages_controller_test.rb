require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @pole = Pole.create!(name: "Pôle Test", slug: "pole-test", color: "#3B82F6", position: 99)
    @unit = Unit.create!(pole: @pole, name: "CMP Rouen", unit_type: "cmp",
                         phone: "04 00 00 00 00", email: "cmp@test.fr")
    @sector = Sector.create!(unit: @unit, postal_code: "76100", city: "Rouen")
  end

  # ── Accueil ───────────────────────────────────────────

  # T1 : l'image d'accueil pesait 793 Ko (64 % de la page), en fond CSS découvert tard,
  # et le même fichier partait sur téléphone
  test "GET / sert l'image d'accueil en AVIF et WebP, à la bonne taille, chargée en priorité" do
    get root_path
    assert_select ".hero picture" do
      assert_select "source[type='image/avif'][srcset*='640w'][srcset*='1280w'][srcset*='1920w'][sizes='100vw']"
      assert_select "source[type='image/webp'][srcset*='640w'][srcset*='1280w'][srcset*='1920w'][sizes='100vw']"
      assert_select "img.hero-img[fetchpriority=high][alt=?]", "Vue du Centre Hospitalier Polaris"
      assert_select "img.hero-img[width][height]"
    end
    assert_no_match(/background-image: url\('[^']*hero-hospital/, response.body)
  end

  test "les variantes de l'image d'accueil sont légères" do
    images = Rails.root.join("app/assets/images")
    %w[640 1280 1920].each do |w|
      assert_operator images.join("hero-hospital-#{w}.avif").size, :<, 150_000
      # WebP : seulement pour les navigateurs sans AVIF
      assert_operator images.join("hero-hospital-#{w}.webp").size, :<, 300_000
    end
    assert_operator images.join("hero-hospital-1280.jpg").size, :<, 200_000
  end

  test "GET / calcule les lits et les places ambulatoires depuis la base" do
    Unit.create!(pole: @pole, name: "Unité Test", unit_type: "ward_open", capacity: 21)
    Unit.create!(pole: @pole, name: "HDJ Test", unit_type: "hdj", capacity: 40)
    Unit.create!(pole: @pole, name: "CATTP Test", unit_type: "cattp", capacity: 12)
    get root_path
    assert_select ".stat-num", "21"
    assert_select ".stat-num", "52"
  end

  test "GET / affiche le nombre d'unités au lieu d'un effectif écrit en dur" do
    get root_path
    assert_select ".stat-label", "Unités de soins"
    assert_select ".stat-num", Unit.count.to_s
    assert_select ".stat-num", text: "650", count: 0
  end

  test "GET / place chaque libellé avant son chiffre dans la liste des chiffres clés" do
    get root_path
    assert_select ".stat-item" do |items|
      items.each { |item| assert_equal "dt", item.element_children.first.name }
    end
  end

  test "GET / enchaîne les niveaux de titres sans en sauter" do
    get root_path
    levels = css_select("h1, h2, h3, h4, h5, h6").map { |h| h.name[1].to_i }
    levels.each_cons(2) do |previous, current|
      assert_operator current, :<=, previous + 1, "saut de titre h#{previous} → h#{current}"
    end
  end

  # ── Hôpital ───────────────────────────────────────────

  test "GET /hopital présente la pédopsychiatrie sans coquille" do
    get hopital_path
    assert_includes response.body, "à la pédopsychiatrie"
    assert_not_includes response.body, "adulte, pédopsychiatrique"
  end

  # C9 : le bloc de droite des onglets ne contenait qu'une icône et deux mots (« image manquante ») :
  # il porte maintenant un chiffre clé, tiré de la base quand c'est possible
  test "GET /hopital donne un chiffre clé dans chaque onglet de l'offre de soins" do
    Unit.create!(pole: @pole, name: "CMP Elbeuf", unit_type: "cmp")
    Unit.create!(pole: @pole, name: "HDJ Test", unit_type: "hdj")
    EtpProgram.create!(unit: @unit, name: "Programme Test", pathology: "bipolar", modality: "group")
    get hopital_path
    assert_select ".tab-panel", 5
    assert_select ".tab-panel .tab-figure", 5
    assert_select ".tab-visual", 0
    assert_select "#h-tab-soins .tab-figure-number", "2"   # les CMP, pas toutes les unités
    assert_select "#h-tab-etp .tab-figure-number", EtpProgram.count.to_s
    assert_select "#h-tab-urgences .tab-figure-number", "24 h/24"
    assert_select "#h-tab-patients .tab-figure-number", Orientation.needs.size.to_s
    # Une information, pas une décoration : lue par les lecteurs d'écran
    assert_select ".tab-figure[aria-hidden]", 0
  end

  # Un seul intitulé pour l'espace patients, partout sur le site
  test "l'espace patients s'appelle partout « Patients & proches »" do
    [root_path, hopital_path, patients_path].each do |path|
      get path
      assert_no_match(/patients (&amp;|&|et) familles/i, response.body, path)
      assert_no_match(/Patients et proches/, response.body, path)
    end
    get root_path
    assert_select "footer a[href=?]", patients_path, text: "Patients & proches"
  end

  test "GET /hopital affiche la date des actualités en français et un lien vers le détail" do
    news = News.create!(title: "Semaine culturelle", category: "event",
                        published: true, published_at: Time.zone.local(2026, 3, 12))
    get hopital_path
    assert_includes response.body, "12 mars 2026"
    assert_includes response.body, news_path(news)
    assert_includes response.body, news_index_path
  end

  # ── Mes droits ────────────────────────────────────────

  test "GET /patients/mes-droits explique les soins sans consentement" do
    get mes_droits_path
    assert_response :success
    assert_includes response.body, "personne de confiance"
    assert_includes response.body, "juge"
  end

  test "GET /patients/mes-droits affiche le contact de la Maison des Usagers" do
    Unit.create!(pole: @pole, name: "Maison Boussole", unit_type: "users_house",
                 phone: "05 36 49 05 20", email: "usagers@test.fr")
    get mes_droits_path
    assert_includes response.body, "Maison Boussole"
    assert_includes response.body, "05 36 49 05 20"
  end

  # C2 : seul « 99999 » était suggéré ; la démonstration dessert toute une plage de codes postaux
  test "GET /patients indique les codes postaux desservis par la démonstration" do
    Sector.create!(unit: @unit, postal_code: "76500", city: "Elbeuf")
    get patients_path
    assert_select "#cmp-postal-hint", "Codes desservis dans cette démonstration : de 76100 à 76500."
    assert_select "input#postal_code[aria-describedby=cmp-postal-hint][placeholder=?]", "Ex : 76100"
  end

  test "GET /patients sans secteur en base n'affiche pas d'indication vide" do
    Sector.delete_all
    get patients_path
    assert_select "#cmp-postal-hint", 0
    assert_select "input#postal_code:not([aria-describedby])"
  end

  test "GET /patients n'a plus de carte Outil d'orientation, intégrée à l'annuaire" do
    get patients_path
    assert_not_includes response.body, "Outil d&#39;orientation"
    assert_not_includes response.body, "Outil d'orientation"
    assert_select "a.hub-card--live[href=?]", annuaire_path, text: /besoin/
  end

  test "GET /patients relie la carte Mes droits" do
    get patients_path
    assert_select "a.hub-card--live[href=?]", mes_droits_path
  end

  test "GET /patients/preparer-mon-sejour renvoie vers Mes droits" do
    get preparer_mon_sejour_path
    assert_select "a[href=?]", mes_droits_path
  end

  # ── Professionnels ────────────────────────────────────

  test "les espaces patients et professionnels ramènent à l'accueil" do
    [patients_path, professionnels_path].each do |path|
      get path
      assert_select "a.hub-switch-link[href=?]", root_path, text: "← Retour à l'accueil"
    end
  end

  # C3 : plus de cartes « À venir » (impression d'inachevé) ; la suite est annoncée sur la page projet
  test "aucune page ne montre de carte À venir" do
    [patients_path, professionnels_path, scales_path, etp_tools_path].each do |path|
      get path
      assert_select ".hub-card--soon", 0, path
      assert_select ".hub-badge", 0, path
    end
  end

  test "GET /professionnels n'a plus de carte Adresser un patient, intégrée à l'annuaire" do
    get professionnels_path
    assert_not_includes response.body, "Adresser un patient"
    assert_select "a.hub-card--live[href=?]", annuaire_path, text: /besoin/
  end

  test "le plan n'a pas de carte dans les espaces : il est dans la navbar" do
    [patients_path, professionnels_path].each do |path|
      get path
      assert_select ".hub-card[href=?]", carte_path, 0, "carte Plan sur #{path}"
    end
  end

  # ── Plan ──────────────────────────────────────────────

  test "GET /carte donne une étiquette visible au champ de recherche" do
    get carte_path
    assert_select "label[for=carte-search]", /Rechercher sur le plan/
  end

  # ── Préparer mon séjour ───────────────────────────────

  test "GET /patients/preparer-mon-sejour regroupe les unités d'hospitalisation par parking" do
    p1 = "Parking P1 — accès par l'entrée principale"
    Unit.create!(pole: @pole, name: "Unité Véga", unit_type: "ward_open", parking_info: p1, pmr_accessible: true)
    Unit.create!(pole: @pole, name: "Unité Persée", unit_type: "ward_closed", parking_info: p1, pmr_accessible: true)
    Unit.create!(pole: @pole, name: "Unité Rigel", unit_type: "ward_closed",
                 parking_info: "Parking P2 — accès par l'entrée sud", pmr_accessible: true)
    get preparer_mon_sejour_path
    assert_response :success
    assert_select ".sejour-parking", 2
    assert_select ".sejour-parking", text: /Parking P1.*Unité Persée.*Unité Véga/m
    assert_select ".sejour-parking", text: /Parking P2.*Accès par l'entrée sud.*Unité Rigel/m
    assert_select "table.sejour-table", 0
  end

  test "GET /patients/preparer-mon-sejour indique une seule fois que tout est accessible PMR" do
    Unit.create!(pole: @pole, name: "Unité Véga", unit_type: "ward_open", pmr_accessible: true,
                 parking_info: "Parking P1 — accès par l'entrée principale")
    get preparer_mon_sejour_path
    assert_select ".sejour-pmr", /Toutes les unités d'hospitalisation sont accessibles/
  end

  test "GET /patients/preparer-mon-sejour signale une unité non accessible PMR" do
    Unit.create!(pole: @pole, name: "Unité Véga", unit_type: "ward_open", pmr_accessible: false,
                 parking_info: "Parking P1 — accès par l'entrée principale")
    get preparer_mon_sejour_path
    assert_select ".sejour-pmr", 0
    assert_select ".sejour-parking li", /Unité Véga.*non accessible PMR/m
  end

  test "GET /patients/preparer-mon-sejour n'affiche pas les unités sans hospitalisation" do
    get preparer_mon_sejour_path
    assert_not_includes response.body, "CMP Rouen"
  end

  test "GET /patients/preparer-mon-sejour décrit l'arrivée par les urgences psy" do
    Unit.create!(pole: @pole, name: "Urgences Psy Polaris", slug: "urgences-psy-polaris",
                 unit_type: "crisis_unit", phone: "05 36 49 05 12")
    get preparer_mon_sejour_path
    assert_includes response.body, "Urgences Psy Polaris"
    assert_includes response.body, "05 36 49 05 12"
  end

  test "GET /patients/preparer-mon-sejour présente l'admission en logigramme : deux entrées puis trois étapes communes" do
    get preparer_mon_sejour_path
    assert_select ".sejour-flow-entry", 2
    assert_select ".sejour-flow-entry h3", /hospitalisation est programmée/
    assert_select ".sejour-flow-entry h3", /urgences psychiatriques/
    assert_select "ol.sejour-flow-steps > li", 3
    assert_select "ol.sejour-flow-steps > li:first-child", /Accueil dans l'unité/
    assert_select "ol.sejour-flow-steps > li:last-child", /Rencontre avec le psychiatre/
  end

  test "GET /patients/preparer-mon-sejour présente les affaires à apporter en check-lists illustrées" do
    get preparer_mon_sejour_path
    assert_select "ul.sejour-checklist", 2
    assert_select "ul.sejour-checklist > li", 10
    assert_select "ul.sejour-checklist > li" do |items|
      items.each { |li| assert_select li, "i.icon[aria-hidden=true] svg", 1 }
    end
    assert_select "ul.sejour-checklist > li.sejour-checklist-avoid", /objets de valeur/
  end

  test "GET /patients/preparer-mon-sejour renvoie vers l'annuaire et le plan" do
    get preparer_mon_sejour_path
    assert_includes response.body, annuaire_path
    assert_includes response.body, carte_path
  end

  test "GET /patients relie la carte Préparer mon séjour" do
    get patients_path
    assert_includes response.body, preparer_mon_sejour_path
  end

  # ── Annuaire ──────────────────────────────────────────

  test "GET /annuaire répond 200" do
    get annuaire_path
    assert_response :success
  end

  test "GET /annuaire inclut les unités dans le JSON embarqué" do
    get annuaire_path
    assert_includes response.body, "CMP Rouen"
    assert_includes response.body, "data-annuaire-units-value"
  end

  # C1 : la liste est rendue par le serveur ; chaque carte est un vrai lien vers la fiche,
  # chargée dans le panneau (Turbo Frame) quand le JavaScript est là, en page entière sinon
  test "GET /annuaire rend chaque unité comme un lien vers sa fiche" do
    get annuaire_path
    assert_select "a.annuaire-card[href=?][data-turbo-frame=unit-panel][data-unit-id=?]",
                  unit_path(@unit), @unit.id.to_s do
      assert_select ".annuaire-card__name", "CMP Rouen"
      assert_select ".annuaire-card__type", "Centre Médico-Psychologique"
    end
  end

  # R8 : la recherche et les filtres sont dans l'adresse ; la page les affiche déjà au chargement
  test "GET /annuaire?q=…&pole=…&type=… préremplit la recherche et les filtres" do
    get annuaire_path(q: "ado", pole: "pole-test", type: "cmp")
    assert_select "input#annuaire-search[value=?]", "ado"
    assert_select ".annuaire-chip.annuaire-chip--active[data-pole=?][aria-pressed=true]", "pole-test"
    assert_select ".annuaire-chip[data-pole=''][aria-pressed=false]"
    assert_select "select.annuaire-type-select option[value=cmp][selected]"
  end

  test "GET /annuaire sans paramètre : tous les pôles, aucun type" do
    get annuaire_path
    assert_select ".annuaire-chip--active[data-pole=''][aria-pressed=true]"
    assert_select "select.annuaire-type-select option[selected]", 0
  end

  test "GET /annuaire prépare le panneau : un cadre Turbo qui met à jour l'adresse" do
    get annuaire_path
    assert_select "[data-annuaire-target=panel][role=dialog][hidden]" do
      assert_select "turbo-frame#unit-panel[data-turbo-action=advance]"
    end
  end

  test "GET /annuaire embarque les mots-clés de besoin de chaque unité" do
    Unit.create!(pole: @pole, name: "Unité Aube", slug: "unite-aube", unit_type: "perinatal")
    get annuaire_path
    assert_includes response.body, "maman"
    assert_includes response.body, "Périnatalité"
  end

  test "GET /annuaire explique la recherche par nom ou par besoin, sans exemple dans le champ" do
    get annuaire_path
    assert_select ".hub-hero p", /besoin/
    assert_select "label[for=annuaire-search]", /Rechercher une unité/
    assert_select "input#annuaire-search[aria-describedby=annuaire-search-help]:not([placeholder])"
    assert_select "#annuaire-search-help", /bipolaire/
  end

  # Une ligne d'urgence sobre, toujours visible, au-dessus du champ : jamais sans numéro
  test "GET /annuaire affiche en permanence une ligne d'urgence au-dessus de la recherche" do
    get annuaire_path
    assert_select ".annuaire-urgence-line:not([hidden])" do
      %w[15 112 3114].each { |number| assert_select "a[href=?]", "tel:#{number}" }
    end
    assert_select ".annuaire-urgence-line[role]", 0
    assert_operator response.body.index("annuaire-urgence-line"), :<, response.body.index("annuaire-search-input")
  end

  # L'encadré rouge est réservé aux recherches sans résultat (le script le montre) :
  # pas de role="alert", qui le ferait annoncer en priorité à chaque frappe
  test "GET /annuaire prépare l'encadré d'urgence des recherches sans résultat, sans alerte" do
    get annuaire_path
    assert_select "[data-annuaire-target=emergency][hidden]", /3114/
    assert_select "[data-annuaire-target=emergency][role=alert]", 0
    assert_select "[data-annuaire-emergency-value]", count: 0
  end

  # R6 (piste 3) : les besoins en pastilles, pour apprendre le vocabulaire et chercher sans taper
  test "GET /annuaire propose chaque besoin en pastille cliquable" do
    get annuaire_path
    assert_select ".annuaire-needs[aria-label=?]", "Chercher par besoin" do
      assert_select "button[type=button][data-action=?]", "click->annuaire#searchNeed",
                    Orientation.needs.size
      assert_select "button[data-need=?]", "Troubles bipolaires", "Troubles bipolaires"
    end
  end

  # R6 : quand rien ne correspond, des suites concrètes plutôt qu'une phrase seule
  test "GET /annuaire prépare un état vide avec des suites" do
    get annuaire_path
    assert_select "[data-annuaire-target=empty][hidden]" do
      assert_select "a[href=?]", "tel:0536490000"
      assert_select "a[href=?]", patients_path(anchor: "trouver-mon-cmp")
      assert_select "a[href=?]", preparer_mon_sejour_path
    end
  end

  test "GET /patients donne une ancre au bloc Trouver mon CMP" do
    get patients_path
    assert_select "#trouver-mon-cmp", 1
  end

  # ── Trouver mon CMP ───────────────────────────────────

  test "GET /patients/trouver-mon-cmp avec code postal valide retourne le CMP" do
    get trouver_mon_cmp_path, params: { postal_code: "76100" }
    assert_response :success
    assert_includes response.body, "CMP Rouen"
  end

  test "GET /patients/trouver-mon-cmp avec code postal inconnu affiche message non trouvé" do
    get trouver_mon_cmp_path, params: { postal_code: "99999" }
    assert_response :success
    assert_includes response.body, "Aucun CMP"
  end

  test "GET /patients/trouver-mon-cmp avec format invalide affiche message erreur" do
    get trouver_mon_cmp_path, params: { postal_code: "abc" }
    assert_response :success
    assert_includes response.body, "code postal valide"
  end

  test "GET /patients/trouver-mon-cmp sans paramètre affiche message erreur" do
    get trouver_mon_cmp_path, params: { postal_code: "" }
    assert_response :success
    assert_includes response.body, "code postal valide"
  end

  test "GET /patients/trouver-mon-cmp ne retourne pas une unité non-CMP" do
    ward = Unit.create!(pole: @pole, name: "UH Orion 1", unit_type: "ward_open")
    Sector.create!(unit: ward, postal_code: "76100", city: "Rouen")

    get trouver_mon_cmp_path, params: { postal_code: "76100" }
    assert_response :success
    assert_not_includes response.body, "UH Orion 1"
  end

  test "GET /patients/trouver-mon-cmp filtre par public" do
    @unit.update!(audience: "adult")
    child_cmp = Unit.create!(pole: @pole, name: "CMP Enfants Rouen", unit_type: "cmp", audience: "child")
    Sector.create!(unit: child_cmp, postal_code: "76100", city: "Rouen")

    get trouver_mon_cmp_path, params: { postal_code: "76100", audience: "child" }
    assert_response :success
    assert_includes response.body, "CMP Enfants Rouen"
    assert_includes response.body, "Enfants (0–11 ans)"
    assert_not_includes response.body, "CMP Rouen<"
  end

  test "GET /patients/trouver-mon-cmp sans CMP pour ce public affiche message non trouvé" do
    @unit.update!(audience: "adult")

    get trouver_mon_cmp_path, params: { postal_code: "76100", audience: "teen" }
    assert_response :success
    assert_includes response.body, "Aucun CMP"
  end
end
