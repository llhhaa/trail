(() => {
  const frontier = document.querySelector(".frontier");
  const template = document.getElementById("frontier-props");
  if (!frontier || !template) return;

  const seedKey = "trail:frontier-seed";
  const takeSavedSeed = () => {
    try {
      const saved = Number.parseInt(sessionStorage.getItem(seedKey), 10);
      sessionStorage.removeItem(seedKey);
      return Number.isInteger(saved) ? saved : null;
    } catch {
      return null;
    }
  };
  const seed = takeSavedSeed() ?? Math.floor(Math.random() * 2 ** 32);
  window.addEventListener("trail:auto-refresh", () => {
    try { sessionStorage.setItem(seedKey, seed); } catch {}
  });
  const mulberry32 = (state) => () => {
    state = (state + 0x6d2b79f5) | 0;
    let t = Math.imul(state ^ (state >>> 15), 1 | state);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
  const rand = mulberry32(seed);

  const pixel = 4;
  const random = (min, max) => min + Math.floor(rand() * (max - min + 1));
  const shuffle = (items) => items.map((item) => [rand(), item]).sort(([a], [b]) => a - b).map(([, item]) => item);
  const prop = (name) => template.content.querySelector(`[data-prop="${name}"]`).cloneNode(true);

  const builders = {
    riders: () => {
      const group = prop("riders");
      const rider = group.firstElementChild;
      for (let i = random(1, 3); i > 0; i--) group.append(rider.cloneNode(true));
      group.classList.toggle("prop--flipped", rand() < 0.5);
      return group;
    },
    fort: () => prop("fort"),
    town: () => prop("town")
  };

  const place = () => {
    const content = document.querySelector(".group");
    const spare = window.innerWidth - (content ? content.getBoundingClientRect().right : 0);
    const room = spare >= 240 ? spare : window.innerWidth / 2;
    const gap = 6 * pixel;
    const snap = (px) => Math.floor(px / pixel) * pixel;
    const sum = (values) => values.reduce((a, b) => a + b, 0);

    const pieces = shuffle(Object.keys(builders)).slice(0, random(1, 3)).map((name) => builders[name]());
    pieces.forEach((piece) => frontier.append(piece));
    const needed = () => sum(pieces.map((piece) => piece.offsetWidth)) + gap * pieces.length;
    while (pieces.length && needed() > room) {
      const group = pieces.find((piece) => piece.childElementCount > 1);
      if (group) group.lastElementChild.remove();
      else pieces.pop().remove();
    }
    const widths = pieces.map((piece) => piece.offsetWidth);

    const slack = room - sum(widths) - gap * pieces.length;
    const weights = pieces.map(() => rand());
    const total = sum(weights) + rand();
    let cursor = 0;
    pieces.forEach((piece, i) => {
      cursor += gap + snap((slack * weights[i]) / total);
      piece.style.right = `${cursor}px`;
      piece.style.bottom = `${random(3, 5) * pixel}px`;
      cursor += widths[i];
    });
  };

  const showingPioneer = () => document.documentElement.dataset.theme === "pioneer";
  if (showingPioneer()) {
    place();
  } else {
    window.addEventListener("trail:theme", function placeOnFirstShow() {
      if (!showingPioneer()) return;

      window.removeEventListener("trail:theme", placeOnFirstShow);
      place();
    });
  }
})();
