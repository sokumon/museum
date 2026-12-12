# Museum of Frappe & ERPNext: specification

## What it is

A public website where anyone can travel to any year from 2011 to 2026 and use Frappe and ERPNext exactly as they were that year: the code of that year, on the operating system, Python, database and servers it ran on. No install. Log in as `Administrator` / `admin`, poke around, and everything you change is undone later.

The museum celebrates the stack as much as the product. Every year shows what ran when you clicked something, and where each fact came from.

## Decisions

These are settled. Change them only deliberately, and update this list when you do.

1. **The axis is years, not versions.** Sixteen exhibits, 2011 to 2026.
2. **Each year is the last stable release of that year.** 2011 is the very first commits: frappe `d9404210e4`, erpnext `c1e6e4c752`, both 8 June 2011.
3. **Authenticity order.** Use the authentic period component. If it can no longer be found or run, use the closest working version. If nothing close exists, write a small faithful replica (like a `serve.py` standing in for Apache CGI). Every substitute is labelled in the year's `STACK.md` and in the UI.
4. **One recipe per year, two runners.** A year is a plain shell recipe that runs inside a period Linux root filesystem. On the server it runs under `systemd-nspawn`; on a Mac or a normal Linux laptop it runs under Docker Compose. Same recipe, same result. See [specs/year-recipe.md](specs/year-recipe.md).
5. **Every year boots ready to explore** with the same fictional shop, Chronos Trading Co. See [specs/seed.md](specs/seed.md).
6. **Shared login, nothing permanent.** `Administrator` / `admin` everywhere. A year resets to its seed on every cold start and every night.
7. **Hosted, no install.** Years wake when visited and sleep when idle. A cap limits how many are awake at once; extra visitors queue. See [specs/curator.md](specs/curator.md).
8. **One path per year.** `/<year>/`, never subdomains, even once there is a domain. See [specs/routing.md](specs/routing.md).
9. **The front door is a Frappe app called `museum`.** It owns the home page, the time machine, the timeline and the stack pages. It never controls containers directly; it asks the curator. See [specs/museum-app.md](specs/museum-app.md).
10. **Built and hosted on Frappe Cloud v2.** Development happens on the v2 VM itself. See [specs/hosting.md](specs/hosting.md).
11. **The design lives in Sketch** (the `museum` prototype) and is ported into the app: type-led pages, frappe-ui tokens only, no toolbar, the year as the hero.

## Architecture

```
                 visitor
                    │  http://host/            http://host/2011/
                    ▼
               ┌─────────┐
               │  nginx  │  :80   /         → museum app
               └────┬────┘        /<year>/  → that year's port (or the waiting room)
          ┌─────────┴──────────┐
          ▼                    ▼
   ┌─────────────┐      ┌──────────────┐  one per year, asleep until visited
   │ museum app  │      │ museum-2011  │  :9011  nspawn container, period rootfs
   │ (Frappe)    │      │ museum-2014  │  :9014
   └──────┬──────┘      │ …            │
          │ unix socket └──────▲───────┘
          ▼                    │ machinectl start / poweroff
   ┌─────────────┐             │
   │  curator    │─────────────┘  root-owned host service
   └─────────────┘
```

- Years bind only to `127.0.0.1:90YY` (2011 → 9011). Nothing but nginx is public.
- The curator is the only thing with power over years. The app talks to it over a unix socket with a tiny API: `travel(year)`, `status(year)`, `status()`.
- nginx asks the curator, through `auth_request`, whether a year is awake before proxying; if not, it serves the app's travel page, which wakes it.

## Repository layout

```
museum/
  SPEC.md
  specs/                  # these documents
  years/
    2011/
      base                # the period OS image, e.g. centos:6
      provision.sh        # the recipe, runs inside the rootfs
      setup.sh            # nspawn runner: builds /var/lib/machines/museum-2011
      Dockerfile          # Docker runner: FROM base, COPY, RUN provision.sh
      museum-2011.nspawn  # nspawn settings
      health              # how to tell it is awake: a URL and expected text
      patches/            # labelled period fixes, only where unavoidable
      STACK.md            # the plaque: what runs, and the evidence for each fact
    2012/ …
  lib/                    # shared shell: fetch rootfs, load seed, reset, logging
  seed/                   # Chronos Trading Co., per period of the data model
  curator/                # the host service
  nginx/                  # the front config
  apps/museum/            # the Frappe app
  compose.yaml            # Docker runner: every year as a service, for local use
```

## Build order

1. 2011 on the server, end to end: recipe, nspawn runner, port 9011, reachable at `/2011/` behind nginx, reset working.
2. The same 2011 recipe under Docker Compose on a Mac.
3. The curator: wake on visit, sleep on idle, cap and queue, nightly reset.
4. The `museum` app with the Sketch design, talking to the curator.
5. 2026, the other end of the axis, to prove the modern path.
6. The years in between, one at a time, each with its `STACK.md`.

## Out of scope

- Data that persists between visits or accounts per visitor.
- Upgrading data from one year to the next. Each year has its own seed.
- Anything outside Frappe and ERPNext (other apps, Frappe HR, etc.), for now.
