(() => {
  const scrollButton = document.getElementById("scroll-back");
  const progress = document.querySelector(".reading-progress");
  const content = progress && document.querySelector(".post-content");

  function updateScrollState() {
    const viewport = window.innerHeight;
    if (content) {
      const { top, height } = content.getBoundingClientRect();
      const range = height - viewport;
      progress.hidden = range <= 0;
      if (range > 0) progress.value = Math.min(1, Math.max(0, -top / range));
    }
    scrollButton?.toggleAttribute("inert", window.scrollY < viewport / 2);
  }

  scrollButton?.addEventListener("click", () => window.scrollTo({ top: 0 }));
  window.addEventListener("scroll", updateScrollState, { passive: true });
  window.addEventListener("resize", updateScrollState);
  window.addEventListener("pageshow", updateScrollState);
  if (content) new ResizeObserver(updateScrollState).observe(content);
  updateScrollState();
})();
