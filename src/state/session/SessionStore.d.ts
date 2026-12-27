import {type Action, type State} from './SessionReducer'
export function make(): {
  getState: () => State
  subscribe: (listener: () => void) => () => void
  dispatch: (action: Action) => void
}
