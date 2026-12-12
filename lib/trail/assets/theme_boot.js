(() => {
  const root = document.documentElement;
  const themes = root.dataset.themes.split(" ");
  const stored = (storage) => {
    try {
      return window[storage].getItem("trail:theme");
    } catch {
      return null;
    }
  };
  const requested = new URLSearchParams(location.search).get("theme");
  const theme = [requested, stored("localStorage"), stored("sessionStorage")].find((name) => themes.includes(name));
  if (theme) root.dataset.theme = theme;
  root.dataset.js = "";
})();
