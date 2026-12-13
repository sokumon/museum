// One exhibit per year: the last stable release of Frappe and ERPNext that year.
// 2011 is the exception: the very first commits, 8 June 2011.
// Versions come from the real release tags. Stacks are the period stack each
// year's compose file reproduces.

export type Status = 'live' | 'asleep' | 'building'

export type Year = {
  year: number
  era: string
  frappe: string
  erpnext: string
  released: string
  stack: string[]
  note: string
  status: Status
  visitors: number
}

export const YEARS: Year[] = [
  {
    year: 2011, era: 'WebNotes', frappe: 'd9404210e4', erpnext: 'c1e6e4c752', released: '2011-06-08',
    stack: ['CentOS 6', 'Apache 2.2 · CGI', 'Python 2.6', 'MySQL 5.1'],
    note: 'The first commit. Every page is a CGI script, and the whole ERP fits in one folder.',
    status: 'live', visitors: 3,
  },
  {
    year: 2012, era: 'wnframework', frappe: '00b25a6e4', erpnext: '6072a682b', released: '2012-12-31',
    stack: ['CentOS 6', 'Apache 2.2 · CGI', 'Python 2.7', 'MySQL 5.1'],
    note: 'Still no release tags. ERPNext grows its own modules while the framework stays CGI.',
    status: 'asleep', visitors: 0,
  },
  {
    year: 2013, era: 'v3', frappe: 'v3.4.2', erpnext: 'v3.4.3', released: '2013-12-31',
    stack: ['Apache 2.2 · mod_wsgi', 'Python 2.7', 'MySQL 5.5'],
    note: 'The first tagged release. CGI is gone: webnotes becomes a Werkzeug WSGI app.',
    status: 'asleep', visitors: 0,
  },
  {
    year: 2014, era: 'v4', frappe: 'v4.9.2', erpnext: 'v4.15.4', released: '2014-12-31',
    stack: ['nginx', 'gunicorn', 'Celery', 'Redis', 'MariaDB 10.0', 'Supervisor'],
    note: 'Frappe becomes an app framework and ERPNext an app on it. MariaDB and Celery arrive.',
    status: 'asleep', visitors: 0,
  },
  {
    year: 2015, era: 'v6', frappe: 'v6.16.4', erpnext: 'v6.15.1', released: '2015-12-31',
    stack: ['nginx', 'gunicorn', 'Celery', 'Redis', 'socket.io', 'MariaDB 10.0'],
    note: 'Two majors in one year, v5 and v6. Realtime arrives with a Node socket.io server.',
    status: 'asleep', visitors: 0,
  },
  {
    year: 2016, era: 'v7', frappe: 'v7.2.5', erpnext: 'v7.2.5', released: '2016-12-30',
    stack: ['nginx', 'gunicorn', 'Celery', 'Redis', 'socket.io', 'MariaDB 10.1'],
    note: 'RQ replaces Celery for background jobs.',
    status: 'asleep', visitors: 0,
  },
  {
    year: 2017, era: 'v10', frappe: 'v10.0.5', erpnext: 'v10.0.4', released: '2017-12-28',
    stack: ['nginx', 'gunicorn', 'RQ', 'Redis', 'socket.io', 'MariaDB 10.2'],
    note: 'Three majors in one year: v8, v9 and v10. PyMySQL replaces MySQL-python.',
    status: 'asleep', visitors: 0,
  },
  {
    year: 2018, era: 'v11', frappe: 'v11.0.3', erpnext: 'v11.0.3', released: '2018-09-26',
    stack: ['nginx', 'gunicorn', 'RQ', 'Redis', 'socket.io', 'MariaDB 10.2'],
    note: 'Python 3 support lands next to Python 2. Assets build with rollup.',
    status: 'asleep', visitors: 0,
  },
  {
    year: 2019, era: 'v12', frappe: 'v12.1.0', erpnext: 'v12.3.1', released: '2019-12-20',
    stack: ['nginx', 'gunicorn', 'RQ', 'Redis', 'Node 12', 'Python 3.6', 'MariaDB 10.3'],
    note: 'MariaDB 10.3 and Postgres in CI. Python 2 and 3 side by side.',
    status: 'live', visitors: 1,
  },
  {
    year: 2020, era: 'v12', frappe: 'v12.13.0', erpnext: 'v12.16.2', released: '2020-12-31',
    stack: ['nginx', 'gunicorn', 'RQ', 'Redis', 'Node 12', 'Python 3.7', 'MariaDB 10.3'],
    note: 'No new major. A year of polish on v12.',
    status: 'asleep', visitors: 0,
  },
  {
    year: 2021, era: 'v13', frappe: 'v13.17.1', erpnext: 'v13.17.0', released: '2021-12-23',
    stack: ['nginx', 'gunicorn', 'RQ', 'Redis', 'Node 14', 'Python 3.8', 'MariaDB 10.3'],
    note: 'Python 2 is dropped. Workspaces arrive.',
    status: 'asleep', visitors: 0,
  },
  {
    year: 2022, era: 'v14', frappe: 'v14.21.0', erpnext: 'v14.11.1', released: '2022-12-27',
    stack: ['nginx', 'gunicorn', 'RQ', 'Redis', 'Node 16', 'Python 3.10', 'MariaDB 10.6'],
    note: 'Python 3.10, MariaDB 10.6, esbuild and Vue 3.',
    status: 'asleep', visitors: 0,
  },
  {
    year: 2023, era: 'v15', frappe: 'v15.7.0', erpnext: 'v15.8.3', released: '2023-12-28',
    stack: ['nginx', 'gunicorn', 'RQ', 'Redis', 'Node 18', 'Python 3.11', 'MariaDB 10.6'],
    note: 'A redesigned desk and the frappe-ui era. Realtime moves to realtime/.',
    status: 'asleep', visitors: 0,
  },
  {
    year: 2024, era: 'v15', frappe: 'v15.51.0', erpnext: 'v15.47.1', released: '2024-12-26',
    stack: ['nginx', 'gunicorn', 'RQ', 'Redis', 'Node 18', 'Python 3.11', 'MariaDB 10.6'],
    note: 'No new major. v15 matures.',
    status: 'asleep', visitors: 0,
  },
  {
    year: 2025, era: 'v15', frappe: 'v15.94.0', erpnext: 'v15.93.1', released: '2025-12-30',
    stack: ['nginx', 'gunicorn', 'RQ', 'Redis', 'Node 20', 'Python 3.12', 'MariaDB 10.6'],
    note: 'No new major. The longest-lived release line so far.',
    status: 'asleep', visitors: 0,
  },
  {
    year: 2026, era: 'v16', frappe: 'v16.65.0', erpnext: 'v16.63.0', released: '2026-12-09',
    stack: ['nginx', 'Frappe runner', 'Redis', 'Node 24', 'Python 3.14', 'MariaDB 11'],
    note: 'One process runs it all: frappe.runner on uvicorn, with jobs as threads.',
    status: 'live', visitors: 2,
  },
]

export const FIRST = YEARS[0].year
export const LAST = YEARS[YEARS.length - 1].year
export const CAPACITY = 4

export const byYear = (y: number) => YEARS.find((x) => x.year === y) ?? YEARS[0]
export const liveYears = () => YEARS.filter((y) => y.status === 'live' || y.status === 'building')

export const statusLabel = (s: Status) =>
  ({ live: 'Open', asleep: 'Asleep', building: 'Waking up' })[s]
export const statusTheme = (s: Status) =>
  ({ live: 'green', asleep: 'gray', building: 'amber' })[s] ?? 'gray'

export const COMPANY = 'Chronos Trading Co.'
