# Routing

One host, one nginx, one path per year.

## Rules

- `/` and `/assets/…`, `/api/…` of the app go to the `museum` app.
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

## The corner prints

Every year's pages carry one piece of the museum: a small stack of prints in the bottom-right corner. The top print is the next year; taking it moves you there. Next to it are a button back to the previous year and a button back to the pile. Keys: `]` next, `[` previous, `Esc` the pile.

- nginx injects it into each year's HTML responses: `sub_filter '</body>' '<script src="/assets/museum/corner.js" defer></script></body>';` with `sub_filter_once on;` and `proxy_set_header Accept-Encoding "";` so the response is not compressed before the filter sees it. `sub_filter_types text/html;`.
- `corner.js` is one self-contained file from the `museum` app: no framework, no dependency on the page's own jQuery or CSS. It draws into a shadow root so period styles cannot reach it, and reads the year from `location.pathname`.
- It runs in the visitor's modern browser, so modern JS is fine; only the page around it is old. It must not touch the page's globals or listen to keys while focus is in an input.
- Moving to another year is a plain navigation to `/<year>/`; if that year is asleep, routing sends the visitor to `/travel/<year>` as above.
- The prints are small screenshots from `seed.md`'s capture step, served from `/assets/museum/prints/<year>-desk.webp`.

## Later

A domain replaces the IP. Paths stay as they are.
