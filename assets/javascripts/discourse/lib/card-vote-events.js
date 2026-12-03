// The preview may listen on document in the capture phase, before button handlers run.
export function installCardVoteEvents() {
  function intercept(event) {
    const control = event.target.closest?.(".custom-topic-layout .carptalk-votes");
    if (!control) {
      return;
    }
    if (event.type.startsWith("key") && !["Enter", " "].includes(event.key)) {
      return;
    }
    event.stopPropagation();
    if (event.type === "click") {
      event.preventDefault();
      const button = event.target.closest("button");
      if (button && !button.disabled) {
        button.dispatchEvent(new Event("carptalk-vote-activate"));
      }
    }
  }
  const events = ["pointerdown", "pointerup", "mousedown", "mouseup", "touchstart",
    "touchend", "keydown", "keyup", "click"];
  events.forEach((name) => window.addEventListener(name, intercept, true));
  return () => events.forEach((name) => window.removeEventListener(name, intercept, true));
}
