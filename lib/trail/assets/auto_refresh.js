(() => {
  setTimeout(() => {
    window.dispatchEvent(new Event("trail:auto-refresh"));
    location.reload();
  }, 30_000);
})();
