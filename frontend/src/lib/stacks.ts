// The stack, for nerds: how a request travels through each year, what runs,
// and what is pinned. Every value comes from the repos' own files at that
// year's snapshot (install docs, conf files, requirements, setup.py,
// pyproject.toml, package.json, CI configs). "inferred" marks a value the
// repos imply but do not state.

export type Hop = { name: string; version: string; note: string; via?: string }
export type Proc = { cmd: string; version: string; listen: string; role: string }
export type Stack = {
  os: string
  python: string
  db: string
  node: string
  hops: Hop[]
  procs: Proc[]
  deps: string[]
  build: string
  source: string
  inferred?: string
}

const browser: Hop = { name: 'browser', version: '', note: 'you', via: 'HTTP' }

const cgiYear = (o: { os: string; build: string; cache?: string; source: string; inferred?: string }): Stack => ({
  os: o.os,
  python: '2.x',
  db: 'MySQL 5.1',
  node: '—',
  hops: [
    browser,
    { name: 'httpd', version: '2.2', note: 'Apache with mod_cgi and mod_rewrite', via: 'fork + exec, one per request' },
    { name: 'index.cgi', version: 'python 2.x', note: 'a fresh interpreter for every click', via: 'MySQLdb over a unix socket' },
    { name: 'mysqld', version: '5.1', note: 'ERPNext’s own seed was dumped from 5.1.54 Percona' },
  ],
  procs: [
    { cmd: 'httpd', version: '2.2', listen: ':80', role: 'serves files, forks a CGI per request' },
    { cmd: 'python index.cgi', version: '2.x', listen: '—', role: 'lives for one request, then exits' },
    ...(o.cache ? [{ cmd: 'memcached', version: '', listen: ':11211', role: o.cache }] : []),
    { cmd: 'mysqld', version: '5.1', listen: 'mysql.sock', role: 'the database' },
  ],
  deps: ['MySQL-python', 'pytz', 'simplejson'],
  build: o.build,
  source: o.source,
  inferred: o.inferred,
})

type W = {
  os: string; py: string; db: string; node?: string
  server: string; serverV?: string; werkzeug?: string
  jobs: string; jobsV?: string; broker?: string
  rt?: string; rtV?: string; rtPort?: string
  redis?: string; cache?: string
  driver: string; build: string; pm: string
  extra?: string[]; source: string; inferred?: string
}

const wsgiYear = (o: W): Stack => {
  const hops: Hop[] = [
    browser,
    { name: 'nginx', version: '', note: 'static files and assets, proxies the rest', via: 'HTTP to 127.0.0.1:8000' },
    { name: o.server, version: o.serverV ?? '', note: `frappe.app, a Werkzeug${o.werkzeug ? ' ' + o.werkzeug : ''} WSGI app`, via: `${o.driver} over TCP` },
    { name: 'mariadbd', version: o.db, note: 'the database' },
  ]
  const procs: Proc[] = [
    { cmd: 'nginx', version: '', listen: ':80', role: 'front door' },
    { cmd: o.server, version: o.serverV ?? '', listen: '127.0.0.1:8000', role: 'web workers' },
    { cmd: o.jobs, version: o.jobsV ?? '', listen: '—', role: o.broker ?? 'background jobs: default, short, long' },
  ]
  if (o.rt) procs.push({ cmd: o.rt, version: o.rtV ?? '', listen: o.rtPort ?? ':9000', role: 'realtime over socket.io' })
  if (o.redis) procs.push({ cmd: 'redis-server', version: '', listen: o.redis, role: o.cache ? 'queue / broker' : 'cache, queue, socket.io' })
  if (o.cache) procs.push({ cmd: 'memcached', version: '', listen: ':11211', role: o.cache })
  procs.push({ cmd: 'mariadbd', version: o.db, listen: ':3306', role: 'the database' })
  return {
    os: o.os, python: o.py, db: `MariaDB ${o.db}`, node: o.node ?? '—',
    hops, procs,
    deps: [`python ${o.py}`, o.driver, `werkzeug${o.werkzeug ? ' ' + o.werkzeug : ''}`, `${o.server}${o.serverV ? ' ' + o.serverV : ''}`, `${o.jobs}${o.jobsV ? ' ' + o.jobsV : ''}`, ...(o.rtV ? [`socket.io ${o.rtV}`] : []), ...(o.extra ?? [])],
    build: o.build, source: o.source, inferred: o.inferred,
  }
}

