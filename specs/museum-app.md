# The museum app

A Frappe app named `museum`, installed on a modern Frappe site that is the front door at `/`. It is the design from the Sketch `museum` prototype, made real.

## Pages

| Route | Page | Data |
|---|---|---|
| `/` | Home: "Frappe and ERPNext, as they were in 2011." The year rolls back from the present to 2011 over real commits, landing on the first commit. One sentence, one button. | commit samples |
| `/machine` | The time machine: "Take me to 2011." A ruler of sixteen year marks under the headline; the year flips as you move. Travel, or look under the hood. | years, curator status |
| `/travel/<year>` | Travelling (the years roll back, the year's real processes start in order), Arrived, Queued, Couldn't start. | curator `travel`, `status` |
| `/stack/<year>` | "What ran in 2014." Request path, processes, dependencies, with evidence. | `STACK.md` per year |
| `/timeline` | Sixteen years as a list. | years |
| `/about` | How the museum works. | static |

No toolbar. Each page has one way back: an arrow in the corner, or Esc.

## Data

- **Museum Year** (DocType): year, era name, frappe ref, erpnext ref, note, status mirror. Filled from `years/*/STACK.md` by a sync command.
- **Commit samples:** a JSON file per year generated from the two repos (count of non-merge commits, a handful of real messages).
- **Live state:** never stored; read from the curator on each request, cached for two seconds.

## API

Whitelisted methods that forward to the curator socket: `museum.api.travel(year)`, `museum.api.status(year=None)`. Guests may call them; they are rate-limited per IP.

## Frontend

Vue 3 + frappe-ui, served by the app as a single page at `/`. Semantic tokens only, light and dark themes, the keyframes and components from the prototype (`YearFlip`, `YearRuler`, `StackPanel`, `EraWindow`, `CommitTicker`).
