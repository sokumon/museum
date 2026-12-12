-- Chronos Trading Co. for 2012 (wnframework schema, ERPNext 6072a682b).
-- The same shop as 2011. What changed: a Receivable Voucher is now a
-- Sales Invoice, its lines are Sales Invoice Items, and the defaults
-- live in Global Defaults. Safe to run twice: rows are deleted first.

-- The company and its fiscal year (April to March).
-- 2012 shows its "complete setup" dialog until a Company exists.
DELETE FROM tabCompany WHERE name = 'Chronos Trading Co.';
INSERT INTO tabCompany (name, creation, modified, modified_by, owner, docstatus, company_name, abbr, default_currency)
VALUES ('Chronos Trading Co.', NOW(), NOW(), 'Administrator', 'Administrator', 0, 'Chronos Trading Co.', 'CTC', 'INR');

DELETE FROM `tabFiscal Year` WHERE name = '2012-2013';
INSERT INTO `tabFiscal Year` (name, creation, modified, modified_by, owner, docstatus, year, abbreviation, year_start_date, is_fiscal_year_closed, company)
VALUES ('2012-2013', NOW(), NOW(), 'Administrator', 'Administrator', 0, '2012-2013', '12-13', '2012-04-01', 'No', 'Chronos Trading Co.');

-- What the setup dialog saves (Setup Control setup_account), written directly
-- because that code dates the fiscal year from today.
UPDATE tabDefaultValue SET defvalue = 'Chronos Trading Co.' WHERE parent = 'Control Panel' AND defkey = 'company';
UPDATE tabDefaultValue SET defvalue = '2012-2013' WHERE parent = 'Control Panel' AND defkey = 'fiscal_year';
UPDATE tabDefaultValue SET defvalue = 'INR' WHERE parent = 'Control Panel' AND defkey = 'currency';
UPDATE tabDefaultValue SET defvalue = 'Nos' WHERE parent = 'Control Panel' AND defkey = 'stock_uom';
UPDATE tabDefaultValue SET defvalue = 'FIFO' WHERE parent = 'Control Panel' AND defkey = 'valuation_method';
UPDATE tabDefaultValue SET defvalue = 'Lacs' WHERE parent = 'Control Panel' AND defkey = 'currency_format';

DELETE FROM tabSingles WHERE doctype = 'Global Defaults' AND field IN ('current_fiscal_year', 'default_company', 'default_currency', 'default_valuation_method', 'default_currency_format', 'default_stock_uom', 'so_required', 'dn_required', 'po_required', 'pr_required', 'emp_created_by');
INSERT INTO tabSingles (doctype, field, value) VALUES
('Global Defaults', 'current_fiscal_year', '2012-2013'),
('Global Defaults', 'default_company', 'Chronos Trading Co.'),
('Global Defaults', 'default_currency', 'INR'),
('Global Defaults', 'default_valuation_method', 'FIFO'),
('Global Defaults', 'default_currency_format', 'Lacs'),
('Global Defaults', 'default_stock_uom', 'Nos'),
('Global Defaults', 'so_required', 'No'),
('Global Defaults', 'dn_required', 'No'),
('Global Defaults', 'po_required', 'No'),
('Global Defaults', 'pr_required', 'No'),
('Global Defaults', 'emp_created_by', 'Naming Series');
UPDATE tabSingles SET value = 'Chronos Trading Co.' WHERE doctype = 'Control Panel' AND field = 'company_name';

-- Customers.
DELETE FROM tabCustomer WHERE name IN ('Hari Lal & Sons', 'Meridian Watch Works', 'Blue Lagoon Clocks', 'Sundial Supply Co.', 'Pendulum & Co.');
INSERT INTO tabCustomer (name, creation, modified, modified_by, owner, docstatus, customer_name, customer_type, customer_group, territory, company, country) VALUES
('Hari Lal & Sons',      NOW(), NOW(), 'Administrator', 'Administrator', 0, 'Hari Lal & Sons',      'Company', 'Default Customer Group', 'Default', 'Chronos Trading Co.', 'India'),
('Meridian Watch Works', NOW(), NOW(), 'Administrator', 'Administrator', 0, 'Meridian Watch Works', 'Company', 'Default Customer Group', 'Default', 'Chronos Trading Co.', 'India'),
('Blue Lagoon Clocks',   NOW(), NOW(), 'Administrator', 'Administrator', 0, 'Blue Lagoon Clocks',   'Company', 'Default Customer Group', 'Default', 'Chronos Trading Co.', 'India'),
('Sundial Supply Co.',   NOW(), NOW(), 'Administrator', 'Administrator', 0, 'Sundial Supply Co.',   'Company', 'Default Customer Group', 'Default', 'Chronos Trading Co.', 'India'),
('Pendulum & Co.',       NOW(), NOW(), 'Administrator', 'Administrator', 0, 'Pendulum & Co.',       'Company', 'Default Customer Group', 'Default', 'Chronos Trading Co.', 'India');

