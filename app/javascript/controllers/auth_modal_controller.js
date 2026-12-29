// Guests: Login / Register (and the password + confirmation steps) happen in a popup over the page.
// Any element with data-action="auth-modal#open" and an href (or data-auth-url) opens it on that form.
// Login and Register are pre-rendered <template>s, so they appear instantly. Other screens load from
// the server; if that is slow or fails, the popup says so and offers "Try again" instead of hanging.
import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

const SLOW_MS = 8000

export default class extends Controller {
  static targets = ["dialog", "frame", "template"]

  connect() {
    this.onMissing = this.missing.bind(this)
    this.onError = this.failed.bind(this)
    this.onLoad = () => this.clearTimer()
    document.addEventListener("turbo:frame-missing", this.onMissing)
    this.frameTarget.addEventListener("turbo:fetch-request-error", this.onError)
    this.frameTarget.addEventListener("turbo:frame-load", this.onLoad)
    const auto = this.dialogTarget.dataset.autoOpen
    if (auto) this.show(auto)
  }

  disconnect() {
    document.removeEventListener("turbo:frame-missing", this.onMissing)
    this.frameTarget.removeEventListener("turbo:fetch-request-error", this.onError)
    this.frameTarget.removeEventListener("turbo:frame-load", this.onLoad)
    this.clearTimer()
  }

  open(event) {
    event.preventDefault()
    this.show(event.currentTarget.dataset.authUrl || event.currentTarget.getAttribute("href"))
  }

  show(url) {
    this.lastUrl = url
    const path = new URL(url, location.href).pathname
    const tpl = this.templateTargets.find(t => t.dataset.path === path)
    const frame = this.frameTarget
    if (tpl) {
      frame.removeAttribute("src")
      frame.replaceChildren(tpl.content.cloneNode(true))
    } else {
      frame.innerHTML = '<div class="p-10 text-center text-sm text-mute">Loading…</div>'
      this.clearTimer()
      this.timer = setTimeout(() => this.slow(), SLOW_MS)
      frame.removeAttribute("src")
      frame.src = url
    }
    if (!this.dialogTarget.open) this.dialogTarget.showModal()
    document.documentElement.classList.add("overflow-hidden")
    frame.querySelector("[autofocus]")?.focus()
  }

  retry() { this.show(this.lastUrl || location.href) }
  reloadPage() { location.reload() }

  close() { this.dialogTarget.close() }
  closed() { this.clearTimer(); document.documentElement.classList.remove("overflow-hidden") }
  backdrop(event) { if (event.target === this.dialogTarget) this.close() }

  // Signed in (or anything that isn't a form) came back: leave the popup and load that page normally.
  missing(event) {
    if (event.target.id !== "auth") return
    event.preventDefault()
    this.clearTimer()
    Turbo.visit(event.detail.response.url, { action: "replace" })
  }

  failed() { this.clearTimer(); this.message("We couldn't reach All In just now. Check your connection and try again.") }
  slow()   { this.message("This is taking longer than usual. The site may be waking up. Give it a few seconds, then try again.") }
  clearTimer() { if (this.timer) { clearTimeout(this.timer); this.timer = null } }

  message(text) {
    this.frameTarget.innerHTML = `
      <div class="p-8 text-center">
        <p class="text-ink/90">${text}</p>
        <div class="mt-6 flex justify-center gap-3">
          <button type="button" class="btn-go !py-2" data-action="auth-modal#retry">Try again</button>
          <button type="button" class="btn-ghost !py-2" data-action="auth-modal#reloadPage">Reload page</button>
        </div>
      </div>`
  }
}
