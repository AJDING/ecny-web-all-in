// Assessment page: "answered X of N", keeps Submit honest, and recalculates every category score
// live as answers change (same formula as AssessmentResult: total ÷ (questions × 5) as a percent).
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["counter", "submit", "live", "liveNote"]
  static values  = { total: Number, top: { type: Number, default: 3 } }

  connect() {
    this.previous = new Map()
    this.update()
  }

  update() {
    const checked = [...this.element.querySelectorAll("input[type=radio]:checked")]
    const answered = new Set(checked.map(i => i.name)).size
    if (this.hasCounterTarget) this.counterTarget.textContent = `${answered} of ${this.totalValue} answered`
    if (this.hasSubmitTarget)  this.submitTarget.disabled = answered < this.totalValue
    if (this.hasLiveTarget)    this.renderLive(checked, answered)
  }

  renderLive(checked, answered) {
    const perCat = {}
    this.element.querySelectorAll("li[data-category]").forEach(li => {
      const c = li.dataset.category
      perCat[c] = perCat[c] || { n: 0, sum: 0, answered: 0 }
      perCat[c].n += 1
    })
    checked.forEach(input => {
      const c = input.dataset.category
      if (perCat[c]) { perCat[c].sum += Number(input.value); perCat[c].answered += 1 }
    })
    // Score against every question in the category (unanswered count as 0 until answered), like the saved result.
    const rows = Object.entries(perCat).map(([cat, v]) => [cat, Math.round((v.sum / (v.n * 5)) * 100), v.answered, v.n])
      .sort((a, b) => b[1] - a[1])
    if (this.hasLiveNoteTarget) this.liveNoteTarget.textContent = answered < this.totalValue ? `${answered}/${this.totalValue} answered` : "All answered"

    this.liveTarget.innerHTML = rows.map(([cat, pct, a, n], i) => {
      const prev = this.previous.get(cat)
      const delta = prev === undefined || prev === pct ? "" : `<span class="${pct > prev ? "text-glow" : "text-mute"} text-[11px] ml-1">${pct > prev ? "▲" : "▼"}${Math.abs(pct - prev)}</span>`
      const top = i < this.topValue
      return `<li>
        <div class="flex items-baseline justify-between gap-2">
          <span class="${top ? "font-extrabold text-ink" : "text-ink/80"}">${top ? `${i + 1}. ` : ""}${this.escape(cat)}</span>
          <span class="tabular-nums ${top ? "text-glow font-bold" : "text-mute"}">${pct}%${delta}</span>
        </div>
        <div class="bar mt-1 !h-1.5"><span style="width:${pct}%;transition:width .3s"></span></div>
      </li>`
    }).join("")
    rows.forEach(([cat, pct]) => this.previous.set(cat, pct))
  }

  escape(s) { const d = document.createElement("div"); d.textContent = s; return d.innerHTML }
}
