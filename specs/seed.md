# Seed: Chronos Trading Co.

Every year opens on the same small business, so visitors can compare one invoice across fifteen years.

## The shop

Chronos Trading Co., a clock shop in India (INR). Fiscal years follow the period's April–March convention.

- **Customers:** Hari Lal & Sons, Meridian Watch Works, Blue Lagoon Clocks, Sundial Supply Co., Pendulum & Co.
- **Items:** a handful of clocks and parts (wall clock, mantel clock, cuckoo clock, pendulum, quartz movement), with prices.
- **Documents:** one Sales Invoice per customer, the first of them identical in every year.
- **Login:** Administrator / admin.

## Per period

The data model changed over the years, so the seed is written per period, not per year:

| Period | Years | Form |
|---|---|---|
| WebNotes | 2011–2013 | SQL against the period schema, applied after the period installer |
| Frappe 4–7 | 2014–2016 | a period-compatible fixture script run with the year's own tools |
| Frappe 10–16 | 2017–2026 | a script using `frappe.get_doc(...).insert()` via `bench execute` |

Each script is idempotent and runs during `provision.sh`, before the `pristine` copy.

## Prints

After seeding, capture each year's photo for the pile and the corner prints:

- Headless Chrome against the awake year, at 1120 × 700: the login page, and once logged in, the Sales Invoice list.
- Save as `museum/public/prints/<year>-login.webp` and `<year>-desk.webp`, under 150 KB each.
- Prints are taken from `pristine`, so they show the seed, never a visitor's changes. Retake them whenever a year's recipe changes.
