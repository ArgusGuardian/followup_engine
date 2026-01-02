import { Controller } from "@hotwired/stimulus"

// Nested form controller for dynamically adding/removing campaign steps
export default class extends Controller {
  static targets = ["container", "template"]

  connect() {
    console.log("Nested form controller connected")
    console.log("Container target:", this.hasContainerTarget)
    console.log("Template target:", this.hasTemplateTarget)
    this.updateStepNumbers()
  }

  addStep(event) {
    event.preventDefault()
    console.log("addStep called")
    
    const content = this.templateTarget.innerHTML.replace(/NEW_RECORD/g, new Date().getTime())
    console.log("Adding step with content length:", content.length)
    this.containerTarget.insertAdjacentHTML('beforeend', content)
    this.updateStepNumbers()
  }

  removeStep(event) {
    event.preventDefault()
    
    const wrapper = event.target.closest('.step-wrapper')
    
    // If this is a persisted record, mark for destruction
    const destroyInput = wrapper.querySelector('input[name*="_destroy"]')
    if (destroyInput) {
      destroyInput.value = '1'
      wrapper.style.display = 'none'
    } else {
      // Otherwise just remove it from DOM
      wrapper.remove()
    }
    
    this.updateStepNumbers()
  }

  updateStepNumbers() {
    // Update step numbers for all visible steps
    const steps = this.containerTarget.querySelectorAll('.step-wrapper:not([style*="display: none"])')
    steps.forEach((step, index) => {
      const numberElement = step.querySelector('.step-number')
      if (numberElement) {
        numberElement.textContent = index + 1
      }
    })
  }
}

