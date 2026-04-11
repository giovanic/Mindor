import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  dismiss() {
    this.element.remove()
  }

  connect() {
    this._timer = setTimeout(() => this.element.remove(), 5000)
  }

  disconnect() {
    clearTimeout(this._timer)
  }
}
