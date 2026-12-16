import { defineConfig } from "vite";

// Адрес сайта для карточки ссылки. Пример: SITE_URL=https://example.ru npm run build
const siteUrl = (process.env.SITE_URL || "").replace(/\/+$/, "");

export default defineConfig({
  plugins: [
    {
      name: "og-site-url",
      transformIndexHtml(html) {
        return html.replaceAll("__SITE_URL__", siteUrl);
      },
    },
  ],
});
