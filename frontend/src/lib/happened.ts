// What the world was like in each year: the web, the machines on people's
// desks, and the news everyone shared. Sources sit next to each line; lines
// marked "widely reported" are well-known events with no single source kept.

export type Moment = { when: string; text: string }

export const HAPPENED: Record<number, Moment[]> = {
  2011: [
    { when: '', text: 'Internet Explorer still had 40% of the web' }, // gs.statcounter.com browser-market-share yearly
    { when: 'Aug', text: 'Twitter open-sourced Bootstrap' }, // wikipedia Bootstrap
    { when: 'Oct', text: 'Siri arrived with the iPhone 4S' }, // widely reported
    { when: 'Oct', text: 'Steve Jobs died' }, // widely reported
  ],
  2012: [
    { when: 'Jan', text: 'Bootstrap 2 came out' }, // wikipedia Bootstrap
    { when: 'May', text: 'Samsung unveiled the Galaxy S III' }, // techcrunch 2012/05/03
    { when: 'Sep', text: 'The iPhone 5 went on sale' }, // wikipedia iPhone list
    { when: 'Oct', text: 'Windows 8 swapped the Start menu for tiles' }, // blogs.windows.com
  ],
  2013: [
    { when: 'Apr', text: 'jQuery 2.0 dropped Internet Explorer 6, 7 and 8' }, // blog.jquery.com
    { when: 'May', text: 'Facebook open-sourced React' }, // wikipedia React
    { when: 'Jun', text: 'The Snowden files were published' }, // widely reported
    { when: 'Aug', text: 'Bootstrap 3 went flat and mobile first' }, // wikipedia Bootstrap
  ],
  2014: [
    { when: 'Apr', text: 'Heartbleed broke OpenSSL' }, // wikipedia Heartbleed
    { when: 'Apr', text: 'Windows XP support ended' }, // support.microsoft.com
    { when: 'Sep', text: 'The iPhone 6 went big' }, // widely reported
    { when: '', text: 'Internet Explorer fell to 15% of the web' }, // statcounter yearly
  ],
  2015: [
    { when: 'Jul', text: 'Windows 10 arrived as a free upgrade' }, // wikiwand Windows 10
    { when: 'Sep', text: 'Node and io.js made up, as Node 4' }, // wikipedia Node.js
    { when: 'Sep', text: 'Python 3.5 brought async and await' }, // wikipedia History of Python
    { when: '', text: 'Internet Explorer fell to 11% of the web' }, // statcounter yearly
  ],
  2016: [
    { when: 'Mar', text: 'Eleven lines of left-pad broke npm' }, // wikipedia left-pad
    { when: 'Jul', text: 'Everyone was outside playing Pokémon Go' }, // widely reported
    { when: 'Sep', text: 'The iPhone 7 dropped the headphone jack' }, // widely reported
    { when: '', text: 'Internet Explorer fell to 6% of the web' }, // statcounter yearly
  ],
  2017: [
    { when: 'May', text: 'WannaCry locked up 200,000 computers' }, // widely reported
    { when: 'Nov', text: 'The iPhone X lost the home button' }, // widely reported
    { when: 'Dec', text: 'Bitcoin went past $10,000' }, // widely reported
  ],
  2018: [
    { when: 'Jan', text: 'Meltdown and Spectre broke every chip' }, // widely reported
    { when: 'May', text: 'GDPR filled every inbox with privacy emails' }, // widely reported
    { when: 'Jun', text: 'Microsoft agreed to buy GitHub' }, // wikipedia GitHub
    { when: 'Jul', text: 'Chrome began calling HTTP sites “Not secure”' }, // security.googleblog.com
  ],
  2019: [
    { when: 'Jan', text: 'GitHub made private repositories free' }, // wikipedia GitHub
    { when: 'Feb', text: 'React Hooks arrived' }, // wikipedia React
    { when: 'Apr', text: 'The first photo of a black hole' }, // widely reported
    { when: 'Oct', text: 'Python 3.8 was released' }, // wikipedia History of Python
  ],
  2020: [
    { when: 'Jan', text: 'Python 2 reached end of life' }, // python.org sunset-python-2
    { when: 'Mar', text: 'The world went home and onto video calls' }, // widely reported
    { when: 'Sep', text: 'Vue 3 was released' }, // wikipedia Vue
    { when: 'Dec', text: 'Flash Player was switched off' }, // wikipedia Flash
  ],
  2021: [
    { when: 'May', text: 'Bootstrap 5 dropped jQuery' }, // blog.getbootstrap.com
    { when: 'Jun', text: 'GitHub Copilot opened as a preview' }, // github.blog
    { when: 'Oct', text: 'Windows 11 was released' }, // techcrunch
    { when: 'Dec', text: 'Log4Shell scored a 10 out of 10' }, // rapid7
  ],
  2022: [
    { when: 'Mar', text: 'React 18 was released' }, // wikipedia React
    { when: 'Jun', text: 'Internet Explorer 11 was retired' }, // wikipedia IE11
    { when: 'Oct', text: 'Python 3.11 got much faster' }, // wikipedia History of Python
    { when: 'Nov', text: 'ChatGPT launched' }, // wikipedia ChatGPT
  ],
  2023: [
    { when: 'Feb', text: 'An Edge update switched IE11 off for good' }, // wikipedia IE11
    { when: 'Mar', text: 'GPT-4 was released' }, // wikipedia ChatGPT
    { when: 'Aug', text: 'Chandrayaan-3 landed near the Moon’s south pole' }, // space.com
    { when: 'Dec', text: 'Vue 2 reached end of life' }, // wikipedia Vue
  ],
  2024: [
    { when: 'Jul', text: 'A CrowdStrike update crashed 8.5 million PCs' }, // thewire
    { when: 'Sep', text: 'The iPhone 16 went on sale' }, // wikipedia iPhone list
    { when: 'Oct', text: 'Python 3.13 tried life without the GIL' }, // docs.python.org whatsnew 3.13
    { when: 'Dec', text: 'React 19 was released' }, // react.dev
  ],
  2025: [
    { when: 'May', text: 'Stack Overflow questions fell to 2009 levels' }, // blog.pragmaticengineer.com
    { when: 'Aug', text: 'GPT-5 was released' }, // wikipedia ChatGPT
    { when: 'Oct', text: 'Python 3.14 was released' }, // python.org 3.14.0
    { when: 'Oct', text: 'Windows 10 support ended' }, // support.microsoft.com
  ],
  2026: [
    { when: 'Jan', text: 'jQuery 4.0 was released' }, // blog.jquery.com
    { when: 'Feb', text: 'React moved to its own foundation' }, // wikipedia React
    { when: 'Feb', text: 'ChatGPT reached 900 million people a week' }, // wikipedia ChatGPT
    { when: 'Oct', text: 'Python 3.15 brought lazy imports' }, // python.org 3.15.0
  ],
}

