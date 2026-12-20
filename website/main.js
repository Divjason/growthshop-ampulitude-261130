const STORAGE_KEY = "kfashion-theme";
const toggle = document.querySelector("#theme-toggle");
const themeColor = document.querySelector('meta[name="theme-color"]');

function applyTheme(theme) {
  const next = theme === "dark" ? "dark" : "light";
  const isDark = next === "dark";

  document.documentElement.dataset.theme = next;
  localStorage.setItem(STORAGE_KEY, next);

  toggle.setAttribute("aria-pressed", String(isDark));
  toggle.textContent = isDark ? "라이트 모드" : "다크 모드";
  toggle.setAttribute(
    "aria-label",
    isDark ? "라이트 모드로 전환" : "다크 모드로 전환"
  );
  themeColor.setAttribute("content", isDark ? "#111111" : "#ffffff");
}

applyTheme(document.documentElement.dataset.theme);

toggle.addEventListener("click", function () {
  const current = document.documentElement.dataset.theme;
  applyTheme(current === "dark" ? "light" : "dark");
});
