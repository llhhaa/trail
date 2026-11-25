(() => {
  const toc = document.querySelector(".toc");
  if (!toc) return;

  const links = [...toc.querySelectorAll('a[href^="#"]')];
  const targets = links.map((link) => [link, document.getElementById(link.hash.slice(1))]).filter(([, target]) => target);

  const atBottom = () => window.innerHeight + window.scrollY >= document.documentElement.scrollHeight - 2;

  const currentLink = () => {
    if (atBottom()) return targets.at(-1)?.[0];

    const line = window.innerHeight * 0.4;
    const passed = targets.filter(([, target]) => target.getBoundingClientRect().top <= line);
    return (passed.at(-1) || targets[0])?.[0];
  };

  const markCurrent = () => {
    const current = currentLink();
    links.forEach((link) => {
      if (link === current) link.setAttribute("aria-current", "location");
      else link.removeAttribute("aria-current");
    });
  };

  const revealTarget = () => {
    const target = location.hash && document.getElementById(location.hash.slice(1));
    const details = target && (target.matches("details") ? target : target.closest("details"));
    if (details) details.open = true;
  };

  let frame;
  window.addEventListener("scroll", () => {
    cancelAnimationFrame(frame);
    frame = requestAnimationFrame(markCurrent);
  }, { passive: true });
  window.addEventListener("hashchange", revealTarget);
  toc.addEventListener("click", (event) => {
    if (event.target.closest("a")?.hash === location.hash) revealTarget();
  });

  revealTarget();
  markCurrent();
})();
