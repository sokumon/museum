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

## Later

A domain replaces the IP. Paths stay as they are.
