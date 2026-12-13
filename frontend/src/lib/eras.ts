// The look of each era. The museum stage borrows the era's light and accent,
// and the period window redraws Chronos Trading Co. the way that era drew it.
// These are deliberate period colours, so they are raw values, not theme tokens.

export type EraKey = 'webnotes' | 'bootstrap' | 'flatdesk' | 'cards' | 'workspace' | 'espresso' | 'now'

export type Era = {
  key: EraKey
  from: number
  to: number
  name: string
  mood: string
  accent: string
  glow: string
  url: string
  chrome: 'glossy' | 'flat' | 'minimal'
  // The desk's own page background: the docked ruler takes this colour.
  desk: string
}

export const ERAS: Era[] = [
  { key: 'webnotes', from: 2011, to: 2012, name: 'Web 2.0 gloss', mood: 'Gradients, Verdana and a CGI script behind every click',
    accent: '#f5a524', glow: 'rgba(245,165,36,0.28)', url: 'erp.chronostrading.com/index.cgi#!List/Sales Invoice', chrome: 'glossy', desk: '#eef2f6' },
  { key: 'bootstrap', from: 2013, to: 2015, name: 'The Bootstrap years', mood: 'A dark navbar, panels, and coloured app icons',
    accent: '#5bc0de', glow: 'rgba(91,192,222,0.24)', url: 'chronostrading.com/desk#List/Sales Invoice', chrome: 'flat', desk: '#f5f5f5' },
  { key: 'flatdesk', from: 2016, to: 2018, name: 'The purple desk', mood: 'Flat lists, indicator dots and that famous #5e64ff',
    accent: '#7b80ff', glow: 'rgba(94,100,255,0.28)', url: 'chronostrading.com/desk#List/Sales Invoice/List', chrome: 'flat', desk: '#fafbfc' },
  { key: 'cards', from: 2019, to: 2020, name: 'Modules as cards', mood: 'Python 3 only, and a desk made of white cards',
    accent: '#8f95ff', glow: 'rgba(124,131,255,0.24)', url: 'chronostrading.com/desk#List/Sales Invoice/List', chrome: 'minimal', desk: '#f5f7fa' },
  { key: 'workspace', from: 2021, to: 2022, name: 'Workspaces', mood: 'Blue buttons, shortcuts and pages you can edit',
    accent: '#2490ef', glow: 'rgba(36,144,239,0.26)', url: 'chronostrading.com/app/sales-invoice', chrome: 'minimal', desk: '#ffffff' },
  { key: 'espresso', from: 2023, to: 2025, name: 'Espresso', mood: 'Black buttons, quiet greys, the frappe-ui era',
    accent: '#f4f4f5', glow: 'rgba(244,244,245,0.14)', url: 'chronostrading.com/app/sales-invoice', chrome: 'minimal', desk: '#ffffff' },
  { key: 'now', from: 2026, to: 2026, name: 'Today', mood: 'A dock, a sidebar, and the museum itself',
    accent: '#7ee2b8', glow: 'rgba(126,226,184,0.22)', url: 'chronostrading.com/desk/sales-invoice', chrome: 'minimal', desk: '#ffffff' },
]

export const eraOf = (y: number) => ERAS.find((e) => y >= e.from && y <= e.to) ?? ERAS[ERAS.length - 1]

// The desk behind a year. 2011 is shown as the real login screenshot, which sits
// on its own grey page.
export const deskOf = (y: number) => (y === 2011 ? '#dddddd' : eraOf(y).desk)

// Chronos Trading Co., the clock shop that lives in every year.
export const INVOICES = [
  { id: 1, customer: 'Hari Lal & Sons', amount: 48500, status: 'Paid' },
  { id: 2, customer: 'Meridian Watch Works', amount: 112000, status: 'Unpaid' },
  { id: 3, customer: 'Blue Lagoon Clocks', amount: 23750, status: 'Overdue' },
  { id: 4, customer: 'Sundial Supply Co.', amount: 9800, status: 'Draft' },
  { id: 5, customer: 'Pendulum & Co.', amount: 67200, status: 'Paid' },
]

export const inr = (n: number) => '₹ ' + new Intl.NumberFormat('en-IN').format(n)

// How each era named its invoices.
export const invoiceName = (era: EraKey, id: number, year: number) => {
  const n = String(id).padStart(5, '0')
  if (era === 'webnotes') return `INV/${String(year).slice(2)}-${String(year + 1).slice(2)}/${n}`
  if (era === 'bootstrap') return `SINV-${n}`
  if (era === 'flatdesk' || era === 'cards') return `SINV-${String(year).slice(2)}-${n}`
  return `ACC-SINV-${year}-${n}`
}
