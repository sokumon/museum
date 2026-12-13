# Chronos Trading Co. for 2024 (Frappe 15.51.0, ERPNext 15.47.1).
# Uses 2024's own code: the setup wizard (setup_complete) makes the company,
# chart of accounts, fiscal year 2024-2025 and defaults; documents are saved
# with frappe.get_doc, so totals and the feed come out as the app writes them.
# Run from the bench's sites folder: ../env/bin/python /museum/seed.py
import frappe

frappe.init("chronos", sites_path=".")
frappe.connect()
frappe.flags.mute_emails = True
frappe.set_user("Administrator")

if frappe.db.exists("Company", "Chronos Trading Co."):
    print("Already seeded")
    raise SystemExit

# The setup wizard, as a 2024 user filled it in. setup_complete would catch
# any error and only report "Failed to setup company"; run its stages the
# same way, but let an error show.
from frappe.desk.page.setup_wizard.setup_wizard import (parse_args,
    get_setup_stages, run_setup_success)
args = parse_args({
    "language": "english",
    "first_name": "Administrator",
    "last_name": "",
    "company_name": "Chronos Trading Co.",
    "company_abbr": "CTC",
    "company_tagline": "Clocks and parts",
    "industry": "Manufacturing",
    "domains": ["Manufacturing"],
    "country": "India",
    "currency": "INR",
    "timezone": "Asia/Kolkata",
    "fy_start_date": "2024-04-01",
    "fy_end_date": "2025-03-31",
})
for stage in get_setup_stages(args):
    for task in stage.get("tasks"):
        task.get("fn")(task.get("args"))
run_setup_success(args)

# Documents start from frappe.new_doc, as a form in the desk does: every field,
# custom ones included (India's GST fields), begins at its default. ERPNext 13
# reads some of them directly.
def new(doctype, values):
    doc = frappe.new_doc(doctype)
    doc.update(values)
    return doc

# Items, with their selling price in the Standard Selling price list.
items = [
    ("WALL-CLOCK",      "Wall Clock",      "Round wall clock, 30 cm",        1200),
    ("MANTEL-CLOCK",    "Mantel Clock",    "Wooden mantel clock with chime", 2500),
    ("CUCKOO-CLOCK",    "Cuckoo Clock",    "Carved cuckoo clock",            4800),
    ("PENDULUM",        "Pendulum",        "Brass pendulum, spare part",     350),
    ("QUARTZ-MOVEMENT", "Quartz Movement", "Quartz clock movement, spare",   180),
]
for code, name, description, rate in items:
    new("Item", {"item_code": code, "item_name": name,
        "description": description, "item_group": "Products", "stock_uom": "Nos",
        "is_stock_item": 1, "is_sales_item": 1,
        "item_defaults": [{"company": "Chronos Trading Co.",
                           "default_warehouse": "Finished Goods - CTC"}]}).insert()
    new("Item Price", {"price_list": "Standard Selling",
        "item_code": code, "price_list_rate": rate}).insert()

# Customers.
customers = ["Hari Lal & Sons", "Meridian Watch Works", "Blue Lagoon Clocks",
             "Sundial Supply Co.", "Pendulum & Co."]
for customer in customers:
    new("Customer", {"customer_name": customer,
        "customer_type": "Company", "customer_group": "Commercial",
        "territory": "India", "company": "Chronos Trading Co."}).insert()

# One draft invoice per customer. The first is the one that appears in every year.
invoices = [
    ("Hari Lal & Sons",      "2024-06-10", [("WALL-CLOCK", 2), ("MANTEL-CLOCK", 1)]),
    ("Meridian Watch Works", "2024-06-11", [("QUARTZ-MOVEMENT", 10)]),
    ("Blue Lagoon Clocks",   "2024-06-12", [("CUCKOO-CLOCK", 1)]),
    ("Sundial Supply Co.",   "2024-06-13", [("PENDULUM", 5)]),
    ("Pendulum & Co.",       "2024-06-14", [("WALL-CLOCK", 3)]),
]
for customer, date, lines in invoices:
    si = new("Sales Invoice", {"customer": customer,
        "company": "Chronos Trading Co.", "posting_date": date, "due_date": date,
        "selling_price_list": "Standard Selling",
        "items": [{"item_code": code, "qty": qty} for code, qty in lines]})
    si.set_missing_values()
    si.insert()
    print(si.name, customer, si.grand_total)

# The fiscal years that followed. ERPNext's daily auto_create_fiscal_year job
# adds the next one as each year ends; the museum is visited long after 2024,
# and the 2024 desk asks for the fiscal year of today. Run that job's steps
# for each year up to 2035-2036.
from frappe.utils import add_days, add_years, cstr
fy = frappe.get_doc("Fiscal Year", "2024-2025")
while fy.year_end_date.year < 2036:
    new_fy = frappe.copy_doc(fy, ignore_no_copy=False)
    new_fy.year_start_date = add_days(fy.year_end_date, 1)
    new_fy.year_end_date = add_years(fy.year_end_date, 1)
    new_fy.year = cstr(new_fy.year_start_date.year) + "-" + cstr(new_fy.year_end_date.year)
    new_fy.auto_created = 1
    new_fy.insert(ignore_permissions=True)
    fy = new_fy

frappe.db.commit()
