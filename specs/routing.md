# Routing

One host, one nginx, one path per year.

## Rules

- `/`, `/assets/…` and `/inside/…` are the front door: the static build of `frontend/` (`npm run build`), with its own routes such as `/travel/<year>` falling back to `index.html`.
- `/<year>/…` for 2011–2026 goes to `127.0.0.1:90YY`, with the `/<year>` prefix stripped, after an `auth_request` to the curator's `/awake/<year>`.
- If the year is not awake, nginx serves the app's travel page for that year (`/travel/<year>`), which calls `travel` and redirects back when the year is awake.

```nginx
map $year $year_port { default 0; ~^20(?<yy>\d\d)$ 90$yy; }   # 2011 → 9011

location ~ ^/(?<year>20(1[1-9]|2[0-6]))/(?<rest>.*)$ {
    auth_request /_awake/$year;                 # curator: 204 awake, 404 asleep
    error_page 401 403 404 = /travel/$year;     # asleep: the app's travel page wakes it
    proxy_pass http://127.0.0.1:$year_port/$rest$is_args$args;
    proxy_cookie_path / /$year/;
    proxy_redirect / /$year/;
}
```

## What each year may need

Frappe has assumed it lives at `/` for most of its history. Per year, in this order:

1. **Nothing.** Relative URLs and path-less cookies (2011, 2012) work with the proxy above.
2. **nginx only.** `proxy_redirect`, `proxy_cookie_path`, and `sub_filter` to rewrite absolute `/assets/`, `/api/`, `/app/`, `/desk` links in HTML and JS responses.
3. **A labelled patch.** When absolute paths are built in JavaScript at run time, patch the year's code to read a base path. Record it in `patches/` and in `STACK.md`.

Cookies from different years must not collide: every year's cookies are scoped to `/<year>/` by `proxy_cookie_path`, and session cookie names stay as the year set them.

## The island

Every year's pages carry the museum's layer: the island at the bottom centre and the wall label at the bottom left, the same components as the prototype's inside screen (`DockRuler`, `YearPlacard`). Closed, the island is `‹ year ›`; open, it is the ruler with "Back to museum". The label starts folded, except on a walk-through. Keys: `→` or `]` next year, `←` or `[` previous year, `Esc` closes the ruler or leaves. It ignores keys while focus is in an input or one of the year's own dialogs.

- nginx injects it into each year's HTML responses with `nginx/inside.conf`: `sub_filter '</body>' '<script src="/inside/inside.js" defer></script></body>';`. Every year's location clears `Accept-Encoding`, so the response is not compressed before the filter sees it.
- `inside.js` is one self-contained file built from `frontend/src/inside/` (`vite.inside.config.ts`), with no dependency on the page's own jQuery or CSS. It draws into a shadow root so period styles cannot reach it, converts rem to px so a period root font size cannot resize it, reads the year from `location.pathname`, and touches none of the page's globals; only the Inter `@font-face` goes in the document. It runs in the visitor's modern browser, so modern JS is fine; only the page around it is old.
- Going to another year is a plain navigation to `/<year>/`; if that year is asleep, routing sends the visitor to `/travel/<year>` as above. The walk-through flag and the last year visited live in `sessionStorage`, which the front door and the years share as one origin.

## Later

A domain replaces the IP. Paths stay as they are.
