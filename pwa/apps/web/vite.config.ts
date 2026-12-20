/// <reference types="vitest/config" />
import react from '@vitejs/plugin-react';
import { defineConfig } from 'vite';
import { VitePWA } from 'vite-plugin-pwa';

export default defineConfig({
  plugins: [
    react(),
    VitePWA({
      registerType: 'prompt',
      injectRegister: false,
      includeAssets: ['icon.svg', 'apple-touch-icon.png'],
      manifest: {
        id: '/',
        name: 'FORGE — Fuerza, rendimiento y recuperación',
        short_name: 'FORGE',
        description: 'Entrenamiento de fuerza, cardio, fútbol y recuperación.',
        lang: 'es',
        start_url: '/home',
        scope: '/',
        display: 'standalone',
        orientation: 'portrait',
        background_color: '#101817',
        theme_color: '#101817',
        categories: ['health', 'fitness', 'sports'],
        // Long-press on the installed icon (Android; iOS ignores them).
        shortcuts: [
          { name: 'Entrenamiento de hoy', short_name: 'Hoy', url: '/today', icons: [{ src: '/icon-192.png', sizes: '192x192' }] },
          { name: 'Check-in de recuperación', short_name: 'Check-in', url: '/recovery', icons: [{ src: '/icon-192.png', sizes: '192x192' }] },
          { name: 'Registrar peso', short_name: 'Peso', url: '/home?weight=1', icons: [{ src: '/icon-192.png', sizes: '192x192' }] },
        ],
        icons: [
          { src: '/icon-192.png', sizes: '192x192', type: 'image/png' },
          { src: '/icon-512.png', sizes: '512x512', type: 'image/png' },
          { src: '/icon-maskable-512.png', sizes: '512x512', type: 'image/png', purpose: 'maskable' },
          { src: '/icon.svg', sizes: 'any', type: 'image/svg+xml' },
        ],
      },
      workbox: {
        // The app shell and hashed assets are precached; API data is cached by
        // the app itself (persisted query cache + offline mutation queue).
        globPatterns: ['**/*.{js,css,html,svg,png,woff2}'],
        navigateFallback: '/index.html',
        navigateFallbackDenylist: [/^\/api\//, /^\/mcp$/, /^\/\.well-known\//, /^\/oauth\/(token|register|revoke)$/],
        cleanupOutdatedCaches: true,
        // Web Push handlers (push, notificationclick) live in public/push-sw.js.
        importScripts: ['/push-sw.js'],
      },
    }),
  ],
  server: {
    port: 5180,
    proxy: {
      '/api': { target: 'http://localhost:3000', changeOrigin: false },
      // MCP and OAuth for other assistants (/oauth/authorize is a page of the app).
      '^/(mcp|\\.well-known/oauth-.*|oauth/(token|register|revoke))$': { target: 'http://localhost:3000', changeOrigin: false },
    },
  },
  preview: { port: 5180, proxy: { '/api': { target: 'http://localhost:3000' } } },
  build: { target: 'es2022', sourcemap: false, chunkSizeWarningLimit: 700 },
  test: { environment: 'jsdom' },
});