export const STACKS: Record<number, Stack> = {
  2011: cgiYear({ os: 'CentOS / Fedora (yum)', build: 'compress.py, then a small py bundler', source: 'frappe INSTALL.txt, cgi-bin/, erpnext master.sql.gz' }),
  2012: cgiYear({ os: 'CentOS / Fedora (yum)', build: 'build.json bundler', cache: 'cache', source: 'frappe conf/apache.conf: AddHandler cgi-script', inferred: 'jobs ran from cron' }),
  2013: {
    os: 'CentOS, RHEL, Fedora or Ubuntu', python: '2.7', db: 'MySQL', node: '—',
    hops: [
      browser,
      { name: 'gunicorn', version: '', note: 'production server, reloaded with killall -HUP', via: 'WSGI' },
      { name: 'webnotes.app', version: 'werkzeug', note: 'the first WSGI app; wnf.py --serve on :8000 in dev', via: 'MySQLdb' },
      { name: 'mysqld', version: '', note: 'the database' },
    ],
    procs: [
      { cmd: 'gunicorn', version: '', listen: ':8000', role: 'web workers' },
      { cmd: 'memcached', version: '', listen: ':11211', role: 'cache' },
      { cmd: 'cron', version: '', listen: '—', role: 'wnf.py --run_scheduler' },
      { cmd: 'mysqld', version: '', listen: ':3306', role: 'the database' },
    ],
    deps: ['python 2.7', 'mysql-python', 'werkzeug', 'gunicorn', 'jinja2'],
    build: 'build.json bundler (webnotes/build.py)',
    source: 'erpnext v3.4.3 install_erpnext.py, frappe v3.4.2 webnotes/app.py, requirements.txt',
    inferred: 'gunicorn in production and cron for jobs',
  },
  2014: wsgiYear({ os: 'Ubuntu 12.04 precise', py: '2.7', db: '5.5', server: 'gunicorn', jobs: 'celery worker', broker: 'background jobs, broker on redis', redis: ':6379', cache: 'cache', driver: 'mysql-python 1.2.5', build: 'build.json bundler', pm: '?', source: 'frappe v4.9.2 .travis.yml, requirements.txt, celery_app.py', inferred: 'gunicorn in production' }),
  2015: wsgiYear({ os: 'Ubuntu', py: '2.7', db: '10.x', server: 'gunicorn', jobs: 'celery worker', broker: 'background jobs, broker on redis', rt: 'node socketio.js', redis: ':11311 :12311 :6379', driver: 'mysql-python 1.2.5', build: 'build.json + less', pm: 'bench Procfile', extra: ['Barracuda + utf8mb4 required'], source: 'frappe v6.16.4 socketio.js, requirements.txt, .travis.yml', inferred: 'MariaDB 10.x and the Ubuntu release' }),
  2016: wsgiYear({ os: 'Ubuntu 14.04 trusty', py: '2.7', db: '10.x', server: 'gunicorn', jobs: 'rq worker', rt: 'node socketio.js', rtPort: ':3000', redis: ':11000 :12000 :13000', driver: 'mysql-python 1.2.5', build: 'build.json + less', pm: 'bench Procfile', source: 'frappe v7.2.5 utils/background_jobs.py, .travis.yml', inferred: 'MariaDB 10.x' }),
  2017: wsgiYear({ os: 'Ubuntu 14.04 trusty', py: '2.7', db: '10.x', node: '7.10', server: 'gunicorn', jobs: 'rq worker', rt: 'node socketio.js', rtV: '^2.0.1', redis: ':11000 :12000 :13000', driver: 'PyMySQL', build: 'frappe/build.js: babel + less', pm: 'bench Procfile', source: 'frappe v10.0.5 requirements.txt, package.json, .travis.yml', inferred: 'MariaDB 10.x, three redis instances' }),
  2018: wsgiYear({ os: 'Ubuntu 14.04 trusty', py: '2.7 + 3.6', db: '10.x', node: '8.10', server: 'gunicorn', jobs: 'rq worker', jobsV: '0.12', rt: 'node socketio.js', rtV: '^2.0.4', redis: ':11000 :12000 :13000', driver: 'PyMySQL', build: 'rollup ^0.65', extra: ['vue 2.5'], pm: 'bench Procfile', source: 'frappe v11.0.3 .travis.yml, package.json, requirements.txt', inferred: 'MariaDB 10.x, three redis instances' }),
  2019: wsgiYear({ os: 'Ubuntu 14.04 trusty', py: '2.7 + 3.6', db: '10.3', node: '8.10 / 10', server: 'gunicorn', jobs: 'rq worker', jobsV: '0.12', rt: 'node socketio.js', rtV: '^2.0.4', redis: ':11000 :12000 :13000', driver: 'PyMySQL', build: 'rollup ^1.2', extra: ['vue 2', 'Postgres 9.5 in CI'], pm: 'bench Procfile', source: 'frappe v12.1.0 .travis.yml, package.json' }),
  2020: wsgiYear({ os: 'Ubuntu 14.04 trusty', py: '2.7 + 3.6', db: '10.3', node: '8.10 / 10', server: 'gunicorn', serverV: '19.10', werkzeug: '0.16.1', jobs: 'rq worker', jobsV: '0.12', rt: 'node socketio.js', rtV: '^2.0.4', redis: ':11000 :12000 :13000', driver: 'PyMySQL', build: 'rollup ^1.2', extra: ['vue 2'], pm: 'bench Procfile', source: 'frappe v12.13.0 requirements.txt, .travis.yml' }),
  2021: wsgiYear({ os: 'Ubuntu 18.04', py: '3.7 (≥3.6)', db: '10.3', node: '14', server: 'gunicorn', serverV: '20.1', jobs: 'rq worker', jobsV: '1.8', rt: 'node socketio.js', rtV: '^2.4.0', redis: ':11000 :12000 :13000', driver: 'PyMySQL', build: 'rollup', extra: ['Python 2 dropped'], pm: 'bench Procfile', source: 'frappe v13.17.1 .github/workflows, requirements.txt' }),
  2022: wsgiYear({ os: 'Ubuntu (CI: ubuntu-latest)', py: '3.10', db: '10.6', node: '16', server: 'gunicorn', serverV: '20.1', werkzeug: '2.2', jobs: 'rq worker', jobsV: '1.11', rt: 'node socketio.js', rtV: '^4.5.1', redis: ':11000 :13000', driver: 'PyMySQL', build: 'esbuild ^0.14', extra: ['vue 3'], pm: 'bench Procfile', source: 'frappe v14.21.0 pyproject.toml, package.json, workflows' }),
  2023: wsgiYear({ os: 'Ubuntu (CI: ubuntu-latest)', py: '3.11 (≥3.10)', db: '10.6', node: '18', server: 'gunicorn', serverV: '21.2', werkzeug: '3.0', jobs: 'rq worker', jobsV: '1.15', rt: 'node realtime/', rtV: '^4.7.1', redis: ':11000 :13000', driver: 'PyMySQL', build: 'esbuild', extra: ['vue 3', 'frappe-ui'], pm: 'bench Procfile', source: 'frappe v15.7.0 pyproject.toml, package.json, workflows' }),
  2024: wsgiYear({ os: 'Ubuntu (CI: ubuntu-latest)', py: '3.10–3.12', db: '10.6', node: '18', server: 'gunicorn', serverV: '22.0', jobs: 'rq worker', jobsV: '1.15', rt: 'node realtime/', rtV: '^4.7.1', redis: ':11000 :13000', driver: 'PyMySQL', build: 'esbuild', extra: ['vue 3', 'frappe-ui'], pm: 'bench Procfile', source: 'frappe v15.51.0 pyproject.toml, workflows' }),
  2025: wsgiYear({ os: 'Ubuntu (CI: ubuntu-latest)', py: '3.10–3.13', db: '10.6.24', node: '18', server: 'gunicorn', serverV: 'frappe fork', jobs: 'rq worker', jobsV: '1.15.1', rt: 'node realtime/', rtV: '^4.7.1', redis: ':11000 :13000', driver: 'PyMySQL', build: 'esbuild', extra: ['vue 3', 'frappe-ui'], pm: 'bench Procfile', source: 'frappe v15.94.0 pyproject.toml, workflows' }),
  2026: {
    os: 'Ubuntu (CI: ubuntu-latest)', python: '3.14 only', db: 'MariaDB 11.8', node: '24',
    hops: [
      browser,
      { name: 'nginx', version: '', note: 'static files and assets, proxies the rest', via: 'HTTP, or a systemd socket' },
      { name: 'frappe.runner', version: 'uvicorn + ASGI', note: 'web, realtime, jobs and the scheduler in one process', via: 'PyMySQL over TCP' },
      { name: 'mariadbd', version: '11.8', note: 'also runs on Postgres 18, or SQLite' },
    ],
    procs: [
      { cmd: 'nginx', version: '', listen: ':80', role: 'front door' },
      { cmd: 'python -m frappe.runner', version: '3.14', listen: '127.0.0.1:8000', role: 'web + socket.io + RQ jobs as threads + scheduler' },
      { cmd: 'redis-server', version: '', listen: ':11000 :13000', role: 'cache and queue' },
      { cmd: 'mariadbd', version: '11.8', listen: ':3306', role: 'the database' },
    ],
    deps: ['python 3.14', 'PyMySQL', 'uvicorn + a2wsgi', 'rq 2.6.1', 'python-socketio 5.17', 'redis 7.1', 'vue 3', 'frappe-ui'],
    build: 'esbuild ^0.14',
    source: 'frappe v16.65.0 frappe/runner.py, frappe/asgi.py, pyproject.toml',
  },
}

export const stackOf = (y: number) => STACKS[y] ?? STACKS[2026]
