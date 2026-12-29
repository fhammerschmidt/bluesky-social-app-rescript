export type ToggleMutationOptions<State> = {
  initialState: State
  runMutation: (previousState: State, nextIsOn: boolean) => Promise<State>
  onSuccess: (finalState: State) => void
}

export function useToggleMutationQueue<State>(
  options: ToggleMutationOptions<State>,
): (isOn: boolean) => Promise<State>
