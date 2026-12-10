import { Controller } from "@hotwired/stimulus"
import { normalize } from "lib/annuaire_search"

// Plan de l'établissement (T6) : auparavant un script écrit dans la page, désormais un contrôleur
// comme le reste du site. La page est rendue par le serveur (légende, liste des bâtiments, gabarit
// de la fiche) ; ce contrôleur ne fait qu'éclairer des bâtiments et remplir la fiche.
//
// - un bâtiment (bouton SVG) : l'éclairer et afficher sa fiche ;
// - la recherche : garder les bâtiments dont l'unité, le type ou le pôle correspond (sans accents, B6) ;
// - la légende : filtrer par pôle (boutons aria-pressed, A7) ;
// - la liste (petit écran) : montrer le bâtiment sur le plan au lieu d'ouvrir sa fiche.
//
// La fiche est un <template> cloné et rempli avec textContent : le texte venu de la base
// n'est jamais interprété comme du HTML.
export default class extends Controller {
  static targets = ["search", "clear", "legendButton", "building", "panel", "panelEmpty", "panelContent",
                    "panelTemplate", "siblingTemplate"]
  static values  = { units: Object }   // { "zone-persee": { name, url, type_label, pole, pole_name, … } }

  connect() {
    this.smallScreen   = window.matchMedia("(max-width: 900px)")
    this.reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)")
    this.activePole    = null
  }

  // ── Bâtiments ────────────────────────────────────────

  select(event) {
    this.highlight(event.currentTarget.dataset.svgId)
  }

  // A7 : Entrée ou Espace ouvrent la fiche ; Espace ne fait plus défiler la page en même temps
  selectWithKey(event) {
    if (event.key !== "Enter" && event.key !== " ") return
    event.preventDefault()
    this.highlight(event.currentTarget.dataset.svgId)
  }

  selectSibling(event) {
    this.highlight(event.currentTarget.dataset.svgId)
  }

  // Liste des bâtiments (petit écran) : sans JavaScript, le lien mène à la fiche ; ici, on reste sur le plan
  showFromList(event) {
    event.preventDefault()
    this.highlight(event.currentTarget.dataset.svgId)
  }

  highlight(svgId) {
    this.activePole = null
    this.markLegend(null)
    this.buildingTargets.forEach(el => {
      const lit = el.dataset.svgId === svgId
      el.classList.toggle("is-lit", lit)
      el.classList.toggle("is-dimmed", !lit)
    })
    this.showPanel(svgId)
    this.scrollToPanelOnSmallScreen()
  }

  // ── Recherche ────────────────────────────────────────

  search() {
    const q = normalize(this.searchTarget.value)
    this.clearTarget.hidden = !q
    this.activePole = null
    this.markLegend(null)
    this.hidePanel()
    if (!q) return this.undim()

    const matches = []
    this.buildingTargets.forEach(el => {
      const u = this.unitsValue[el.dataset.svgId]
      const hit = !!u && [u.name, u.type_label, u.pole_name].some(text => normalize(text).includes(q))
      el.classList.toggle("is-dimmed", !hit)
      el.classList.remove("is-lit")
      if (hit) matches.push(el.dataset.svgId)
    })
    if (matches.length === 1) this.showPanel(matches[0])   // un seul bâtiment : sa fiche s'ouvre
  }

  clearSearch() {
    this.reset()
    this.searchTarget.focus()
  }

  // ── Légende : filtre par pôle ────────────────────────

  filterPole(event) {
    const pole = event.currentTarget.dataset.pole
    if (this.activePole === pole) return this.reset()   // deuxième appui : tout réafficher

    this.activePole = pole
    this.markLegend(pole)
    this.hidePanel()
    this.buildingTargets.forEach(el => {
      const unitPole = this.unitsValue[el.dataset.svgId]?.pole ?? "services"
      el.classList.toggle("is-dimmed", unitPole !== pole)
      el.classList.remove("is-lit")
    })
  }

  markLegend(pole) {
    this.legendButtonTargets.forEach(button => {
      const on = button.dataset.pole === pole
      button.classList.toggle("is-on", on)
      button.setAttribute("aria-pressed", String(on))
    })
  }

  // ── Retour à l'état initial ──────────────────────────

  reset() {
    this.activePole = null
    this.markLegend(null)
    this.searchTarget.value = ""
    this.clearTarget.hidden = true
    this.undim()
    this.hidePanel()
  }

  undim() {
    this.buildingTargets.forEach(el => el.classList.remove("is-dimmed", "is-lit"))
  }

  // ── Fiche du panneau ─────────────────────────────────

  showPanel(svgId) {
    const u = this.unitsValue[svgId]
    if (!u) return this.hidePanel()

    const card = this.panelTemplateTarget.content.cloneNode(true)
    const field = (name) => card.querySelector(`[data-field="${name}"]`)

    field("pole").textContent = u.pole_name
    field("pole").style.setProperty("--pole", u.pole_color)
    field("name").href = u.url
    field("name-text").textContent = u.name
    field("type").textContent = u.type_label + (u.cap ? ` · ${u.cap} lits/places` : "")
    field("desc").textContent = u.desc ?? ""
    this.fillLink(field("phone-row"), field("phone"), u.phone, u.phone && `tel:${u.phone.replace(/\s/g, "")}`)
    this.fillLink(field("email-row"), field("email"), u.email, u.email && `mailto:${u.email}`)
    field("pmr").textContent = u.pmr ? "Accès PMR disponible" : "Non accessible PMR"
    this.fillSiblings(field("siblings-section"), field("siblings-title"), field("siblings"), svgId, u)

    this.panelContentTarget.replaceChildren(card)
    this.panelContentTarget.hidden = false
    this.panelEmptyTarget.hidden = true
  }

  fillLink(row, link, text, href) {
    if (!text) return row.remove()
    link.textContent = text
    link.href = href
  }

  // Autres bâtiments du même pôle, pour passer de l'un à l'autre
  fillSiblings(section, title, list, svgId, unit) {
    const siblings = Object.entries(this.unitsValue).filter(([id, u]) => id !== svgId && u.pole === unit.pole)
    if (siblings.length === 0) return section.remove()

    title.textContent = `Autres bâtiments — ${unit.pole_name}`
    siblings.forEach(([id, u]) => {
      const chip = this.siblingTemplateTarget.content.firstElementChild.cloneNode(true)
      chip.dataset.svgId = id
      chip.querySelector('[data-field="name"]').textContent = u.name
      chip.querySelector('[data-field="type"]').textContent = u.type_label
      list.append(chip)
    })
  }

  hidePanel() {
    this.panelContentTarget.replaceChildren()
    this.panelContentTarget.hidden = true
    this.panelEmptyTarget.hidden = false
  }

  // Petit écran : la fiche est sous le plan, on l'amène à l'écran après un choix
  scrollToPanelOnSmallScreen() {
    if (!this.smallScreen.matches) return
    this.panelTarget.scrollIntoView({ behavior: this.reducedMotion.matches ? "auto" : "smooth", block: "start" })
  }
}
