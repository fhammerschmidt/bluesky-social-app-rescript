export function useInteractionState(): {
  state: boolean
  onIn: () => void
  onOut: () => void
}
