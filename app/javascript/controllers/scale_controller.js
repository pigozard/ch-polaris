import { Controller } from "@hotwired/stimulus"

// Échelle clinique : score en direct et interprétation (réutilisable pour les prochaines échelles)
// Chaque item est un <fieldset data-scale-item> qui contient des boutons radio (valeur = points).
// Tout reste dans la page : rien n'est envoyé au serveur ni gardé dans le navigateur (données de santé).

const LEAVE_MESSAGE = "La cotation n'est pas enregistrée : elle sera perdue en quittant la page. Continuer ?"

export default class extends Controller {
  static targets = ["input", "total", "band", "progress", "result"]
  static values = { max: Number, bands: Array }

  connect() {
    this.onBeforeUnload = (event) => {
      if (!this.isDirty()) return
      event.preventDefault()
      event.returnValue = ""
    }
    // Navigation interne (Turbo) : beforeunload ne se déclenche pas
    this.onBeforeVisit = (event) => {
      if (this.isDirty() && !window.confirm(LEAVE_MESSAGE)) event.preventDefault()
    }
    // Retour sur la page depuis l'historique : si des boutons sont restaurés,
    // recalculer le score pour qu'il corresponde à ce qui est coché
    this.onPageShow = () => this.update()
    window.addEventListener("beforeunload", this.onBeforeUnload)
    window.addEventListener("pageshow", this.onPageShow)
    document.addEventListener("turbo:before-visit", this.onBeforeVisit)
    this.update()
  }

  disconnect() {
    window.removeEventListener("beforeunload", this.onBeforeUnload)
    window.removeEventListener("pageshow", this.onPageShow)
    document.removeEventListener("turbo:before-visit", this.onBeforeVisit)
  }

  // Entrée dans un champ texte : ne pas soumettre le formulaire
  preventSubmit(event) {
    event.preventDefault()
  }

  update() {
    const items = this.element.querySelectorAll("[data-scale-item]")
    const checked = [...items].map((item) => item.querySelector("input[type=radio]:checked")).filter(Boolean)
    const total = checked.reduce((sum, input) => sum + Number(input.value), 0)
    const missing = items.length - checked.length

    this.totalTarget.textContent = total

    if (checked.length === 0) {
      this.resultTarget.dataset.level = "none"
      this.bandTarget.textContent = "Aucun item coté"
      this.progressTarget.textContent = ""
      return
    }

    const band = this.bandsValue.find((b) => total >= b.min && total <= b.max)
    this.resultTarget.dataset.level = band.level
    this.bandTarget.textContent = band.label
    this.progressTarget.textContent = missing > 0
      ? `(provisoire : ${missing} item${missing > 1 ? "s" : ""} non coté${missing > 1 ? "s" : ""})`
      : ""
  }

  print() {
    window.print()
  }

  clear() {
    if (!window.confirm("Effacer toute la cotation et recommencer ?")) return

    this.element.reset()
    this.update()
    this.inputTargets[0]?.focus()
  }

  // ── Interne ─────────────────────────────────────────

  isDirty() {
    return this.inputTargets.some((el) => (el.type === "radio" ? el.checked : el.value.trim() !== ""))
  }
}
