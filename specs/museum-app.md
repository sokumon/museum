# The museum app

A Frappe app named `museum`, installed on a modern Frappe site that is the front door at `/`. It is the design from the Sketch `museum` prototype, made real.

## Pages

| Route | Page | Data |
|---|---|---|
| `/` | "Frappe and ERPNext, as they were in 2011." On arrival the year rolls back from the present to 2011 over real commits and lands on the first commit. Under it, a short look back: "Frappe has been building user interfaces since 2011: forms, lists, reports and a whole desk, redrawn every few years. This is a look back…". Beside the text stands a vertical ruler, 2011 at the top and today at the bottom. The marks stay still and one marker slides between them, so the opening roll reads as one motion climbing to 2011. The first year of each era is a chapter: a longer mark with the year and the era's name. Other years show their label on hover. Drag, click or arrow keys pick a year and the headline follows. Once the roll lands, one button fades in: Step into 2011. No per-year summary on this page. On phones the ruler lies horizontal under the text. Clicking the headline year rolls it again. **No screenshot or preview of any year is shown here.** | years, commit samples |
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

Vue 3 + frappe-ui, served by the app as a single page at `/`. Semantic tokens only, light and dark themes, the keyframes and components from the prototype (`YearFlip`, `YearRuler`, `StackPanel`, `CommitTicker`). The island over each year is a separate self-contained script, `inside.js` (see routing.md, "The island").
