import { Controller } from "@hotwired/stimulus"

// Menu mobile de la navbar : le bouton « Menu » ouvre et ferme la liste des liens.
// Sans JavaScript, le bouton reste caché et les liens restent visibles.
export default class extends Controller {
  static targets = ["toggle", "menu"]

  connect() {
    this.toggleTarget.hidden = false
    this.element.classList.add("site-nav--js")
    this.close = this.close.bind(this)
    this.closeOnEscape = this.closeOnEscape.bind(this)
    document.addEventListener("keydown", this.closeOnEscape)
    // Turbo garde la navbar entre deux pages : on referme le menu à chaque visite
    document.addEventListener("turbo:visit", this.close)
  }

  disconnect() {
    document.removeEventListener("keydown", this.closeOnEscape)
    document.removeEventListener("turbo:visit", this.close)
  }

  toggle() {
    this.isOpen ? this.close() : this.open()
  }

  open() {
    this.toggleTarget.setAttribute("aria-expanded", "true")
    this.element.classList.add("site-nav--open")
  }

  close() {
    this.toggleTarget.setAttribute("aria-expanded", "false")
    this.element.classList.remove("site-nav--open")
  }

  closeOnEscape(event) {
    if (event.key === "Escape" && this.isOpen) {
      this.close()
      this.toggleTarget.focus()
    }
  }

  get isOpen() {
    return this.toggleTarget.getAttribute("aria-expanded") === "true"
  }
}
