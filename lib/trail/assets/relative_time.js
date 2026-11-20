(() => {
  const format = new Intl.RelativeTimeFormat("en", { numeric: "auto" });
  const units = [["day", 86400], ["hour", 3600], ["minute", 60]];
  document.querySelectorAll("time[data-relative]").forEach((el) => {
    const seconds = (Date.parse(el.dateTime) - Date.now()) / 1000;
    if (Number.isNaN(seconds)) return;
    const [unit, size] = units.find(([, s]) => Math.abs(seconds) >= s) || ["minute", 60];
    el.textContent = format.format(Math.round(seconds / size), unit);
    el.title = el.dateTime;
  });
})();
