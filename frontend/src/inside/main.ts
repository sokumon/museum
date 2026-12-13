import { createApp } from 'vue'
import Island from './Island.vue'
import css from './inside.css?inline'

// nginx adds this script to every HTML page a year serves. It reads the year
// from the path (/2016/…), and draws the island and the wall label over the
// period app in a shadow root, touching none of the page's globals.
const year = Number(location.pathname.match(/^\/(20\d\d)(\/|$)/)?.[1])

// Pages in frames (old print previews, report iframes) get no island of their own.
if (year && window.top === window && !document.querySelector('museum-island')) {
  // A shadow root cannot declare fonts; the document can.
  const face = document.createElement('style')
  face.textContent = ['InterVar', 'Inter'].map((f) => `@font-face{font-family:'${f}';font-weight:100 900;font-display:swap;src:url('/inside/Inter.var.woff2') format('woff2')}`).join('')
  document.head.appendChild(face)

  const host = document.createElement('museum-island')
  host.setAttribute('style', 'position:fixed;inset:0;z-index:2147483647;pointer-events:none;display:block')
  const root = host.attachShadow({ mode: 'open' })
  const style = document.createElement('style')
  style.textContent = css
  const mount = document.createElement('div')
  root.append(style, mount)
  document.body.appendChild(host)
  createApp(Island, { year }).mount(mount)
}