-- Items, with their selling price in INR.
DELETE FROM tabItem WHERE name IN ('WALL-CLOCK', 'MANTEL-CLOCK', 'CUCKOO-CLOCK', 'PENDULUM', 'QUARTZ-MOVEMENT');
INSERT INTO tabItem (name, creation, modified, modified_by, owner, docstatus, item_code, item_name, description, item_group, stock_uom, is_stock_item, is_sales_item, standard_rate) VALUES
('WALL-CLOCK',      NOW(), NOW(), 'Administrator', 'Administrator', 0, 'WALL-CLOCK',      'Wall Clock',      'Round wall clock, 30 cm',        'Default', 'Nos', 'Yes', 'Yes', 1200),
('MANTEL-CLOCK',    NOW(), NOW(), 'Administrator', 'Administrator', 0, 'MANTEL-CLOCK',    'Mantel Clock',    'Wooden mantel clock with chime', 'Default', 'Nos', 'Yes', 'Yes', 2500),
('CUCKOO-CLOCK',    NOW(), NOW(), 'Administrator', 'Administrator', 0, 'CUCKOO-CLOCK',    'Cuckoo Clock',    'Carved cuckoo clock',            'Default', 'Nos', 'Yes', 'Yes', 4800),
('PENDULUM',        NOW(), NOW(), 'Administrator', 'Administrator', 0, 'PENDULUM',        'Pendulum',        'Brass pendulum, spare part',     'Default', 'Nos', 'Yes', 'Yes', 350),
('QUARTZ-MOVEMENT', NOW(), NOW(), 'Administrator', 'Administrator', 0, 'QUARTZ-MOVEMENT', 'Quartz Movement', 'Quartz clock movement, spare',   'Default', 'Nos', 'Yes', 'Yes', 180);

-- One draft invoice per customer. INV-00001 is the one that appears in every year.
DELETE FROM `tabSales Invoice` WHERE name IN ('INV-00001', 'INV-00002', 'INV-00003', 'INV-00004', 'INV-00005');
INSERT INTO `tabSales Invoice` (name, creation, modified, modified_by, owner, docstatus, naming_series, customer, customer_name, territory, customer_group, company, fiscal_year, currency, conversion_rate, voucher_date, posting_date, due_date, net_total, grand_total, rounded_total, grand_total_export, rounded_total_export, outstanding_amount) VALUES
('INV-00001', NOW(), NOW(), 'Administrator', 'Administrator', 0, 'INV', 'Hari Lal & Sons',      'Hari Lal & Sons',      'Default', 'Default Customer Group', 'Chronos Trading Co.', '2012-2013', 'INR', 1, '2012-06-08', '2012-06-08', '2012-07-08', 4900, 4900, 4900, 4900, 4900, 4900),
('INV-00002', NOW(), NOW(), 'Administrator', 'Administrator', 0, 'INV', 'Meridian Watch Works', 'Meridian Watch Works', 'Default', 'Default Customer Group', 'Chronos Trading Co.', '2012-2013', 'INR', 1, '2012-06-11', '2012-06-11', '2012-07-11', 1800, 1800, 1800, 1800, 1800, 1800),
('INV-00003', NOW(), NOW(), 'Administrator', 'Administrator', 0, 'INV', 'Blue Lagoon Clocks',   'Blue Lagoon Clocks',   'Default', 'Default Customer Group', 'Chronos Trading Co.', '2012-2013', 'INR', 1, '2012-06-12', '2012-06-12', '2012-07-12', 4800, 4800, 4800, 4800, 4800, 4800),
('INV-00004', NOW(), NOW(), 'Administrator', 'Administrator', 0, 'INV', 'Sundial Supply Co.',   'Sundial Supply Co.',   'Default', 'Default Customer Group', 'Chronos Trading Co.', '2012-2013', 'INR', 1, '2012-06-13', '2012-06-13', '2012-07-13', 1750, 1750, 1750, 1750, 1750, 1750),
('INV-00005', NOW(), NOW(), 'Administrator', 'Administrator', 0, 'INV', 'Pendulum & Co.',       'Pendulum & Co.',       'Default', 'Default Customer Group', 'Chronos Trading Co.', '2012-2013', 'INR', 1, '2012-06-14', '2012-06-14', '2012-07-14', 3600, 3600, 3600, 3600, 3600, 3600);

