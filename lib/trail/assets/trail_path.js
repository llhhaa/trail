(() => {
  const svgNS = "http://www.w3.org/2000/svg";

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

  const trailFor = (list) => {
    const existing = list.previousElementSibling;
    if (existing?.classList.contains("trail-path")) return existing;

    const trail = document.createElementNS(svgNS, "svg");
    trail.classList.add("trail-path");
    trail.setAttribute("aria-hidden", "true");
    trail.append(document.createElementNS(svgNS, "path"));
    list.before(trail);
    return trail;
  };

  // A see-through stop (Pioneer's waiting wagon) is entered and left at its edges, so the path only crosses it on the ground.
  // Skins set --trail-course (the paving's pixel grid) and --trail-anchor (middle, or the ground band under the sprites).
  // A grounded trail shows through its stops, so between them it bumps and comes back level instead of stepping.
  const drawTrail = (list) => {
    const trail = trailFor(list);
    const style = getComputedStyle(list);
    const course = parseFloat(style.getPropertyValue("--trail-course")) || 6;
    const onGround = style.getPropertyValue("--trail-anchor").trim() === "ground";
    const half = (parseFloat(getComputedStyle(trail.firstChild).strokeWidth) || 2 * course) / 2;
    const snap = (px) => Math.round(px / course) * course;
    const snapY = (px) => snap(px - half) + half;
    const roomy = (px) => Math.ceil(px / course) * course;

    const origin = list.getBoundingClientRect();
    const camp = list.querySelector(":scope > .camp");
    const folded = camp && getComputedStyle(camp).position === "absolute";
    const stops = [...list.children].filter((item) => !(folded && item === camp)).map((item) => {
      const body = item.firstElementChild ?? item;
      const rect = body.getBoundingClientRect();
      const ground = onGround && item.querySelector(".sprite-slot")?.getBoundingClientRect();
      return {
        item,
        open: getComputedStyle(body).backgroundColor === "rgba(0, 0, 0, 0)",
        left: rect.left - origin.left,
        right: rect.right - origin.left,
        top: rect.top - origin.top,
        bottom: rect.bottom - origin.top,
        x: snap(rect.left + rect.width / 2 - origin.left),
        y: snapY(ground ? ground.bottom - half - origin.top : rect.top + rect.height / 2 - origin.top)
      };
    });

    const rows = [];
    stops.forEach((stop) => {
      const row = rows.at(-1);
      if (row && stop.top < row.bottom) {
        row.stops.push(stop);
        row.bottom = Math.max(row.bottom, stop.bottom);
      } else {
        rows.push({ stops: [stop], top: stop.top, bottom: stop.bottom });
      }
    });

    const rand = seeded(list.closest(".track")?.id ?? "");
    const between = (min, max) => min + Math.floor(rand() * (max - min + 1));
    const shift = (level) => (level ? 0 : [-1, 1][between(0, 1)]);
    const gap = parseFloat(style.columnGap) || 0;
    const points = [];
    let lantern = null;
    let level = 0;
    const at = (x, y) => points.push({ x, y: y + level * course });

    rows.forEach((row, r) => {
      row.stops.forEach((stop, i) => {
        const previous = i ? row.stops[i - 1] : rows[r - 1]?.stops.at(-1);
        const waits = folded && camp.nextElementSibling === stop.item;
        if (!previous) {
          if (waits) lantern = { x: Math.max(snap(stop.left - gap / 2), roomy(camp.offsetWidth / 2 - list.offsetLeft)), y: stop.y };
          if (lantern) points.push(lantern);
        } else if (i) {
          const middle = snap((previous.right + stop.left) / 2);
          if (waits) lantern = { x: middle, y: stop.y };
          if (rand() < 0.65 && onGround) {
            const inset = (stop.left - previous.right) / 4;
            const [near, far] = [snap(previous.right + inset), snap(stop.left - inset)];
            at(near, stop.y);
            level = shift(0);
            at(near, stop.y);
            at(far, stop.y);
            level = 0;
            at(far, stop.y);
          } else if (rand() < 0.65) {
            at(middle, stop.y);
            level = shift(level);
            at(middle, stop.y);
          }
        } else {
          const bend = snapY((rows[r - 1].bottom + row.top) / 2);
          const drop = previous.open ? snap(previous.right - half) : previous.x + between(-2, 2) * course;
          const rise = stop.open ? snap(stop.left + half) : stop.x + between(-2, 2) * course;
          const heading = Math.sign(rise - drop);
          const stride = () => heading * between(12, 24) * course;
          at(drop, previous.y);
          level = between(-1, 1);
          at(drop, bend);
          for (let x = drop + stride(); heading * (rise - x) > 4 * course; x += stride()) {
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
    });

    Object.assign(trail.style, {
      left: `${list.offsetLeft}px`,
      top: `${list.offsetTop}px`,
      width: `${list.offsetWidth}px`,
      height: `${list.offsetHeight}px`
    });
    trail.firstChild.setAttribute("d", points.length > 1 ? points.map(({ x, y }, i) => `${i ? "L" : "M"}${x} ${y}`).join(" ") : "");

    if (folded) {
      camp.style.setProperty("--camp-x", `${lantern?.x ?? 0}px`);
      camp.style.setProperty("--camp-y", `${lantern?.y ?? 0}px`);
    }
  };

  const lists = [...document.querySelectorAll(".phases")];
  const drawAll = () => lists.forEach(drawTrail);
  const observer = new ResizeObserver((entries) => entries.forEach((entry) => drawTrail(entry.target)));
  lists.forEach((list) => observer.observe(list));
  window.addEventListener("trail:theme", drawAll);
})();
