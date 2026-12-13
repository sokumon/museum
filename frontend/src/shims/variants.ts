import { ref } from 'vue'

// Sketch's demo-state switcher, outside Sketch: every page shows its first
// state, which is always the real one.
export function useDemoState<T extends string>(_name: string, options: readonly T[]) {
  return ref(options[0])
}
