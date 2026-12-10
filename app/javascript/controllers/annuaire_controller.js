import { Controller } from "@hotwired/stimulus"
import { normalize, searchUnits, matchedNeeds, isCrisisSearch } from "lib/annuaire_search"

// Annuaire en amélioration progressive (C1) :
// - la liste est rendue par le serveur : chaque carte est un lien vers la fiche (/annuaire/:slug) ;
// - ce contrôleur ne fait que masquer ou afficher les cartes selon la recherche et les filtres ;
// - une carte charge la fiche dans le panneau (Turbo Frame « unit-panel », data-turbo-action="advance") :
//   l'adresse devient celle de l'unité, et Précédent referme le panneau.
// Sans JavaScript, les cartes mènent simplement à la page de l'unité.
export default class extends Controller {
  static targets = ["main", "card", "panel", "overlay", "count", "searchInput", "typeSelect",
                    "emergency", "empty"]
  static values  = { units: Array }

  connect() {
    this.listPath = window.location.pathname
    // Page restorée par Turbo (bouton Précédent) : elle peut contenir le panneau ouvert
    this.hidePanel()
    this.syncFromPage()
    this._handleKeydown = (event) => {
      if (event.key === "Escape" && !this.panelTarget.hidden) this.closePanel()
    }
    // Retour depuis l'historique : le navigateur a pu remettre les filtres, relire la page
    this._handlePageShow = () => this.syncFromPage()
    document.addEventListener("keydown", this._handleKeydown)
    window.addEventListener("pageshow", this._handlePageShow)
  }

  disconnect() {
    document.removeEventListener("keydown", this._handleKeydown)
    window.removeEventListener("pageshow", this._handlePageShow)
  }

  // L'adresse fait foi (R8) : /annuaire?q=ado&pole=pleiades&type=cmp.
  // Après un retour arrière, Turbo ou le navigateur restaurent un écran qui ne correspond pas
  // toujours à l'adresse (champ parfois vide alors que l'adresse garde ?q=) : on remet le champ,
  // la pastille et le type d'après l'adresse, puis on affiche la liste.
  syncFromPage() {
    if (window.location.pathname === this.listPath) {
      const params = new URLSearchParams(window.location.search)
      this.searchInputTarget.value = params.get("q") ?? ""
      this.typeSelectTarget.value  = params.get("type") ?? ""
      this.markActiveChip(params.get("pole") ?? "")
    }
    const activeChip = this.element.querySelector(".annuaire-chip--active")
    this.activePole  = activeChip?.dataset.pole ?? ""
    this.activeType  = this.typeSelectTarget.value
    this.searchQuery = normalize(this.searchInputTarget.value)
    this.render()
  }

  // Une seule pastille active (celle du pôle, ou « Tous » pour ""), avec son état annoncé (A7)
  markActiveChip(pole) {
    const chips = [...this.element.querySelectorAll(".annuaire-chip")]
    const target = chips.find(c => c.dataset.pole === pole) ?? chips.find(c => c.dataset.pole === "")
    chips.forEach(c => {
      const active = c === target
      c.classList.toggle("annuaire-chip--active", active)
      c.setAttribute("aria-pressed", String(active))
    })
  }

  // ── Filtres ─────────────────────────────────────────

  filterPole(event) {
    this.activePole = event.currentTarget.dataset.pole
    this.markActiveChip(this.activePole)
    this.render()
  }

  filterType(event) {
    this.activeType = event.currentTarget.value
    this.render()
  }

  // Pastille de besoin : remplit le champ avec le libellé et lance la recherche
  searchNeed(event) {
    this.searchInputTarget.value = event.currentTarget.dataset.need
    this.searchQuery = normalize(this.searchInputTarget.value)
    this.render()
  }

  filterSearch(event) {
    this.searchQuery = normalize(event.currentTarget.value)
    this.render()
  }

  render() {
    const units = this.filteredUnits()
    const shown = new Map(units.map(u => [String(u.id), u]))

    this.cardTargets.forEach(card => {
      const unit = shown.get(card.dataset.unitId)
      card.hidden = !unit
      // « Proposé pour : … » : le besoin qui a fait trouver l'unité
      const reason = card.querySelector(".annuaire-card__reason")
      const needs = unit ? matchedNeeds(unit, this.searchQuery).map(n => n.label) : []
      reason.textContent = needs.length ? `Proposé pour : ${needs.join(", ")}` : ""
      reason.hidden = needs.length === 0
    })

    this.renderEmergency(units)
    this.emptyTarget.hidden = units.length > 0
    const n = units.length
    this.countTarget.textContent = n === 0 ? "Aucune unité trouvée" : `${n} unité${n > 1 ? "s" : ""}`
    this.writeUrl()
  }

  // R8 : la recherche et les filtres dans l'adresse (/annuaire?q=ado&pole=pleiades),
  // pour la partager ou la retrouver après un détour. replaceState : pas d'entrée d'historique
  // à chaque lettre ; history.state est gardé, Turbo y range son identifiant de restauration.
  writeUrl() {
    if (window.location.pathname !== this.listPath) return   // panneau ouvert sur /annuaire/:slug
    const params = new URLSearchParams()
    const q = this.searchInputTarget.value.trim()
    if (q) params.set("q", q)
    if (this.activePole) params.set("pole", this.activePole)
    if (this.activeType) params.set("type", this.activeType)
    const url = params.size ? `${this.listPath}?${params}` : this.listPath
    if (url !== `${window.location.pathname}${window.location.search}`) {
      window.history.replaceState(window.history.state, "", url)
    }
  }

  filteredUnits() {
    const inFilters = this.unitsValue.filter(u =>
      (!this.activePole || u.pole_slug === this.activePole) &&
      (!this.activeType || u.type      === this.activeType))
    return searchUnits(inFilters, this.searchQuery)
  }

  // Encadré d'urgence rouge (15, 3114, urgences psy) : quand une recherche ne trouve aucune unité,
  // ou quand elle correspond à un besoin de crise (config/orientation.yml, crise: true).
  // La ligne d'urgence au-dessus du champ, elle, est permanente.
  renderEmergency(units) {
    const show = this.searchQuery !== "" &&
      (units.length === 0 || isCrisisSearch(this.unitsValue, this.searchQuery))
    this.emergencyTarget.hidden = !show
  }

  // ── Panneau ─────────────────────────────────────────

  // Clic sur une carte : on retient laquelle, pour lui rendre le focus à la fermeture
  rememberCard(event) {
    this._previousFocus = event.currentTarget
  }

  // La fiche vient d'être chargée dans le cadre Turbo : ouvrir le panneau
  openPanel() {
    this.panelTarget.hidden   = false
    this.overlayTarget.hidden = false
    this.mainTarget.inert     = true   // A6 : la tabulation reste dans le panneau
    document.body.style.overflow = "hidden"
    this.panelTarget.focus()
  }

  closePanel() {
    const wasOpen = !this.panelTarget.hidden
    this.hidePanel()
    this._previousFocus?.focus()
    // Le panneau a changé l'adresse (/annuaire/persee) : revenir à celle de la liste
    if (wasOpen && window.location.pathname !== this.listPath) window.history.back()
  }

  hidePanel() {
    this.panelTarget.hidden   = true
    this.overlayTarget.hidden = true
    this.mainTarget.inert     = false
    document.body.style.overflow = ""
  }
}
