// Guests: Login / Register (and the password + confirmation steps) happen in a popup over the page.
// Any element with data-action="auth-modal#open" and an href (or data-auth-url) opens it on that form.
import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

export default class extends Controller {
  static targets = ["dialog", "frame"]

  connect() {
    this.onMissing = this.missing.bind(this)
    document.addEventListener("turbo:frame-missing", this.onMissing)
    const auto = this.dialogTarget.dataset.autoOpen
    if (auto) this.show(auto)
  }

  disconnect() { document.removeEventListener("turbo:frame-missing", this.onMissing) }

  open(event) {
    event.preventDefault()
    this.show(event.currentTarget.dataset.authUrl || event.currentTarget.getAttribute("href"))
  }

  show(url) {
    const frame = this.frameTarget
    if (frame.getAttribute("src") === url) frame.reload()
    else frame.src = url
    if (!this.dialogTarget.open) this.dialogTarget.showModal()
    document.documentElement.classList.add("overflow-hidden")
  }

  close() { this.dialogTarget.close() }
  closed() { document.documentElement.classList.remove("overflow-hidden") }

  // Click on the blurred area outside the box closes it.
  backdrop(event) { if (event.target === this.dialogTarget) this.close() }

  // Signed in (or anything that isn't a form) came back: leave the popup and load that page normally.
  missing(event) {
    if (event.target.id !== "auth") return
    event.preventDefault()
    Turbo.visit(event.detail.response.url, { action: "replace" })
  }
}
