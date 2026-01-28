import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    connect() {
        console.log("Scroll controller connected")
        this.scrollToBottom()

        // Observe changes to the chat history to auto-scroll when new messages arrive
        this.observer = new MutationObserver(() => {
            this.scrollToBottom()
        })

        this.observer.observe(this.element, {
            childList: true,
            subtree: true
        })
    }

    disconnect() {
        if (this.observer) {
            this.observer.disconnect()
        }
    }

    scrollToBottom() {
        // Use requestAnimationFrame to ensure the DOM has updated and layout is calculated
        requestAnimationFrame(() => {
            this.element.scrollTop = this.element.scrollHeight
        })
    }
}
