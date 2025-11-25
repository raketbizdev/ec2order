// app/javascript/controllers/dashboard_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["sidebar", "userMenu", "userButton", "userMenuWrapper"]

  connect() {
    this._outside = (e) => {
      if (!this.hasUserMenuWrapperTarget || !this.hasUserMenuTarget) return
      if (!this.userMenuWrapperTarget.contains(e.target)) this.closeUserMenu()
    }
    this._esc = (e) => { if (e.key === "Escape") this.closeUserMenu() }

    document.addEventListener("click", this._outside)
    document.addEventListener("keydown", this._esc)
  }

  disconnect() {
    document.removeEventListener("click", this._outside)
    document.removeEventListener("keydown", this._esc)
  }

  toggleUserMenu(event) {
    event.stopPropagation()
    if (!this.hasUserMenuTarget || !this.hasUserButtonTarget) return

    const expanded = this.userButtonTarget.getAttribute("aria-expanded") === "true"
    this.userButtonTarget.setAttribute("aria-expanded", (!expanded).toString())
    this.userMenuTarget.classList.toggle("hidden", expanded) // hide if was open
  }

  closeUserMenu() {
    if (!this.hasUserMenuTarget || !this.hasUserButtonTarget) return
    this.userMenuTarget.classList.add("hidden")
    this.userButtonTarget.setAttribute("aria-expanded", "false")
  }
}
