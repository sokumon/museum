# The museum app

A Frappe app named `museum`, installed on a modern Frappe site that is the front door at `/`. It is the design from the Sketch `museum` prototype, made real.

## Pages

| Route | Page | Data |
|---|---|---|
| `/` | The pile: a stack of prints, one per year, 2011 on top. Flick the top print away (drag, or ← →) to see the next year; it slides under the pile. Click a print, or Enter, to step into that year. Each print has the year's screen, a handwritten caption and an orange date stamp. | years, prints |
| `/machine` | The time machine: "Take me to 2011." A ruler of sixteen year marks under the headline; the year flips as you move. Travel, or look under the hood. | years, curator status |
| `/travel/<year>` | Travelling (the years roll back, the year's real processes start in order), Arrived, Queued, Couldn't start. | curator `travel`, `status` |
| `/stack/<year>` | "What ran in 2014." Request path, processes, dependencies, with evidence. | `STACK.md` per year |
| `/timeline` | Sixteen years as a list. | years |
| `/about` | How the museum works. | static |

Inside a year, the corner prints (see `routing.md`) move to the next or previous year, or back to the pile.

No toolbar. Each page has one way back: an arrow in the corner, or Esc.

## Data

- **Museum Year** (DocType): year, era name, frappe ref, erpnext ref, note, status mirror. Filled from `years/*/STACK.md` by a sync command.
- **Commit samples:** a JSON file per year generated from the two repos (count of non-merge commits, a handful of real messages).
- **Live state:** never stored; read from the curator on each request, cached for two seconds.

## API

Whitelisted methods that forward to the curator socket: `museum.api.travel(year)`, `museum.api.status(year=None)`. Guests may call them; they are rate-limited per IP.

## Frontend

Vue 3 + frappe-ui, served by the app as a single page at `/`. Semantic tokens only, light and dark themes, the keyframes and components from the prototype (`Photo`, `YearFlip`, `YearRuler`, `StackPanel`, `EraWindow`, `CommitTicker`). The corner prints are a separate plain-JS file, `corner.js`.
