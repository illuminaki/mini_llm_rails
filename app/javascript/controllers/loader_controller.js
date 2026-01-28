import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["overlay"]

    connect() {
        console.log("Loader controller connected")
    }

    show() {
        this.overlayTarget.classList.remove("hidden")
    }

    hide() {
        this.overlayTarget.classList.add("hidden")
    }
}