-- Invoice lines.
DELETE FROM `tabSales Invoice Item` WHERE parent IN ('INV-00001', 'INV-00002', 'INV-00003', 'INV-00004', 'INV-00005');
INSERT INTO `tabSales Invoice Item` (name, creation, modified, modified_by, owner, docstatus, parent, parentfield, parenttype, idx, item_code, item_name, description, item_group, stock_uom, qty, ref_rate, export_rate, export_amount, base_ref_rate, basic_rate, amount) VALUES
('INV-00001-1', NOW(), NOW(), 'Administrator', 'Administrator', 0, 'INV-00001', 'entries', 'Sales Invoice', 1, 'WALL-CLOCK',      'Wall Clock',      'Round wall clock, 30 cm',        'Default', 'Nos',  2, 1200, 1200, 2400, 1200, 1200, 2400),
('INV-00001-2', NOW(), NOW(), 'Administrator', 'Administrator', 0, 'INV-00001', 'entries', 'Sales Invoice', 2, 'MANTEL-CLOCK',    'Mantel Clock',    'Wooden mantel clock with chime', 'Default', 'Nos',  1, 2500, 2500, 2500, 2500, 2500, 2500),
('INV-00002-1', NOW(), NOW(), 'Administrator', 'Administrator', 0, 'INV-00002', 'entries', 'Sales Invoice', 1, 'QUARTZ-MOVEMENT', 'Quartz Movement', 'Quartz clock movement, spare',   'Default', 'Nos', 10,  180,  180, 1800,  180,  180, 1800),
('INV-00003-1', NOW(), NOW(), 'Administrator', 'Administrator', 0, 'INV-00003', 'entries', 'Sales Invoice', 1, 'CUCKOO-CLOCK',    'Cuckoo Clock',    'Carved cuckoo clock',            'Default', 'Nos',  1, 4800, 4800, 4800, 4800, 4800, 4800),
('INV-00004-1', NOW(), NOW(), 'Administrator', 'Administrator', 0, 'INV-00004', 'entries', 'Sales Invoice', 1, 'PENDULUM',        'Pendulum',        'Brass pendulum, spare part',     'Default', 'Nos',  5,  350,  350, 1750,  350,  350, 1750),
('INV-00005-1', NOW(), NOW(), 'Administrator', 'Administrator', 0, 'INV-00005', 'entries', 'Sales Invoice', 1, 'WALL-CLOCK',      'Wall Clock',      'Round wall clock, 30 cm',        'Default', 'Nos',  3, 1200, 1200, 3600, 1200, 1200, 3600);

-- The home page feed: one row per invoice, as home.update_feed writes it
-- when an invoice is saved in the app.
DELETE FROM tabFeed WHERE doc_type = 'Sales Invoice' AND doc_name IN ('INV-00001', 'INV-00002', 'INV-00003', 'INV-00004', 'INV-00005');
INSERT INTO tabFeed (name, creation, modified, modified_by, owner, docstatus, feed_type, doc_type, doc_name, color, subject, full_name) VALUES
('FEED-INV-00001', '2012-06-08 10:00:00', '2012-06-08 10:00:00', 'Administrator', 'Administrator', 0, '', 'Sales Invoice', 'INV-00001', '#4169E1', 'To Hari Lal & Sons for INR 4900.0',      'Administrator'),
('FEED-INV-00002', '2012-06-11 10:00:00', '2012-06-11 10:00:00', 'Administrator', 'Administrator', 0, '', 'Sales Invoice', 'INV-00002', '#4169E1', 'To Meridian Watch Works for INR 1800.0', 'Administrator'),
('FEED-INV-00003', '2012-06-12 10:00:00', '2012-06-12 10:00:00', 'Administrator', 'Administrator', 0, '', 'Sales Invoice', 'INV-00003', '#4169E1', 'To Blue Lagoon Clocks for INR 4800.0',   'Administrator'),
('FEED-INV-00004', '2012-06-13 10:00:00', '2012-06-13 10:00:00', 'Administrator', 'Administrator', 0, '', 'Sales Invoice', 'INV-00004', '#4169E1', 'To Sundial Supply Co. for INR 1750.0',   'Administrator'),
('FEED-INV-00005', '2012-06-14 10:00:00', '2012-06-14 10:00:00', 'Administrator', 'Administrator', 0, '', 'Sales Invoice', 'INV-00005', '#4169E1', 'To Pendulum & Co. for INR 3600.0',       'Administrator');

-- The home page banner: the shop's name instead of "Banner Comes Here".
UPDATE tabSingles SET value = '<div style="padding: 8px; color: #DDD; font-size: 20px;">Chronos Trading Co.</div>' WHERE doctype = 'Control Panel' AND field = 'client_name';
