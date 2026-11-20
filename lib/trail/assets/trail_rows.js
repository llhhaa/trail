(() => {
  const markRowEnds = (list) => {
    const items = [...list.children];
    items.forEach((item, i) => {
      const next = items[i + 1];
      item.classList.toggle("row-end", Boolean(next) && next.offsetTop > item.offsetTop);
    });
  };
  const observer = new ResizeObserver((entries) => entries.forEach((entry) => markRowEnds(entry.target)));
  document.querySelectorAll(".phases").forEach((list) => observer.observe(list));
})();
