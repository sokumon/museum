// Real commit messages, sampled from frappe/frappe and frappe/erpnext for each year.
// count is every non-merge commit that year across both repos.

export type Commit = { date: string; author: string; msg: string }

export const COMMITS: Record<number, { count: number; commits: Commit[] }> = {
 "2011": {
  "count": 1063,
  "commits": [
   {
    "date": "24 Nov",
    "author": "Nabin Hait",
    "msg": "modified fld prop in gl entry and index patch"
   },
   {
    "date": "21 Jul",
    "author": "Rushabh Mehta",
    "msg": "cleanup of modules"
   },
   {
    "date": "13 Oct",
    "author": "Nabin Hait",
    "msg": "account balance reposting with freezing current session"
   },
   {
    "date": "20 Jul",
    "author": "nabinhait",
    "msg": "Reload Rename  and Bulk Rename Tool and link in setup module"
   },
   {
    "date": "16 Sep",
    "author": "Rushabh Mehta",
    "msg": "added missing icons"
   },
   {
    "date": "07 Sep",
    "author": "Nabin Hait",
    "msg": "default_print_format added in doctype"
   },
   {
    "date": "31 Aug",
    "author": "Nabin Hait",
    "msg": "sent bin qty vs serial no mail only if admin_email_notification"
   },
   {
    "date": "25 Aug",
    "author": "Nabin Hait",
    "msg": "dt mapper: flds with same name will map automatically"
   },
   {
    "date": "07 Nov",
    "author": "Nabin Hait",
    "msg": "Repair button only visible after submit"
   },
   {
    "date": "17 Aug",
    "author": "Nabin Hait",
    "msg": "Budget variance report based on company"
   },
   {
    "date": "13 Sep",
    "author": "Rushabh Mehta",
    "msg": "show validation message"
   },
   {
    "date": "08 Sep",
    "author": "Nabin Hait",
    "msg": "print hide packing list related flds"
   }
  ]
 },
 "2012": {
  "count": 3264,
  "commits": [
   {
    "date": "28 Sep",
    "author": "Rushabh Mehta",
    "msg": "updated shortcuts"
   },
   {
    "date": "05 Jul",
    "author": "Nabin Hait",
    "msg": "delete row issue in grid fixed"
   },
   {
    "date": "16 Jul",
    "author": "Nabin Hait",
    "msg": "Check duplicate SO entry for same po no and customer"
   },
   {
    "date": "26 Oct",
    "author": "Anand Doshi",
    "msg": "added delete permissions for custom script and added autoname method"
   },
   {
    "date": "09 Jan",
    "author": "Anand Doshi",
    "msg": "Clear localStorage on clear cache"
   },
   {
    "date": "24 Sep",
    "author": "Anand Doshi",
    "msg": "fixes in check required"
   },
   {
    "date": "26 Mar",
    "author": "Nabin Hait",
    "msg": "modified item code get_query in purchase cycle"
   },
   {
    "date": "12 Jul",
    "author": "Rushabh Mehta",
    "msg": "sales bom fixes and mandatory in table fields"
   },
   {
    "date": "22 Nov",
    "author": "Anand Doshi",
    "msg": "convert select to chosen, if specified in filters"
   },
   {
    "date": "19 Mar",
    "author": "Nabin Hait",
    "msg": "Update erpnext/selling/doctype/sales_order/sales_order.js"
   },
   {
    "date": "11 Jul",
    "author": "Anand Doshi",
    "msg": "Fixes related to rss feed"
   },
   {
    "date": "07 Feb",
    "author": "Rushabh Mehta",
    "msg": "fix to indexpy"
   }
  ]
 },
 "2013": {
  "count": 4419,
  "commits": [
   {
    "date": "24 Jun",
    "author": "Rushabh Mehta",
    "msg": "[docs] upgraded font-awesome and added some icons"
   },
   {
    "date": "22 Apr",
    "author": "Nabin Hait",
    "msg": "[salary structure] added a validation"
   },
   {
    "date": "09 Jul",
    "author": "Rushabh Mehta",
    "msg": "[fix] Link Buttons in Firefox"
   },
   {
    "date": "06 Dec",
    "author": "Nabin Hait",
    "msg": "[report]general ledger report migrated to script report"
   },
   {
    "date": "22 Jul",
    "author": "Rushabh Mehta",
    "msg": "[fix] [attachments] do not allow to remove if no write permissions"
   },
   {
    "date": "14 Jan",
    "author": "Anand Doshi",
    "msg": "if not a valid csv file, ignore it in stock reconciliation patch"
   },
   {
    "date": "06 Mar",
    "author": "Anand Doshi",
    "msg": "fixes in print table"
   },
   {
    "date": "06 Aug",
    "author": "Nabin Hait",
    "msg": "Update sales_order.py"
   },
   {
    "date": "28 Mar",
    "author": "Nabin Hait",
    "msg": "patch: update against expense_account in purchase invoice"
   },
   {
    "date": "22 Feb",
    "author": "Rushabh Mehta",
    "msg": "new employee_leave_balance_report"
   },
   {
    "date": "18 Jan",
    "author": "Nabin Hait",
    "msg": "removed supplier account field from jv"
   },
   {
    "date": "03 Apr",
    "author": "Nabin Hait",
    "msg": "[property] placeholder property added to Data type field"
   }
  ]
 },
 "2014": {
  "count": 3244,
  "commits": [
   {
    "date": "23 Jan",
    "author": "Nabin Hait",
    "msg": "Fixes related to appifing shopping cart"
   },
   {
    "date": "02 May",
    "author": "Anand Doshi",
    "msg": "Remove empty sections in module view, set title right for doclistview"
   },
   {
    "date": "30 Jun",
    "author": "Rushabh Mehta",
    "msg": "fix travis, build website before tests"
   },
   {
    "date": "06 Jan",
    "author": "Akhilesh Darjee",
    "msg": "accounts payable fixed"
   },
   {
    "date": "23 Apr",
    "author": "Anand Doshi",
    "msg": "NameError handling, fixed copy doc used in amend, handle tabs"
   },
   {
    "date": "11 Aug",
    "author": "Nabin Hait",
    "msg": "Landed Cost voucher test case for serialized items"
   },
   {
    "date": "04 Jul",
    "author": "Rushabh Mehta",
    "msg": "fix title for sidebar"
   },
   {
    "date": "05 Feb",
    "author": "Nabin Hait",
    "msg": "fixed unicode and null issue in sms center"
   },
   {
    "date": "11 Aug",
    "author": "Anand Doshi",
    "msg": "Script Report Boilerplate"
   },
   {
    "date": "17 Jan",
    "author": "Akhilesh Darjee",
    "msg": "Allow renaming of campaign"
   },
   {
    "date": "14 Aug",
    "author": "Anand Doshi",
    "msg": "[hotfix] Ignore user permissions in Communication"
   },
   {
    "date": "07 Apr",
    "author": "Rushabh Mehta",
    "msg": "#478, fixed grid ui sorting"
   }
  ]
 },
 "2015": {
  "count": 4247,
  "commits": [
   {
    "date": "11 Sep",
    "author": "Rushabh Mehta",
    "msg": "[cleanup] [wip] portal, shopping cart cleanup"
   },
   {
    "date": "09 Dec",
    "author": "Martin Ender",
    "msg": "Create index.md"
   },
   {
    "date": "17 Aug",
    "author": "Nabin Hait",
    "msg": "Update patches.txt"
   },
   {
    "date": "24 Apr",
    "author": "Anand Doshi",
    "msg": "fixed relative urls in some web pages"
   },
   {
    "date": "26 Aug",
    "author": "Rushabh Mehta",
    "msg": "[layout cleanup] in Quotation, Sales Order, Delivery Note"
   },
   {
    "date": "07 Dec",
    "author": "Nabin Hait",
    "msg": "[fix] Allow Production Order, by default unchecked in item"
   },
   {
    "date": "09 Dec",
    "author": "Martin Ender",
    "msg": "Update packing-slip.md"
   },
   {
    "date": "08 Jan",
    "author": "Anand Doshi",
    "msg": "[design] Application Installer"
   },
   {
    "date": "01 Apr",
    "author": "Rushabh Mehta",
    "msg": "[bulk] [feature] added send_after"
   },
   {
    "date": "16 Jan",
    "author": "Leon0824",
    "msg": "Modify the localized name of zh-cn & zh-tw to more properly ones."
   },
   {
    "date": "25 Aug",
    "author": "Rushabh Mehta",
    "msg": "[cleanup] form section UI"
   },
   {
    "date": "05 May",
    "author": "Nabin Hait",
    "msg": "Pos item view: show item name and item code"
   }
  ]
 },
 "2016": {
  "count": 4118,
  "commits": [
   {
    "date": "28 Apr",
    "author": "Stavros Anastasiadis",
    "msg": "Add (optional) Country field to Buying.Supplier DocType (fixes #5223)"
   },
   {
    "date": "18 Oct",
    "author": "Serpent Consulting Services Pvt Ltd",
    "msg": "Pythonic corrections"
   },
   {
    "date": "26 Jun",
    "author": "Nabin Hait",
    "msg": "Payment Entry submission and more"
   },
   {
    "date": "08 Dec",
    "author": "Nabin Hait",
    "msg": "[fix][tests] Fetching serial nos via get item details"
   },
   {
    "date": "19 Jan",
    "author": "Nabin Hait",
    "msg": "[fix] Total Amount in Journal Entry"
   },
   {
    "date": "28 Sep",
    "author": "Rushabh Mehta",
    "msg": "[fix] date parsing and formatting in web form"
   },
   {
    "date": "23 Jul",
    "author": "Valmik Jangla",
    "msg": "Added scheduler enabled to get_site_info"
   },
   {
    "date": "08 Apr",
    "author": "Rushabh Mehta",
    "msg": "[test] fixed circular dependencies"
   },
   {
    "date": "24 Jul",
    "author": "Rushabh Mehta",
    "msg": "[fix] more routes patch up"
   },
   {
    "date": "01 Apr",
    "author": "Saurabh",
    "msg": "[fixes] added css for module flow"
   },
   {
    "date": "19 Oct",
    "author": "Nabin Hait",
    "msg": "Fixes for testcases"
   },
   {
    "date": "24 Jun",
    "author": "Rushabh Mehta",
    "msg": "[enhance] web forms are now first class"
   }
  ]
 },
 "2017": {
  "count": 5137,
  "commits": [
   {
    "date": "06 Nov",
    "author": "Saurabh",
    "msg": "[fix] set skip_errors params from data import tool (#4438)"
   },
   {
    "date": "11 Apr",
    "author": "Nabin Hait",
    "msg": "bom traversing: argument mutable issue"
   },
   {
    "date": "25 Sep",
    "author": "Rushabh Mehta",
    "msg": "[fix] naming only once"
   },
   {
    "date": "28 Jul",
    "author": "Rushabh Mehta",
    "msg": "User Permissions Redesign (#10006)"
   },
   {
    "date": "17 Jul",
    "author": "Rushabh Mehta",
    "msg": "[refactor] party.js get_party_details (#9888)"
   },
   {
    "date": "02 Mar",
    "author": "Nabin Hait",
    "msg": "Update db_query.py"
   },
   {
    "date": "20 Jan",
    "author": "Rushabh Mehta",
    "msg": "[cleanup] timeline sorting"
   },
   {
    "date": "07 Mar",
    "author": "Nabin Hait",
    "msg": "Set new name in warehouse_name on rename of warehosue"
   },
   {
    "date": "09 Jan",
    "author": "Nabin Hait",
    "msg": "Update auto_email_report.py"
   },
   {
    "date": "28 Jun",
    "author": "mbauskar",
    "msg": "[fix] handle email exception if email account is not configured"
   },
   {
    "date": "11 Sep",
    "author": "Nabin Hait",
    "msg": "[fix] Actual amount for budget variance report"
   },
   {
    "date": "10 Jul",
    "author": "mbauskar",
    "msg": "[docs] corrected the filename from sms_setting2 -> sms_settings2"
   }
  ]
 },
 "2018": {
  "count": 5046,
  "commits": [
   {
    "date": "26 Feb",
    "author": "tundebabzy",
    "msg": "change in Subscription Settings"
   },
   {
    "date": "17 Oct",
    "author": "Rohit Waghchaure",
    "msg": "[Fix] Report Addresses And Contacts not working"
   },
   {
    "date": "08 Apr",
    "author": "Faris Ansari",
    "msg": "[build] Don't minify css files if they are part of project (#5405)"
   },
   {
    "date": "04 Oct",
    "author": "Zlash65",
    "msg": "service_stop_date should be editable after submit"
   },
   {
    "date": "20 May",
    "author": "Gaurav Naik",
    "msg": "Initialized dynamic link on Warehouse (#14135)"
   },
   {
    "date": "05 Jun",
    "author": "Shreya Shah",
    "msg": "Fix currency exchange tests (#14356)"
   },
   {
    "date": "29 Oct",
    "author": "deepeshgarg007",
    "msg": "Clear datepicker if value or datepicker is not available"
   },
   {
    "date": "31 Oct",
    "author": "Nabin Hait",
    "msg": "fix(debug): Print query if debug true"
   },
   {
    "date": "14 May",
    "author": "Jamsheer",
    "msg": "Attendance Request - half day check is enabled"
   },
   {
    "date": "16 May",
    "author": "Ranjith",
    "msg": "fields in salary detail, copy data from salary component on change"
   },
   {
    "date": "13 Mar",
    "author": "Dhaifallah Alwadani",
    "msg": "Improve RTL header and sidebar for mobile view (#5082)"
   },
   {
    "date": "13 Jun",
    "author": "Rohit Waghchaure",
    "msg": "[Fix] Travis for test_material_consumption"
   }
  ]
 },
 "2019": {
  "count": 7495,
  "commits": [
   {
    "date": "20 Oct",
    "author": "Mohamud Amin Ali",
    "msg": "fix: appropriate annotations in BMI"
   },
   {
    "date": "09 Apr",
    "author": "Suraj Shetty",
    "msg": "fix: Do not render review section for new(local) documents"
   },
   {
    "date": "23 Jan",
    "author": "Anurag Mishra",
    "msg": "intitial commit"
   },
   {
    "date": "11 Dec",
    "author": "scmmishra",
    "msg": "Refactored student creation"
   },
   {
    "date": "07 Jan",
    "author": "Aditya Hase",
    "msg": "feat(recorder): Pagination on RecorderDetail component"
   },
   {
    "date": "27 Nov",
    "author": "Suraj Shetty",
    "msg": "fix: Reivew pill font size"
   },
   {
    "date": "23 Sep",
    "author": "Pranav Nachanekar",
    "msg": "Added test cases"
   },
   {
    "date": "17 Oct",
    "author": "Aditya Hase",
    "msg": "feat(redis-wrapper): Add support for LRANGE"
   },
   {
    "date": "23 Jul",
    "author": "Aditya Hase",
    "msg": "perf(travis): Use yarn cacher"
   },
   {
    "date": "23 Apr",
    "author": "Rushabh Mehta",
    "msg": "fix(style): buttons in address and contact"
   },
   {
    "date": "02 Sep",
    "author": "Himanshu Warekar",
    "msg": "fix: ignore-xss in webpage for html editor"
   },
   {
    "date": "13 Aug",
    "author": "Suraj Shetty",
    "msg": "fix: Re-organise code"
   }
  ]
 },
 "2020": {
  "count": 8578,
  "commits": [
   {
    "date": "12 May",
    "author": "Deepesh Garg",
    "msg": "fix: Account shortcut in desk page"
   },
   {
    "date": "08 Jul",
    "author": "Chinmay D. Pai",
    "msg": "fix: prevent rendering arbitrary html"
   },
   {
    "date": "21 Sep",
    "author": "Shivam Mishra",
    "msg": "fix: kanban height and spacing"
   },
   {
    "date": "30 May",
    "author": "karthikeyan5",
    "msg": "fix(ewb): remove checksum validation for TRANSIN"
   },
   {
    "date": "24 Jul",
    "author": "Mangesh-Khairnar",
    "msg": "fix(paytm-integration): simplify code and remove additional loop"
   },
   {
    "date": "06 May",
    "author": "Shivam Mishra",
    "msg": "feat: allow number cards in sync"
   },
   {
    "date": "11 May",
    "author": "Shivam Mishra",
    "msg": "feat: expand all sections before tour"
   },
   {
    "date": "16 Mar",
    "author": "Alirio Castro",
    "msg": "feat: Indicate orientation for PDF file (#9660)"
   },
   {
    "date": "30 Oct",
    "author": "Shivam Mishra",
    "msg": "refactor(onboarding): update step doctype"
   },
   {
    "date": "01 Sep",
    "author": "prssanna",
    "msg": "fix: kanban card spacing"
   },
   {
    "date": "18 Apr",
    "author": "Faris Ansari",
    "msg": "feat: Page Builder based on Tailwind"
   },
   {
    "date": "05 May",
    "author": "gavin",
    "msg": "chore(CODEOWNERS): update and style"
   }
  ]
 },
 "2021": {
  "count": 8058,
  "commits": [
   {
    "date": "19 Jul",
    "author": "Deepesh Garg",
    "msg": "fix: Remove for update flag from aggregate functions"
   },
   {
    "date": "11 Oct",
    "author": "Subin Tom",
    "msg": "added new section in gst settings page"
   },
   {
    "date": "06 Jul",
    "author": "Deepesh Garg",
    "msg": "fix: Purchase Invoice advance test case"
   },
   {
    "date": "19 Mar",
    "author": "mergify[bot]",
    "msg": "chore: Update frappe-charts (bp #12617) (#12618)"
   },
   {
    "date": "08 Feb",
    "author": "Suraj Shetty",
    "msg": "fix: Do not re-use call popup if call ID is different"
   },
   {
    "date": "27 Oct",
    "author": "GangaManoj",
    "msg": "fix: Remove redundant code"
   },
   {
    "date": "28 Dec",
    "author": "marination",
    "msg": "chore: Added .md file to explain stock ageing business logic"
   },
   {
    "date": "16 Mar",
    "author": "Anurag Mishra",
    "msg": "fix: added also for leave applier as requested"
   },
   {
    "date": "01 Dec",
    "author": "GangaManoj",
    "msg": "fix: Create Depreciation Schedules properly for existing Assets"
   },
   {
    "date": "20 Apr",
    "author": "Suraj Shetty",
    "msg": "fix(treeview): Accept filters as kwargs to avoid TypeError (#12920)"
   },
   {
    "date": "26 Jun",
    "author": "leela",
    "msg": "fix: workspace loading error"
   },
   {
    "date": "28 Aug",
    "author": "Aradhya-Tripathi",
    "msg": "feat: added support for orderby"
   }
  ]
 },
 "2022": {
  "count": 6247,
  "commits": [
   {
    "date": "05 Mar",
    "author": "phot0n",
    "msg": "fix: set_next_val function for sequences"
   },
   {
    "date": "10 Mar",
    "author": "Pruthvi Patel",
    "msg": "fix: Consider title field only if it's value exists (#16236)"
   },
   {
    "date": "12 Dec",
    "author": "Ankush Menat",
    "msg": "refactor!: Remove activity feed (#19241)"
   },
   {
    "date": "01 Mar",
    "author": "marination",
    "msg": "refactor: Convert to QB, added test file, removed white space"
   },
   {
    "date": "18 May",
    "author": "Suraj Shetty",
    "msg": "fix: Check if email account exists before picking signature"
   },
   {
    "date": "03 Feb",
    "author": "marination",
    "msg": "chore: Add `moment` to bundle instead of injection via script tag"
   },
   {
    "date": "17 Jan",
    "author": "Suraj Shetty",
    "msg": "fix: Pass SQL string of lastupdate instead of normal string"
   },
   {
    "date": "20 Dec",
    "author": "barredterra",
    "msg": "fix: button label"
   },
   {
    "date": "24 Jun",
    "author": "Suraj Shetty",
    "msg": "chore: Remove unused libraries and files"
   },
   {
    "date": "16 May",
    "author": "Ankush Menat",
    "msg": "fix: disable pricing rules for internal transfers (#31034)"
   },
   {
    "date": "05 Jan",
    "author": "Saqib Ansari",
    "msg": "fix: failing tests of first response time (#29153)"
   },
   {
    "date": "13 Aug",
    "author": "Sagar Sharma",
    "msg": "fix: check item_code in all rows of po_items (#31741)"
   }
  ]
 },
 "2023": {
  "count": 5689,
  "commits": [
   {
    "date": "11 Feb",
    "author": "Raffael Meyer",
    "msg": "fix: list view for Terms and Conditions (#33925)"
   },
   {
    "date": "07 Nov",
    "author": "David Arnold",
    "msg": "fix(integration): preserver data json formatting on update"
   },
   {
    "date": "06 Jun",
    "author": "s-aga-r",
    "msg": "fix(test): `test_stock_reservation_against_sales_order`"
   },
   {
    "date": "20 Aug",
    "author": "ruthra kumar",
    "msg": "fix: include gain/loss journal in AR/AP reports"
   },
   {
    "date": "11 Aug",
    "author": "Ankush Menat",
    "msg": "chore: mergify - update stable branches"
   },
   {
    "date": "10 Aug",
    "author": "Deepesh Garg",
    "msg": "chore: Update customer/supplier names"
   },
   {
    "date": "16 Aug",
    "author": "Gursheen Anand",
    "msg": "fix: delete doc without filters"
   },
   {
    "date": "14 Sep",
    "author": "Suraj Shetty",
    "msg": "perf: Enqueue \"removing of index\" on web page save (#22409)"
   },
   {
    "date": "20 Apr",
    "author": "Rohit Waghchaure",
    "msg": "fix: limit stock reco issue"
   },
   {
    "date": "10 Aug",
    "author": "ruthra kumar",
    "msg": "fix: unhide `uom` and `stock_uom` fields in print view"
   },
   {
    "date": "31 Oct",
    "author": "Shariq Ansari",
    "msg": "chore: show add tab button always"
   },
   {
    "date": "03 Jun",
    "author": "Ankush Menat",
    "msg": "fix: Invalidate cache on rollback too"
   }
  ]
 },
 "2024": {
  "count": 5426,
  "commits": [
   {
    "date": "11 Feb",
    "author": "Ankush Menat",
    "msg": "fix(UX): usability of reset password page"
   },
   {
    "date": "26 Aug",
    "author": "Ponnusamy1-V",
    "msg": "fix: time picker doesn't show correct value"
   },
   {
    "date": "08 Oct",
    "author": "David Arnold",
    "msg": "refactor: Structure frappe.test.utils (green to green) (#28038)"
   },
   {
    "date": "08 Apr",
    "author": "Ankush Menat",
    "msg": "chore: shorten events tab"
   },
   {
    "date": "05 Nov",
    "author": "Khushi Rawat",
    "msg": "fix: add precision validation"
   },
   {
    "date": "22 Nov",
    "author": "Shariq Ansari",
    "msg": "fix: added FC login modal with verification code feature"
   },
   {
    "date": "13 Oct",
    "author": "David Arnold",
    "msg": "refactor: place mappers into read-only mode (#27956)"
   },
   {
    "date": "31 Dec",
    "author": "Hussain Nagaria",
    "msg": "fix: don't copy over API Key"
   },
   {
    "date": "02 Dec",
    "author": "rohitwaghchaure",
    "msg": "fix: incorrect Gross Margin on project (#44461)"
   },
   {
    "date": "18 Sep",
    "author": "Rushabh Mehta",
    "msg": "fix(style): Update icons, new design for /me"
   },
   {
    "date": "23 Dec",
    "author": "Mihir Kandoi",
    "msg": "feat: Create subcontracted PO from Material Request (#44745)"
   },
   {
    "date": "15 Oct",
    "author": "Sumit Bhanushali",
    "msg": "fix: forbid setting perm level as negative number"
   }
  ]
 },
 "2025": {
  "count": 7328,
  "commits": [
   {
    "date": "16 Dec",
    "author": "Ejaaz Khan",
    "msg": "fix: page buttons overflow issue"
   },
   {
    "date": "16 Nov",
    "author": "sokumon",
    "msg": "fix: export a icon for my workspaces"
   },
   {
    "date": "18 Jun",
    "author": "Sagar Vora",
    "msg": "fix: always defer access log insertion (#32976)"
   },
   {
    "date": "13 Jan",
    "author": "ruthra kumar",
    "msg": "refactor: save reconcile effect on reference table"
   },
   {
    "date": "19 Dec",
    "author": "ruthra kumar",
    "msg": "refactor: move receivables and payables outside of group"
   },
   {
    "date": "26 Aug",
    "author": "Rucha Mahabal",
    "msg": "feat: ability to edit properties of Studio Components"
   },
   {
    "date": "22 Apr",
    "author": "Ejaaz Khan",
    "msg": "fix: add translate to error message"
   },
   {
    "date": "24 Jan",
    "author": "Akhil Narang",
    "msg": "refactor: use an alternate key for handling expiry"
   },
   {
    "date": "30 Jan",
    "author": "Dany Robert",
    "msg": "fix: ignore expired batch for pick list"
   },
   {
    "date": "07 Jan",
    "author": "Ankush Menat",
    "msg": "perf: client-cache for defaults"
   },
   {
    "date": "06 Aug",
    "author": "khushi8112",
    "msg": "chore: format code"
   },
   {
    "date": "18 Sep",
    "author": "Hussain Nagaria",
    "msg": "refactor: remove unnecessary precision setting"
   }
  ]
 },
 "2026": {
  "count": 28247,
  "commits": [
   {
    "date": "16 Jun",
    "author": "Shrihari Mahabal",
    "msg": "feat: add manual reconcile for tombstoneless-delete orphans"
   },
   {
    "date": "08 Jun",
    "author": "shariquerik",
    "msg": "feat(FormLayout): resolve Currency code like desk get_field_currency"
   },
   {
    "date": "05 Jun",
    "author": "sokumon",
    "msg": "fix: only icon configuration message in developer mode"
   },
   {
    "date": "29 Aug",
    "author": "Ejaaz Khan",
    "msg": "fix(pfb): onboarding follow-ups from review"
   },
   {
    "date": "12 Nov",
    "author": "Kaushal Shriwas",
    "msg": "fix(print): editor lists every paper size print settings offers"
   },
   {
    "date": "22 Oct",
    "author": "Ejaaz Khan",
    "msg": "fix(webhook): clear the cached webhook list when one is deleted"
   },
   {
    "date": "05 Nov",
    "author": "Ejaaz Khan",
    "msg": "fix: match webhook content-type header case insensitively"
   },
   {
    "date": "10 Oct",
    "author": "Shllokkk",
    "msg": "fix: read customer group from the order in Item-wise Sales History"
   },
   {
    "date": "10 Aug",
    "author": "Shrihari Mahabal",
    "msg": "docs(attachments): document file and image support"
   },
   {
    "date": "15 Oct",
    "author": "Nabin Hait",
    "msg": "fix(telephony): disable sharing of voice call settings"
   },
   {
    "date": "18 Sep",
    "author": "Ejaaz Khan",
    "msg": "fix(pfb): field borders stay under layout"
   },
   {
    "date": "10 Jun",
    "author": "Ankush Menat",
    "msg": "perf: Remove pymysql import when using MariaDBClient (#39860)"
   }
  ]
 }
}
