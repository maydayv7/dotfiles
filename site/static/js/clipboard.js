document.querySelectorAll("pre > code").forEach((code) => {
  const pre = code.parentElement;
  pre.tabIndex = 0;
  const wrapper = document.createElement("div");
  wrapper.className = "code-wrapper";
  const toolbar = document.createElement("div");
  toolbar.className = "code-toolbar";
  const label = document.createElement("span");
  const { name, lang } = code.dataset;
  const labels = { shellsession: "Terminal", plain: "Text" };
  label.textContent = name || labels[lang] || lang || "Code";

  const button = document.createElement("button");
  button.className = "copy";
  button.type = "button";
  button.textContent = "Copy";
  button.setAttribute("aria-live", "polite");
  let reset;
  button.addEventListener("click", async () => {
    clearTimeout(reset);
    try {
      const source = code.cloneNode(true);
      source
        .querySelectorAll(".giallo-ln")
        .forEach((number) => number.remove());
      await navigator.clipboard.writeText(source.textContent);
      button.textContent = "Copied!";
    } catch {
      button.textContent = "Select text";
    }
    reset = setTimeout(() => (button.textContent = "Copy"), 2000);
  });

  pre.before(wrapper);
  toolbar.append(label, button);
  wrapper.append(toolbar, pre);
});
