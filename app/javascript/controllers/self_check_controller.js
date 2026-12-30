// Soul Check form: live "at a glance" summary by area as answers change. No scores, just dots.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["area", "steps"]

  connect() { this.update() }

  update() {
    let nos = 0, answered = 0, total = 0
    this.areaTargets.forEach(li => {
      const area = li.dataset.area
      const n = Number(li.dataset.total)
      const picks = [...this.element.querySelectorAll(`input[data-area="${area}"]:checked`)]
      const yes = picks.filter(i => i.value === "yes").length
      const no = picks.length - yes
      nos += no; answered += picks.length; total += n
      li.querySelector("[data-dots]").innerHTML =
        Array.from({ length: n }, (_, i) => `<span class="h-2.5 w-2.5 rounded-full ${i < yes ? "bg-royal" : (i < yes + no ? "border border-mute/70" : "border border-line opacity-50")}"></span>`).join("")
      const status = li.querySelector("[data-status]")
      if (picks.length === 0) status.textContent = "Not answered yet"
      else if (picks.length < n) status.textContent = "Answering…"
      else status.textContent = yes === n ? "Life-giving right now" : "Could use a little care"
      status.className = `text-[11px] mt-0.5 ${picks.length === n && yes === n ? "text-glow" : "text-mute"}`
    })
    if (this.hasStepsTarget) {
      this.stepsTarget.textContent = answered < total
        ? `${answered} of ${total} answered`
        : (nos === 0 ? "Everything is life-giving right now." : `${nos} gentle next step${nos === 1 ? "" : "s"} waiting for you.`)
    }
  }
}
