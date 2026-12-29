// Admin → Settings → Reminder emails: add and remove schedule rows before saving.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["body", "template", "count", "empty"]

  connect() { this.refresh() }

  add() {
    const row = this.templateTarget.content.firstElementChild.cloneNode(true)
    this.bodyTarget.appendChild(row)
    row.querySelector("input")?.focus()
    this.refresh()
  }

  remove(event) {
    event.currentTarget.closest("tr").remove()
    this.refresh()
  }

  // Keep field names sequential (reminders[0][amount] …) and the row numbers / count current.
  refresh() {
    const rows = [...this.bodyTarget.querySelectorAll("tr")]
    rows.forEach((tr, i) => {
      tr.querySelectorAll("[data-field]").forEach(el => { el.name = `reminders[${i}][${el.dataset.field}]` })
      const n = tr.querySelector("[data-number]"); if (n) n.textContent = i + 1
    })
    if (this.hasCountTarget) this.countTarget.textContent = `${rows.length} email${rows.length === 1 ? "" : "s"}`
    if (this.hasEmptyTarget) this.emptyTarget.hidden = rows.length > 0
  }
}
