import { Controller } from "@hotwired/stimulus"

// Flash message controller - auto-dismisses after 3 seconds
export default class extends Controller {
  static targets = ["message"]

  connect() {
    this.messageTargets.forEach(message => {
      setTimeout(() => {
        this.dismiss(message)
      }, 3000)
    })
  }

  dismiss(element) {
    element.style.transition = "opacity 0.5s"
    element.style.opacity = "0"
    setTimeout(() => {
      element.remove()
    }, 500)
  }
}
