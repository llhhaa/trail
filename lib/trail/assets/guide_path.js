(() => {
  const svgNS = "http://www.w3.org/2000/svg";
  const course = 6;
  const stones = [[0, 0, 9], [10, 0, 5], [3, 6, 6], [10, 6, 8], [-6, 6, 8]];
  const snap = (px) => Math.round(px / course) * course;
  const roomy = (px) => Math.ceil(px / course) * course;

  const svg = (name, attributes = {}) => {
    const element = document.createElementNS(svgNS, name);
    Object.entries(attributes).forEach(([key, value]) => element.setAttribute(key, value));
    return element;
  };

  const addCobbles = () => {
    const holder = svg("svg", { "aria-hidden": "true", width: 0, height: 0, style: "position: absolute" });
    const defs = svg("defs");
    const pattern = svg("pattern", { id: "cobbles", patternUnits: "userSpaceOnUse", width: 16, height: 2 * course });
    stones.forEach(([x, y, width]) => {
      pattern.append(svg("rect", { class: "cobble", x: x + 1, y, width: width - 2, height: course - 1 }));
      pattern.append(svg("rect", { class: "cobble", x, y: y + 1, width, height: course - 3 }));
    });
    defs.append(pattern);
    holder.append(defs);
    document.body.append(holder);
  };

  const box = (element, origin) => {
    const rect = element.getBoundingClientRect();
    return {
      left: rect.left - origin.left,
      right: rect.right - origin.left,
      top: rect.top - origin.top,
      bottom: rect.bottom - origin.top,
      x: snap(rect.left + rect.width / 2 - origin.left),
      y: snap(rect.top + rect.height / 2 - origin.top)
    };
  };

  // Seeded by track id so the path keeps its shape across the 30-second refresh.
  const seeded = (text) => {
    let state = [...text].reduce((hash, char) => Math.imul(hash ^ char.charCodeAt(0), 16777619), 2166136261);
    return () => {
      state = (state + 0x6d2b79f5) | 0;
      let t = Math.imul(state ^ (state >>> 15), 1 | state);
      t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
      return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
    };
  };

  const drawTrail = (list) => {
    const origin = list.getBoundingClientRect();
    const gap = parseFloat(getComputedStyle(list).columnGap) || 0;
    const camp = list.querySelector(":scope > .camp");
    const stops = [...list.children].filter((item) => item !== camp).map((item) => ({ item, ...box(item, origin) }));
    const rand = seeded(list.closest(".track")?.id ?? "");
    const between = (min, max) => min + Math.floor(rand() * (max - min + 1));
    const shift = (level) => (level ? 0 : [-1, 1][between(0, 1)]);
    const points = [];
    let lantern = null;
    let level = 0;
    const at = (x, y) => points.push({ x, y: y + level * course });

    stops.forEach((stop, i) => {
      const previous = stops[i - 1];
      const waits = camp && camp.nextElementSibling === stop.item;
      if (!previous) {
        if (waits) lantern = { x: Math.max(snap(stop.left - gap / 2), roomy(camp.offsetWidth / 2 - list.offsetLeft)), y: stop.y };
        if (lantern) points.push(lantern);
      } else if (stop.top < previous.bottom) {
        const middle = snap((previous.right + stop.left) / 2);
        if (waits) lantern = { x: middle, y: stop.y };
        if (rand() < 0.65) {
          at(middle, stop.y);
          level = shift(level);
          at(middle, stop.y);
        }
      } else {
        const bend = snap((previous.bottom + stop.top) / 2);
        const drop = previous.x + between(-2, 2) * course;
        const rise = stop.x + between(-2, 2) * course;
        const heading = Math.sign(rise - drop);
        at(drop, previous.y);
        level = between(-1, 1);
        at(drop, bend);
        for (let x = drop + heading * between(12, 24) * course; heading * (rise - x) > 4 * course; x += heading * between(12, 24) * course) {
          at(x, bend);
          level = shift(level);
          at(x, bend);
        }
        at(rise, bend);
        if (waits) lantern = { x: rise, y: bend + level * course };
        level = 0;
        at(rise, stop.y);
      }
      at(stop.x, stop.y);
    });

    let trail = list.previousElementSibling;
    if (!trail?.classList.contains("trail-path")) {
      trail = svg("svg", { class: "trail-path", "data-skin": "guide", "aria-hidden": "true" });
      trail.append(svg("path", { "stroke-width": 2 * course }));
      list.before(trail);
    }
    Object.assign(trail.style, {
      left: `${list.offsetLeft}px`,
      top: `${list.offsetTop}px`,
      width: `${list.offsetWidth}px`,
      height: `${list.offsetHeight}px`
    });
    trail.firstChild.setAttribute("d", points.length > 1 ? points.map(({ x, y }, i) => `${i ? "L" : "M"}${x} ${y}`).join(" ") : "");

    if (camp && lantern) {
      camp.style.setProperty("--camp-x", `${lantern.x}px`);
      camp.style.setProperty("--camp-y", `${lantern.y}px`);
    }
  };

  const lists = [...document.querySelectorAll(".phases")];
  if (!lists.length) return;

  addCobbles();
  const drawAll = () => lists.forEach(drawTrail);
  const observer = new ResizeObserver((entries) => entries.forEach((entry) => drawTrail(entry.target)));
  lists.forEach((list) => observer.observe(list));
  window.addEventListener("trail:theme", drawAll);
})();