// Frappe's own moments. These fly past in the travel tunnel, not in the list.
// Sources as in the research notes: GitHub API, frappe.io blog, discuss.frappe.io.
export const FRAPPE: Record<number, string[]> = {
  2011: ['wnframework and erpnext went up on GitHub', 'Web Notes dropped every other project for ERPNext'],
  2012: ['ERPNext 2.0 was released', 'ERPNext started calling itself an open source ERP', 'Web Notes moved to a new office'],
  2013: ['ERPNext 3.0 was released', 'ERPNext won an InfoWorld Bossie award', 'Free virtual machine images let anyone try it'],
  2014: ['frappe-bench went into beta', 'ERPNext 4 shipped with frappe.io', 'The first ERPNext Conference, in Matunga', 'The forum moved to Discourse'],
  2015: ['Web Notes became Frappe Technologies', 'The ERPNext Foundation was announced', 'ERPNext came to Android and iOS'],
  2016: ['ERPNext passed 1,000 stars on GitHub', 'ERPNext for Schools', 'The ERPNext Foundation was set up'],
  2017: ['The first European ERPNext conference, Frankfurt', 'A three-day conference in Mumbai', 'Frappe Framework got its own forum'],
  2018: ['The Foundation reached its $50,000 goal', 'MahaOnline rolled out ERPNext', 'A sprint and an unconference'],
  2019: ['ERPNext passed 5,000 stars on GitHub', 'A contribution sprint in Mumbai', 'Work began on Frappe Cloud'],
  2020: ['The Foundation became FOSS United', 'Frappe Cloud was released', 'Frappe Books launched', 'Zerodha’s Rainmatter invested in ERPNext'],
  2021: ['A comic, Tintin-like redesign', 'Frappe School opened', 'ERPNext reached 10,000 stars', 'The conference went online'],
  2022: ['HR moved into its own app', 'A sold-out conference at the Holiday Inn', 'Helpdesk, Insights and Gameplan launched'],
  2023: ['The conference became Frappeverse', 'Frappe Drive was introduced', 'ERPNext got a new logo'],
  2024: ['Frappe CRM launched', 'Ten years of conferences'],
  2025: ['The first Frappeverse Africa, in Nairobi', 'erpnext.com moved to frappe.io/erpnext', 'The Frappe Podcast started', 'Frappeverse Middle East, in Cairo'],
  2026: ['The community ran Frappeverse Africa', 'Frappeverse Mumbai', 'ERPNext reached 42,000 stars'],
}

// The welcome line on arrival is about the desk you are about to enter: what
// it was like, and one thing to try. The world stays on the travel screen,
// and Frappe's own history flies past in the tunnel.
export const WELCOME: Record<number, string> = {
  2011: 'Every click runs a fresh CGI script, so the whole page reloads. Before you log in, find the Debug link: it opens the error console, for anyone.',
  2012: 'Still CGI, still gradients. Keep an eye on the address bar: every page lives after index.cgi#!.',
  2013: 'The dark navbar has arrived. Open the desk and pick an app by its coloured icon.',
  2014: 'ERPNext is now an app sitting on Frappe. The coloured icons are still here; count how many you can find.',
  2015: 'The desk is live now. Open the same invoice in two tabs, change one, and see if the other notices.',
  2016: 'The desk went flat and purple. Open any list and look for the coloured status dots.',
  2017: 'Three versions shipped this year and you are in the last one, v10. The purple is #5e64ff, if anyone asks.',
  2018: 'Python 3 now runs beside Python 2, and nothing looks different. That was the point. Enjoy the purple; this is its last year.',
  2019: 'The desk is made of white cards now, one per module. Open Accounts and find the invoices inside it.',
  2020: 'The same white cards, after a year of polish. Spot the difference from 2019; it is all in the details.',
  2021: 'Workspaces have arrived, and you can edit them. Rearrange the sidebar; it all resets when you leave.',
  2022: 'HR has moved out into its own app, so the sidebar is a little shorter. Count what is left.',
  2023: 'Black buttons and quiet greys: this is Espresso. Look for the new ERPNext logo.',
  2024: 'Still Espresso, fifty-one releases into v15. Compare an invoice with 2023’s and hunt for the small changes.',
  2025: 'v15, ninety-four releases in: the longest-lived line yet. Everything you liked in 2024 is still where you left it.',
  2026: 'The desk has a dock and a sidebar now, and the address bar says /desk again. This is the museum’s own year.',
}
