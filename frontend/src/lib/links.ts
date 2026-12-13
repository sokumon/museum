// Where the front door hands over to a year. In the Sketch prototype the
// years are recreations at /inside/<year>; on the server they are the real
// apps at /<year>/, outside this Vue app.
export const TOUR_KEY = 'museum:tour'

export function enterYear(year: number, tour = false) {
  if (tour) sessionStorage.setItem(TOUR_KEY, '1')
  else sessionStorage.removeItem(TOUR_KEY)
  location.assign(`/${year}/`)
}
