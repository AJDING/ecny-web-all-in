// "Export PDF" on Admin → Insights pages: opens the print window (choose "Save as PDF") with a
// print layout (white page, All In + Encounter Church NY header, no menus) and a sensible file name.
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { filename: String }

  export() {
    const previous = document.title
    if (this.filenameValue) document.title = this.filenameValue
    const restore = () => { document.title = previous; window.removeEventListener("afterprint", restore) }
    window.addEventListener("afterprint", restore)
    window.print()
  }
}
