import Home from './pages/Home.vue'
import Pile from './pages/Pile.vue'
import Inside from './pages/Inside.vue'
import Room from './pages/Room.vue'
import Machine from './pages/Machine.vue'
import Travel from './pages/Travel.vue'
import Timeline from './pages/Timeline.vue'
import About from './pages/About.vue'
import Stack from './pages/Stack.vue'
import Ideas from './pages/Ideas.vue'
import Walls from './pages/ideas/Walls.vue'
import Corridor from './pages/ideas/Corridor.vue'
import Invoice from './pages/ideas/Invoice.vue'
import Log from './pages/ideas/Log.vue'

export default [
  { path: '/', component: Home },
  { path: '/home/vertical', component: Home, props: { picker: 'sentence-v' } },
  { path: '/home/sentence', component: Home, props: { picker: 'sentence' } },
  { path: '/home/timeline', component: Home, props: { picker: 'scrub' } },
  { path: '/home/ruler', component: Home, props: { picker: 'ruler' } },
  { path: '/home/wheel', component: Home, props: { picker: 'wheel' } },
  { path: '/home/tape', component: Home, props: { picker: 'tape' } },
  { path: '/pile', component: Pile },
  { path: '/inside/:year', component: Inside, props: true },
  { path: '/room/:year', component: Room, props: true },
  { path: '/machine', component: Machine },
  { path: '/travel/:year', component: Travel, props: true },
  { path: '/timeline', component: Timeline },
  { path: '/about', component: About },
  { path: '/stack/:year', component: Stack, props: true },
  { path: '/ideas', component: Ideas },
  { path: '/ideas/walls', component: Walls },
  { path: '/ideas/corridor', component: Corridor },
  { path: '/ideas/invoice', component: Invoice },
  { path: '/ideas/log', component: Log },
]
