import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    // Norāda HTML elementus, kurus kontrolieris izmanto meklēšanai.
    static targets = ["input", "results"]

    connect() {
        // Inicializē taimeri un pieprasījuma pārvaldības objektu.
        this.timeout = null
        this.abortController = null
    }

    disconnect() {
        // Pārtrauc gaidošo taimeri un aktīvo meklēšanas pieprasījumu, ja lietotājs pāriet uz citu lapu.
        clearTimeout(this.timeout)
        this.abortController?.abort()
    }

    search() {
        // Atiestata taimeri, lai meklēšana nesāktos pēc katra ievadītā simbola.
        clearTimeout(this.timeout)

        // Iegūst meklēšanas tekstu un noņem liekās atstarpes.
        const query = this.inputTarget.value.trim()

        // Ja ievadīti mazāk nekā divi simboli, rezultātus notīra.
        if (query.length < 2) {
            this.resultsTarget.innerHTML = ""
            this.resultsTarget.classList.remove("active")
            return
        }

        // Uzsāk meklēšanu pēc 300 milisekundēm, ja šajā laikā lietotājs nav ievadījis jaunus simbolus.
        this.timeout = setTimeout(() => {
            this.fetchResults(query)
        }, 300)
    }

    async fetchResults(query) {
        // Pārtrauc iepriekšējo pieprasījumu, lai nerādītu novecojušus rezultātus.
        this.abortController?.abort()
        this.abortController = new AbortController()

        try {
            // Nosūta pieprasījumu uz meklēšanas adresi ar ievadīto tekstu.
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

            // Pārbauda, vai serveris ir veiksmīgi apstrādājis pieprasījumu.
            if (!response.ok) throw new Error("Search failed")

            // Iegūst servera atgriezto HTML un ievieto to rezultātu laukā.
            const html = await response.text()
            this.resultsTarget.innerHTML = html

            // Parāda meklēšanas rezultātu sadaļu.
            this.resultsTarget.classList.add("active")
        } catch (error) {
            // Ignorē pārtrauktos pieprasījumus, bet citas kļūdas parāda konsolē.
            if (error.name !== "AbortError") {
                console.error("Search error:", error)
            }
        }
    }

    hide(event) {
        // Paslēpj rezultātus, ja fokuss tiek pārvietots ārpus meklēšanas elementa.
        if (!this.element.contains(event.relatedTarget)) {
            this.resultsTarget.classList.remove("active")
        }
    }

    show() {
        // Parāda rezultātus, ja tajos jau ir ievietots saturs.
        if (this.resultsTarget.innerHTML.trim() !== "") {
            this.resultsTarget.classList.add("active")
        }
    }
}