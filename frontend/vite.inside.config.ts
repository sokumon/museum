import { fileURLToPath } from 'node:url'
import { defineConfig, type Plugin } from 'vite'
import vue from '@vitejs/plugin-vue'
import tailwind from 'tailwindcss'
import autoprefixer from 'autoprefixer'

// The island and the wall label, as one script that nginx adds to every
// year's pages (specs/routing.md, "The mini ruler"). It draws into a shadow
// root, so the period CSS and the museum's CSS never meet.

// Old pages set their own root font size (Bootstrap 3 uses 10px), and rem
// follows it even inside a shadow root. Pixels keep the island one size.
const remToPx = {
  postcssPlugin: 'museum-rem-to-px',
  Declaration(d: { value: string }) {
    if (d.value.includes('rem')) d.value = d.value.replace(/(-?\d*\.?\d+)rem\b/g, (_, n) => `${+(Number(n) * 16).toFixed(3)}px`)
  },
}
// Tokens are declared on :root, which a shadow root has none of.
const rootToHost = {
  postcssPlugin: 'museum-root-to-host',
  Rule(r: { selector: string }) {
    r.selector = r.selector.replace(/:root\b/g, ':host').replace(/(^|,\s*)(html|body)(?=\s*(,|$|\{))/g, '$1:host')
  },
}

export default defineConfig({
  base: '/inside/',
  // Inter, served beside the script; a library build would inline it.
  publicDir: 'node_modules/frappe-ui/src/fonts/Inter',
  plugins: [vue() as Plugin],
  resolve: {
    alias: [
      { find: 'sketch:variants', replacement: fileURLToPath(new URL('./src/shims/variants.ts', import.meta.url)) },
      // Only Button is drawn here; skip the rest of the library.
      { find: /^frappe-ui$/, replacement: fileURLToPath(new URL('./src/inside/frappe-ui-lite.ts', import.meta.url)) },
    ],
  },
  define: { 'process.env.NODE_ENV': '"production"' },
  css: {
    postcss: {
      plugins: [
        tailwind({ config: fileURLToPath(new URL('./tailwind.inside.config.js', import.meta.url)) }),
        remToPx,
        rootToHost,
        autoprefixer(),
      ],
    },
  },
  build: {
    outDir: 'dist/inside',
    emptyOutDir: true,
    lib: { entry: 'src/inside/main.ts', formats: ['iife'], name: 'museumInside', fileName: () => 'inside.js' },
  },
})
