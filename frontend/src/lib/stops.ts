import { byYear } from '../data'
import { eraOf } from './eras'

// Exhibit stops: numbered markers pinned onto a year's screen, like the
// audio-guide numbers beside a painting. x and y are percentages of the stage.
export type Stop = { x: number; y: number; title: string; body: string }

// 2011 is read from the real source: cgi-bin/core/page/login_page.
const Y2011: Stop[] = [
  { x: 32.6, y: 25.5, title: 'A form made of a table',
    body: 'The login form is an HTML <table> with cellspacing 8, and every style is written inline. No stylesheet is needed to draw it.' },
  { x: 65.5, y: 20.5, title: 'A page is a record',
    body: 'This screen is a Page stored in the database. It ships as login_page.txt beside its own HTML and JavaScript.' },
  { x: 32.6, y: 58.8, title: 'Debug, for everyone',
    body: 'The Debug link opens the framework’s error console. In 2011 it sat on the login page, for every visitor.' },
]

export function stopsFor(year: number): Stop[] {
  if (year === 2011) return Y2011
  const y = byYear(year)
  const era = eraOf(year)
  return [
    { x: 19, y: 2.8, title: era.name, body: `${era.mood}.` },
    { x: 55, y: 30, title: `What changed in ${year}`, body: y.note },
  ]
}
