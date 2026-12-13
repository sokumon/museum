# The museum app

A Frappe app named `museum`, installed on a modern Frappe site that is the front door at `/`. It is the design from the Sketch `museum` prototype, made real.

## Pages

| Route | Page | Data |
|---|---|---|
| `/` | "Frappe and ERPNext, as they were in 2011." On arrival the year rolls back from the present to 2011 over real commits and lands on the first commit. Then the ruler fades in underneath: sixteen marks, drag or click or arrow keys, and the headline year follows it. Under the ruler, the era and one sentence about the year, and one button: Step into 2011. Clicking the headline year rolls it again. **No screenshot or preview of any year is shown here.** | years, commit samples |
| `/travel/<year>` | Travelling (the years roll back, the year's real processes start in order), Arrived ("Welcome to 2011.", the login, Step inside — no preview of the screen), Queued, Couldn't start. | curator `travel`, `status` |
| `/stack/<year>` | "What ran in 2014." Request path, processes, dependencies, with evidence. | `STACK.md` per year |
| `/timeline` | Sixteen years as a list. | years |
| `/about` | How the museum works. | static |

The year's own UI is seen for the first time when you step inside: that is the reveal, so nothing before it shows the screen. Inside a year, the mini ruler (see `routing.md`) moves to any other year, or leaves the museum.

No toolbar. Each page has one way back: an arrow in the corner, or Esc.

## Data

- **Museum Year** (DocType): year, era name, frappe ref, erpnext ref, note, status mirror. Filled from `years/*/STACK.md` by a sync command.
- **Commit samples:** a JSON file per year generated from the two repos (count of non-merge commits, a handful of real messages).
- **Live state:** never stored; read from the curator on each request, cached for two seconds.

## API

Whitelisted methods that forward to the curator socket: `museum.api.travel(year)`, `museum.api.status(year=None)`. Guests may call them; they are rate-limited per IP.

## Frontend

Vue 3 + frappe-ui, served by the app as a single page at `/`. Semantic tokens only, light and dark themes, the keyframes and components from the prototype (`YearFlip`, `YearRuler`, `StackPanel`, `CommitTicker`). The mini ruler is a separate plain-JS file, `corner.js`.
