(() => {
  const storageKey = (details) => `trail:details:${details.id}`;
  const read = (key) => {
    try { return sessionStorage.getItem(key); } catch { return null; }
  };
  const write = (key, value) => {
    try { sessionStorage.setItem(key, value); } catch {}
  };

  const dropHashInside = (details) => {
    const target = location.hash && document.getElementById(location.hash.slice(1));
    if (target && details.contains(target)) history.replaceState(null, "", location.pathname + location.search);
  };

  document.querySelectorAll("details[id]").forEach((details) => {
    const saved = read(storageKey(details));
    if (saved) details.open = saved === "open";

    details.addEventListener("toggle", () => {
      write(storageKey(details), details.open ? "open" : "closed");
      if (!details.open) dropHashInside(details);
    });
  });
})();
