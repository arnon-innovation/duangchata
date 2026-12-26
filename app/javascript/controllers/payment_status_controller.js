import { Controller } from "@hotwired/stimulus"

const POLL_INTERVAL = 10000

// Counts down to the payment deadline and polls until the payment is settled.
export default class extends Controller {
  static targets = ["timer", "minutes", "seconds", "status", "checkButton"]
  static values = { remaining: Number, url: String }

  connect() {
    this.syncDeadline(this.remainingValue)
    this.timer = setInterval(() => this.tick(), 1000)
    this.poll = setInterval(() => this.check(), POLL_INTERVAL)
    this.tick()
  }

  // Turbo keeps the page alive between visits, so the timers must not outlive this element.
  disconnect() {
    this.stop()
  }

  syncDeadline(seconds) {
    this.deadline = Date.now() + seconds * 1000
  }

  tick() {
    const left = Math.max(0, Math.round((this.deadline - Date.now()) / 1000))
    this.minutesTarget.textContent = String(Math.floor(left / 60)).padStart(2, "0")
    this.secondsTarget.textContent = String(left % 60).padStart(2, "0")
    if (left === 0) this.close("🔴 หมดอายุ")
  }

  async check() {
    try {
      const response = await fetch(this.urlValue, { headers: { Accept: "application/json" } })
      if (!response.ok) throw new Error(`HTTP ${response.status}`)
      const data = await response.json()
      if (!this.element.isConnected) return

      if (data.status === "confirmed") {
        this.close("🟢 ชำระเงินสำเร็จ")
        window.Turbo.visit(data.redirect_url)
      } else if (data.status === "pending") {
        this.syncDeadline(data.time_remaining)
      } else {
        this.close(`🔴 ${data.message}`)
      }
    } catch (error) {
      console.error("Error checking payment status:", error)
    }
  }

  close(message) {
    this.stop()
    this.statusTarget.textContent = message
    this.checkButtonTarget.disabled = true
  }

  stop() {
    clearInterval(this.timer)
    clearInterval(this.poll)
  }
}
