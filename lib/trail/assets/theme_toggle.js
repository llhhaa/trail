(() => {
  const root = document.documentElement;
  const buttons = [...document.querySelectorAll("[data-theme-choice]")];

  const save = (theme) => {
    ["localStorage", "sessionStorage"].forEach((storage) => {
      try { window[storage].setItem("trail:theme", theme); } catch {}
    });
  };

  const dropUrlOverride = () => {
    const url = new URL(location.href);
    if (!url.searchParams.has("theme")) return;

    url.searchParams.delete("theme");
    history.replaceState(history.state, "", url);
  };

  const markPressed = () => {
    buttons.forEach((button) => button.setAttribute("aria-pressed", String(button.dataset.themeChoice === root.dataset.theme)));
  };

  const choose = (theme) => {
    root.dataset.theme = theme;
    save(theme);
    dropUrlOverride();
    markPressed();
    window.dispatchEvent(new CustomEvent("trail:theme", { detail: { theme } }));
  };

  buttons.forEach((button) => button.addEventListener("click", () => choose(button.dataset.themeChoice)));
  markPressed();
})();
