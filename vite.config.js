import { defineConfig } from "vite";

// Адрес сайта для карточки ссылки. Пример: SITE_URL=https://example.ru npm run build
const siteUrl = (process.env.SITE_URL || "").replace(/\/+$/, "");

// Адрес счётчика открытий. Пример: VIEWS_ENDPOINT=https://views.example.ru npm run build
// Пока не задан, в подвале нет ни картинки, ни запроса к ней.
const viewsEndpoint = (process.env.VIEWS_ENDPOINT || "").replace(/\/+$/, "");

const viewsBadge = viewsEndpoint
  ? `<img class="views-badge" src="${viewsEndpoint}/views.svg?v=2" width="160" height="20" alt="" decoding="async" referrerpolicy="no-referrer" />`
  : "";

export default defineConfig({
  plugins: [
    {
      name: "og-site-url",
      transformIndexHtml(html) {
        return html
          .replaceAll("__SITE_URL__", siteUrl)
          .replaceAll("__VIEWS_BADGE__", viewsBadge);
      },
    },
  ],
});
