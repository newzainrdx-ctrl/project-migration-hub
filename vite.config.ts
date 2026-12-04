// @lovable.dev/vite-tanstack-config already includes the following — do NOT add them manually
// or the app will break with duplicate plugins:
//   - TanStack devtools (dev-only, first), tanstackStart, viteReact, tailwindcss, tsConfigPaths,
//     nitro (build-only using cloudflare as a default target), VITE_* env injection, @ path alias,
//     React/TanStack dedupe, error logger plugins, and sandbox detection (port/host/strictPort).
// Never set ssr.external or resolve.external: the Worker has no runtime module resolution, so
// the build fails. Never add compression (compressPublicAssets, vite-plugin-compression):
// hosting already compresses at the edge.
// You can pass additional config via defineConfig({ vite: { ... }, etc... }) if needed.
import { defineConfig } from "@lovable.dev/vite-tanstack-config";
import { VitePWA } from "vite-plugin-pwa";

// On Vercel, old project settings may still point at the previous backend. Force this
// project's Lovable Cloud URL and publishable (public) key so the Vercel site uses the same data.
if (process.env["VERCEL"]) {
  const url = "https://c--a5c7ea51-a251-4194-b7d7-7f551adc298a-prod.lovable.cloud";
  const key = "sb_publishable_-t04DxbswR70libqOy4DZQ_4NlhoXQM";
  process.env["VITE_SUPABASE_URL"] = url;
  process.env["VITE_SUPABASE_PUBLISHABLE_KEY"] = key;
  process.env["VITE_SUPABASE_PROJECT_ID"] = "rqexyuoxoqnnmwacihbk";
  process.env["VITE_HOSTED_ON_VERCEL"] = "1";
  process.env["SUPABASE_URL"] = url;
  process.env["SUPABASE_PUBLISHABLE_KEY"] = key;
}

export default defineConfig({
  tanstackStart: {
    // Redirect TanStack Start's bundled server entry to src/server.ts (our SSR error wrapper).
    server: { entry: "server" },
  },
  plugins: [
    VitePWA({
      registerType: "autoUpdate",
      injectRegister: null,
      devOptions: { enabled: false },
      filename: "sw.js",
      // Vercel serves the client from .vercel/output/static, so the service worker must land there.
      ...(process.env["VERCEL"] ? { outDir: ".vercel/output/static" } : {}),
      manifest: false,
      workbox: {
        globPatterns: ["**/*.{js,mjs,css,woff2,png,svg,ico,webp,jpg,webmanifest}"],
        globIgnores: ["**/server/**", "**/shikijs__langs*", "**/mermaid+uuid*", "**/cytoscape*"],
        maximumFileSizeToCacheInBytes: 6 * 1024 * 1024,
        cleanupOutdatedCaches: true,
        clientsClaim: true,
        skipWaiting: true,
        navigateFallback: null,
        runtimeCaching: [
          {
            urlPattern: ({ request, url }) =>
              request.mode === "navigate" &&
              !url.pathname.startsWith("/~oauth") &&
              !url.pathname.startsWith("/api/"),
            handler: "NetworkFirst",
            options: {
              cacheName: "nf-pages",
              networkTimeoutSeconds: 4,
              expiration: { maxEntries: 150 },
              cacheableResponse: { statuses: [200] },
            },
          },
          {
            urlPattern: ({ url }) => url.origin === "https://i.ytimg.com",
            handler: "StaleWhileRevalidate",
            options: {
              cacheName: "nf-covers",
              expiration: { maxEntries: 600, maxAgeSeconds: 60 * 60 * 24 * 30 },
              cacheableResponse: { statuses: [0, 200] },
            },
          },
          {
            urlPattern: ({ url }) =>
              url.origin === "https://fonts.googleapis.com" ||
              url.origin === "https://fonts.gstatic.com",
            handler: "StaleWhileRevalidate",
            options: {
              cacheName: "nf-fonts",
              expiration: { maxEntries: 40, maxAgeSeconds: 60 * 60 * 24 * 365 },
              cacheableResponse: { statuses: [0, 200] },
            },
          },
        ],
      },
    }),
  ],
});
