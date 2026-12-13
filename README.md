# Museum of Frappe & ERPNext

Every year of Frappe and ERPNext, from the first commit in June 2011 to today, still running on the stack it shipped with. Pick a year, log in, look around.

This repository holds the recipes that rebuild each year, the curator that wakes and sleeps them, and the `museum` Frappe app that is the front door.

Status: all sixteen years are built, each with a `STACK.md`. They run under the proot runner ([proot/README.md](proot/README.md)), which runs each year as an ordinary user, without nspawn or Docker. Not built yet: the nspawn and Docker runners, the curator, and the `museum` app. Start with [SPEC.md](SPEC.md).

| Spec | What it covers |
|---|---|
| [SPEC.md](SPEC.md) | What the museum is, the decisions behind it, and how the pieces fit |
| [specs/year-recipe.md](specs/year-recipe.md) | The contract every year's folder follows, and its two runners |
| [specs/years.md](specs/years.md) | The sixteen exhibits: versions and period stack for each year |
| [specs/evidence.md](specs/evidence.md) | The period stack, year by year, with the repository files that prove each fact |
| [specs/year-2011.md](specs/year-2011.md) | The first exhibit to build, in detail |
| [specs/curator.md](specs/curator.md) | Waking, sleeping, resetting and queueing years |
| [specs/routing.md](specs/routing.md) | Serving every year under `/<year>/` from one host |
| [specs/museum-app.md](specs/museum-app.md) | The front door: a Frappe app |
| [specs/hosting.md](specs/hosting.md) | Frappe Cloud v2 as the build and run host; running on a Mac |
| [specs/seed.md](specs/seed.md) | Chronos Trading Co., the shop that lives in every year |
