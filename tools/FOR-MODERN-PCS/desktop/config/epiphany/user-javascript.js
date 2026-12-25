// Makes the backgrounds of web pages black, for the C64's screen. A stylesheet can't:
// it does not know which boxes had a background, and a menu over the page needs one,
// while a see-through box over a picture must stay see-through.
(() => {
  const keep = "button,button *,input,textarea,select,[role=button],[role=button] *,img,video,canvas,svg,svg *,iframe";
  const solid = colour => {
    const parts = colour.match(/[\d.]+/g) || [];
    return parts.length && !(parts.length > 3 && +parts[3] < 0.3);
  };
  const readable = el => {
    const texts = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
    while (texts.nextNode())                   // names for screen readers are 1 pixel wide
      if (texts.currentNode.data.trim() && texts.currentNode.parentElement.offsetWidth > 2) return true;
    return false;
  };
  const name = el => {
    if (el.hasAttribute("data-c64") || readable(el) || el.querySelector("img,video,canvas,input")) return;
    const text = el.getAttribute("aria-label") || el.title || el.textContent;
    if (text && text.trim()) el.setAttribute("data-c64", text.trim().replace(/\s+/g, " ").slice(0, 16));
  };
  const fix = el => {
    if (el.matches("button,a,label,summary,[role=button]:not(input)") && el.offsetWidth) name(el);
    if (el.matches(keep)) return;
    const now = getComputedStyle(el), style = el.style;
    if (solid(now.backgroundColor) && now.backgroundColor !== "rgb(0, 0, 0)")
      style.setProperty("background-color", "#000", "important");
    // text over a picture can't be read; a picture without text is content
    if (now.backgroundImage !== "none" && (now.backgroundImage.includes("gradient") || el.textContent.trim()))
      style.setProperty("background-image", "none", "important");
    // large gaps push the text off a small screen. No height of its own: the gap is
    // the place for a picture
    if (el.clientHeight > parseFloat(now.paddingTop) + parseFloat(now.paddingBottom) + 2)
      for (const side of ["margin-top", "margin-bottom", "padding-top", "padding-bottom", "row-gap"])
        if (parseFloat(now.getPropertyValue(side)) > 8) style.setProperty(side, "8px", "important");
    // a long address would make the page wider than the screen
    for (const node of el.childNodes)
      if (node.nodeType === 3 && /\S{30}/.test(node.data)) style.setProperty("overflow-wrap", "anywhere", "important");
    // bars that stay in place would use up most of a small screen
    if (now.position === "sticky") style.setProperty("position", "relative", "important");
  };
  let waiting = [], timer = 0;
  const work = () => {
    timer = 0;
    const end = performance.now() + 30;
    while (waiting.length && performance.now() < end) {
      const el = waiting.pop();
      if (!el.isConnected) continue;
      fix(el);
      waiting.push(...el.children);
    }
    if (waiting.length) timer = setTimeout(work, 20);
  };
  const add = el => {
    waiting.push(el);
    timer ||= setTimeout(work, 50);
  };
  const start = () => {
    add(document.documentElement);
    new MutationObserver(changes => {
      for (const change of changes)
        for (const node of change.addedNodes) if (node.nodeType === 1) add(node);
    }).observe(document.documentElement, { childList: true, subtree: true });
  };
  document.documentElement ? start() : addEventListener("DOMContentLoaded", start);
  addEventListener("load", () => add(document.documentElement));   // late stylesheets
})();
