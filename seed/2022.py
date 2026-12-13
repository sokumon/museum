# Chronos Trading Co. for 2022 (Frappe 14.21.0, ERPNext 14.11.1).
# Uses 2022's own code: the setup wizard (setup_complete) makes the company,
# chart of accounts, fiscal year 2022-2023 and defaults; documents are saved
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

# The setup wizard, as a 2022 user filled it in. setup_complete would catch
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
    "fy_start_date": "2022-04-01",
    "fy_end_date": "2023-03-31",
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
    ("Hari Lal & Sons",      "2022-06-08", [("WALL-CLOCK", 2), ("MANTEL-CLOCK", 1)]),
    ("Meridian Watch Works", "2022-06-09", [("QUARTZ-MOVEMENT", 10)]),
    ("Blue Lagoon Clocks",   "2022-06-10", [("CUCKOO-CLOCK", 1)]),
    ("Sundial Supply Co.",   "2022-06-13", [("PENDULUM", 5)]),
    ("Pendulum & Co.",       "2022-06-14", [("WALL-CLOCK", 3)]),
]
for customer, date, lines in invoices:
    si = new("Sales Invoice", {"customer": customer,
        "company": "Chronos Trading Co.", "posting_date": date, "due_date": date,
        "selling_price_list": "Standard Selling",
        "items": [{"item_code": code, "qty": qty} for code, qty in lines]})
    si.set_missing_values()
    si.insert()
    print(si.name, customer, si.grand_total)

frappe.db.commit()
