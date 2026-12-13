import frappeUIPreset from 'frappe-ui/tailwind'

// Only the classes the island and the wall label use (vite.inside.config.ts).
export default {
  presets: [frappeUIPreset],
  content: [
    './src/inside/**/*.{vue,ts}',
    './src/components/{DockRuler,RulerTape,YearPlacard}.vue',
    './node_modules/frappe-ui/src/components/Button/**/*.{vue,ts}',
  ],
}
