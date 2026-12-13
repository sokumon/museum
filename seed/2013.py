# Chronos Trading Co. for 2013 (ERPNext v3.4.3).
# 2013 has a setup wizard that takes the fiscal year as dates, so this seed
# uses 2013's own code instead of SQL: the wizard's setup_account makes the
# company, chart of accounts, fiscal year and defaults, and documents are
# saved with webnotes.bean, so totals and the home feed come out as the app
# writes them. Run from the site folder: python /museum/seed.py
import sys
sys.path = ['.', 'lib', 'app'] + sys.path

import webnotes
webnotes.connect()
webnotes.flags.mute_emails = True

if webnotes.conn.exists("Company", "Chronos Trading Co."):
    print "Already seeded"
    sys.exit(0)

# The setup wizard, as a 2013 user filled it in.
from setup.page.setup_wizard.setup_wizard import setup_account
setup_account({
    "first_name": "Administrator",
    "last_name": "",
    "company_name": "Chronos Trading Co.",
    "company_abbr": "CTC",
    "industry": "Manufacturing",
    "country": "India",
    "currency": "INR",
    "time_zone": "Asia/Kolkata",
    "fy_start_date": "2013-04-01",
    "fy_end_date": "2014-03-31",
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
    webnotes.bean({"doctype": "Item", "item_code": code, "item_name": name,
        "description": description, "item_group": "Products", "stock_uom": "Nos",
        "is_stock_item": "Yes", "is_sales_item": "Yes",
        "default_warehouse": "Finished Goods - CTC"}).insert()
    webnotes.bean({"doctype": "Item Price", "price_list": "Standard Selling",
        "item_code": code, "ref_rate": rate}).insert()

# Customers.
customers = ["Hari Lal & Sons", "Meridian Watch Works", "Blue Lagoon Clocks",
             "Sundial Supply Co.", "Pendulum & Co."]
for customer in customers:
    webnotes.bean({"doctype": "Customer", "customer_name": customer,
        "customer_type": "Company", "customer_group": "Commercial",
        "territory": "India", "company": "Chronos Trading Co."}).insert()

# One draft invoice per customer. The first is the one that appears in every year.
invoices = [
    ("Hari Lal & Sons",      "2013-06-10", [("WALL-CLOCK", 2), ("MANTEL-CLOCK", 1)]),
    ("Meridian Watch Works", "2013-06-11", [("QUARTZ-MOVEMENT", 10)]),
    ("Blue Lagoon Clocks",   "2013-06-12", [("CUCKOO-CLOCK", 1)]),
    ("Sundial Supply Co.",   "2013-06-13", [("PENDULUM", 5)]),
    ("Pendulum & Co.",       "2013-06-14", [("WALL-CLOCK", 3)]),
]
rates = dict((code, rate) for code, name, description, rate in items)
for customer, date, lines in invoices:
    doclist = [{"doctype": "Sales Invoice", "customer": customer, "company": "Chronos Trading Co.",
        "posting_date": date, "due_date": date, "fiscal_year": "2013-2014",
        "currency": "INR", "conversion_rate": 1, "selling_price_list": "Standard Selling",
        "price_list_currency": "INR", "plc_conversion_rate": 1,
        "debit_to": customer + " - CTC"}]
    for code, qty in lines:
        doclist.append({"doctype": "Sales Invoice Item", "parentfield": "entries",
            "item_code": code, "qty": qty, "ref_rate": rates[code], "export_rate": rates[code],
            "income_account": "Sales - CTC", "cost_center": "Main - CTC"})
    si = webnotes.bean(doclist)
    si.run_method("set_missing_values")
    si.insert()
    print si.doc.name, customer, si.doc.grand_total

webnotes.conn.commit()
