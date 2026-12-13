import { fileURLToPath } from 'node:url'
import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'

// The front door: home, travel. Built to dist/ and served by nginx at /.
export default defineConfig({
  plugins: [vue()],
  resolve: { alias: { 'sketch:variants': fileURLToPath(new URL('./src/shims/variants.ts', import.meta.url)) } },
  build: { outDir: 'dist', emptyOutDir: true },
})
