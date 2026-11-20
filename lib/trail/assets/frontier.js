(() => {
  const frontier = document.querySelector(".frontier");
  const template = document.getElementById("frontier-props");
  if (!frontier || !template) return;

  const pixel = 4;
  const random = (min, max) => min + Math.floor(Math.random() * (max - min + 1));
  const shuffle = (items) => items.map((item) => [Math.random(), item]).sort(([a], [b]) => a - b).map(([, item]) => item);
  const prop = (name) => template.content.querySelector(`[data-prop="${name}"]`).cloneNode(true);

  const builders = {
    riders: () => {
      const group = prop("riders");
      const rider = group.firstElementChild;
      for (let i = random(1, 3); i > 0; i--) group.append(rider.cloneNode(true));
      group.classList.toggle("prop--flipped", Math.random() < 0.5);
      return group;
    },
    fort: () => prop("fort"),
    town: () => prop("town")
  };

  const content = document.querySelector(".group");
  const spare = window.innerWidth - (content ? content.getBoundingClientRect().right : 0);
  const room = spare >= 240 ? spare : window.innerWidth / 2;
  const gap = 6 * pixel;
  const snap = (px) => Math.floor(px / pixel) * pixel;
  const sum = (values) => values.reduce((a, b) => a + b, 0);

  const pieces = shuffle(Object.keys(builders)).slice(0, random(1, 3)).map((name) => builders[name]());
  pieces.forEach((piece) => frontier.append(piece));
  const widths = pieces.map((piece) => piece.offsetWidth);
  while (pieces.length && sum(widths) + gap * pieces.length > room) {
    pieces.pop().remove();
    widths.pop();
  }

  const slack = room - sum(widths) - gap * pieces.length;
  const weights = pieces.map(() => Math.random());
  const total = sum(weights) + Math.random();
  let cursor = 0;
  pieces.forEach((piece, i) => {
    cursor += gap + snap((slack * weights[i]) / total);
    piece.style.right = `${cursor}px`;
    piece.style.bottom = `${random(3, 5) * pixel}px`;
    cursor += widths[i];
  });
})();
