import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["fill"];
  static values = { score: Number, flagged: Boolean };

  connect() {
    if (this.flaggedValue) {
      this.fillTarget.style.width = "100%";
      this.fillTarget.style.backgroundColor = "#9ca3af";
      return;
    }

    // Reset to 0 so the animation always plays (even on Turbo navigations)
    this.fillTarget.style.width = "0%";
    this.fillTarget.style.backgroundColor = this.#colorForScore(this.scoreValue);

    // Small delay lets the browser paint the 0% state before transitioning
    requestAnimationFrame(() => {
      setTimeout(() => {
        this.fillTarget.style.width = `${this.scoreValue}%`;
      }, 80);
    });
  }

  // Smooth hue sweep: green (score 0) → yellow (50) → red (100)
  #colorForScore(score) {
    const hue = Math.round(120 - score * 1.2); // 120 = green, 0 = red
    return `hsl(${hue}, 78%, 44%)`;
  }
}
