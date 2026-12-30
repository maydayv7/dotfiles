const references = new Map();
for (const ref of document.querySelectorAll(".footnote-reference a")) {
  const hash = ref.hash.slice(1);
  const links = references.get(hash) || [];
  links.push(ref);
  references.set(hash, links);
}

for (const note of document.querySelectorAll(".footnote-definition")) {
  const links = references.get(note.id) || [];
  if (!links.length) continue;
  const group = document.createElement("span");
  group.className = "footnote-backlinks";
  links.forEach((ref, index) => {
    const suffix = index ? `-${index + 1}` : "";
    ref.id = `ref:${note.id}${suffix}`;
    const backlink = document.createElement("a");
    backlink.href = "#" + ref.id;
    backlink.className = "backlink";
    backlink.textContent = links.length > 1 ? String(index + 1) : "↩";
    backlink.setAttribute(
      "aria-label",
      `Back to footnote ${ref.textContent}, reference ${index + 1}`,
    );
    group.append(backlink);
  });
  note.lastElementChild.append(group);
}
