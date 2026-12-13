# Chronos Trading Co. for 2014 (Frappe 4, ERPNext 4.15.4).
# Uses 2014's own code: the setup wizard's setup_account makes the company,
# chart of accounts, fiscal year 2014-2015 and defaults; documents are saved
# with frappe.get_doc, so totals and the feed come out as the app writes them.
# Run from the bench's sites folder: ../env/bin/python /museum/seed.py
import frappe

frappe.init("chronos", sites_path=".")
frappe.connect()
frappe.flags.mute_emails = True
frappe.set_user("Administrator")

if frappe.db.exists("Company", "Chronos Trading Co."):
    print "Already seeded"
    raise SystemExit

# The setup wizard, as a 2014 user filled it in.
from erpnext.setup.page.setup_wizard.setup_wizard import setup_account
setup_account({
    "language": "english",
    "first_name": "Administrator",
    "last_name": "",
    "company_name": "Chronos Trading Co.",
    "company_abbr": "CTC",
    "company_tagline": "Clocks and parts",
    "industry": "Manufacturing",
    "country": "India",
    "currency": "INR",
    "timezone": "Asia/Kolkata",
    "fy_start_date": "2014-04-01",
    "fy_end_date": "2015-03-31",
})

# Items, with their selling price in the Standard Selling price list.
items = [
    ("WALL-CLOCK",      "Wall Clock",      "Round wall clock, 30 cm",        1200),
    ("MANTEL-CLOCK",    "Mantel Clock",    "Wooden mantel clock with chime", 2500),
    ("CUCKOO-CLOCK",    "Cuckoo Clock",    "Carved cuckoo clock",            4800),
    ("PENDULUM",        "Pendulum",        "Brass pendulum, spare part",     350),
    ("QUARTZ-MOVEMENT", "Quartz Movement", "Quartz clock movement, spare",   180),
]
for code, name, description, rate in items:
    frappe.get_doc({"doctype": "Item", "item_code": code, "item_name": name,
        "description": description, "item_group": "Products", "stock_uom": "Nos",
        "is_stock_item": "Yes", "is_sales_item": "Yes",
        "default_warehouse": "Finished Goods - CTC"}).insert()
    frappe.get_doc({"doctype": "Item Price", "price_list": "Standard Selling",
        "item_code": code, "price_list_rate": rate}).insert()

# Customers.
customers = ["Hari Lal & Sons", "Meridian Watch Works", "Blue Lagoon Clocks",
             "Sundial Supply Co.", "Pendulum & Co."]
for customer in customers:
    frappe.get_doc({"doctype": "Customer", "customer_name": customer,
        "customer_type": "Company", "customer_group": "Commercial",
        "territory": "India", "company": "Chronos Trading Co."}).insert()

# One draft invoice per customer. The first is the one that appears in every year.
invoices = [
    ("Hari Lal & Sons",      "2014-06-09", [("WALL-CLOCK", 2), ("MANTEL-CLOCK", 1)]),
    ("Meridian Watch Works", "2014-06-10", [("QUARTZ-MOVEMENT", 10)]),
    ("Blue Lagoon Clocks",   "2014-06-11", [("CUCKOO-CLOCK", 1)]),
    ("Sundial Supply Co.",   "2014-06-12", [("PENDULUM", 5)]),
    ("Pendulum & Co.",       "2014-06-13", [("WALL-CLOCK", 3)]),
]
for customer, date, lines in invoices:
    si = frappe.get_doc({"doctype": "Sales Invoice", "customer": customer,
        "company": "Chronos Trading Co.", "posting_date": date, "due_date": date,
        "selling_price_list": "Standard Selling",
        "entries": [{"item_code": code, "qty": qty} for code, qty in lines]})
    si.set_missing_values()
    si.insert()
    print si.name, customer, si.grand_total

frappe.db.commit()
