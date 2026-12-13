import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["input", "results"]

    connect() {
        this.timeout = null
        this.abortController = null
    }

    disconnect() {
        clearTimeout(this.timeout)
        this.abortController?.abort()
    }

    search() {
        clearTimeout(this.timeout)

        const query = this.inputTarget.value.trim()

        if (query.length < 2) {
            this.resultsTarget.innerHTML = ""
            this.resultsTarget.classList.remove("active")
            return
        }

        this.timeout = setTimeout(() => {
            this.fetchResults(query)
        }, 300)
    }

    async fetchResults(query) {
        this.abortController?.abort()
        this.abortController = new AbortController()

        try {
            const response = await fetch(
                `/search?q=${encodeURIComponent(query)}`,
                {
                    headers: {
                        "Accept": "text/html",
                        "X-Requested-With": "XMLHttpRequest"
                    },
                    signal: this.abortController.signal
                }
            )

            if (!response.ok) throw new Error("Search failed")

            const html = await response.text()
            this.resultsTarget.innerHTML = html
            this.resultsTarget.classList.add("active")
        } catch (error) {
            if (error.name !== "AbortError") {
                console.error("Search error:", error)
            }
        }
    }

    hide(event) {
        if (!this.element.contains(event.relatedTarget)) {
            this.resultsTarget.classList.remove("active")
        }
    }

    show() {
        if (this.resultsTarget.innerHTML.trim() !== "") {
            this.resultsTarget.classList.add("active")
        }
    }
}