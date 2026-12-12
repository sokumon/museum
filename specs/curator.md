# Curator

A small root-owned host service that is the only thing allowed to start, stop or reset a year. The `museum` app and nginx ask it; they never touch containers.

## API

A unix socket at `/run/museum/curator.sock`, HTTP + JSON. Group-readable by the app's user and nginx.

| Call | Does | Returns |
|---|---|---|
| `GET /status` | All years | `[{year, state, visitors, last_seen}]` |
| `GET /status/<year>` | One year | `{year, state, position?}` |
| `POST /travel/<year>` | Wake the year if needed, or queue the visitor | `{state, position?}` |
| `GET /awake/<year>` | For nginx `auth_request`: 204 if awake, 404 if not | none |
| `POST /reset/<year>` | Stop, restore pristine state, leave asleep | `{state}` |

`state` is one of `asleep`, `waking`, `awake`, `queued`, `sleeping`, `broken`.

## Rules

- **Wake:** `machinectl start museum-<year>` (or the Docker runner locally), then poll the year's `health` until it passes or 90 seconds elapse; then `awake`, or `broken` with the last log lines.
- **Visitors:** a visitor is a browser cookie. nginx reports each proxied request for a year to the curator (via the `auth_request` call), which updates `last_seen`.
- **Sleep:** a year with no request for 15 minutes is powered off and reset.
- **Cap:** at most `MUSEUM_CAP` years awake (default 4 on a 4 vCPU / 15 GB host). A traveller to a sleeping year when the cap is reached is queued; the longest-idle awake year is put to sleep first if it has had no request for 5 minutes.
- **Reset:** on every cold start and nightly at 03:00 server time: replace `/var/lib/museum/<year>/state` with `pristine`.
- **Limits:** each year's unit gets `MemoryMax` and `CPUQuota` from `curator.toml`, so one year can't starve the host.

## Shape

One small Python file with no dependencies beyond the standard library, a systemd unit, and a `curator.toml` listing years, ports and limits. It shells out to `machinectl` and `systemctl`.
