(() => {
  const indicator = document.querySelector(".page-loading");
  if (!indicator) return;
  let timer;

  function start() {
    timer = setTimeout(() => {
      indicator.hidden = false;
      timer = setTimeout(stop, 10000);
    }, 200);
  }

  function stop() {
    clearTimeout(timer);
    indicator.hidden = true;
  }

  start();
  document.addEventListener("DOMContentLoaded", stop, { once: true });
  window.addEventListener("pagehide", stop);
  window.addEventListener("keydown", (event) => {
    if (event.key === "Escape") stop();
  });

  window.navigation?.addEventListener("navigate", (event) => {
    stop();
    if (
      event.destination.sameDocument ||
      event.downloadRequest !== null ||
      !event.destination.url.startsWith(location.origin + "/")
    ) {
      return;
    }

    start();
    event.signal.addEventListener("abort", stop, { once: true });
  });
})();
