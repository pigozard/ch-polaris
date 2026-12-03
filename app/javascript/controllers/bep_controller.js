import { Controller } from "@hotwired/stimulus"

// Bilan éducatif partagé
// Tout reste dans la page : rien n'est envoyé au serveur ni gardé dans le navigateur (données de santé).
// On prévient donc avant de quitter la page si le bilan contient quelque chose.

const LEAVE_MESSAGE = "Le bilan n'est pas enregistré : il sera perdu en quittant la page. Continuer ?"

export default class extends Controller {
  static targets = ["text", "input", "timeline", "rowTemplate"]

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
    // Les zones de texte prennent toute leur hauteur pour que l'impression montre tout le contenu
    this.onBeforePrint = () => this.textTargets.forEach((el) => this.resize(el))

    window.addEventListener("beforeunload", this.onBeforeUnload)
    document.addEventListener("turbo:before-visit", this.onBeforeVisit)
    window.addEventListener("beforeprint", this.onBeforePrint)
  }

  disconnect() {
    window.removeEventListener("beforeunload", this.onBeforeUnload)
    document.removeEventListener("turbo:before-visit", this.onBeforeVisit)
    window.removeEventListener("beforeprint", this.onBeforePrint)
  }

  // Entrée dans un champ texte : ne pas soumettre le formulaire
  preventSubmit(event) {
    event.preventDefault()
  }

  grow(event) {
    this.resize(event.target)
  }

  addEvent() {
    this.timelineTarget.append(this.rowTemplateTarget.content.cloneNode(true))
    this.timelineTarget.lastElementChild.querySelector("input").focus()
  }

  removeEvent(event) {
    const row = event.currentTarget.closest("li")
    // On garde toujours au moins une ligne : la dernière est seulement vidée
    if (this.timelineTarget.children.length > 1) {
      const next = row.nextElementSibling || row.previousElementSibling
      row.remove()
      next.querySelector("input").focus()
    } else {
      row.querySelectorAll("input").forEach((input) => { input.value = "" })
    }
  }

  print() {
    window.print()
  }

  clear() {
    if (!window.confirm("Effacer tout le bilan et recommencer ?")) return

    this.element.reset()
    this.textTargets.forEach((el) => { el.style.height = "" })
    // Frise : on revient aux 3 lignes vides du départ
    while (this.timelineTarget.children.length > 3) this.timelineTarget.lastElementChild.remove()
    this.inputTargets[0]?.focus()
  }

  // ── Interne ─────────────────────────────────────────

  isDirty() {
    return [...this.textTargets, ...this.inputTargets].some((el) =>
      (el.type === "radio" || el.type === "checkbox") ? el.checked : el.value.trim() !== ""
    )
  }

  resize(el) {
    el.style.height = "auto"
    el.style.height = `${el.scrollHeight + 2}px`
  }
}
