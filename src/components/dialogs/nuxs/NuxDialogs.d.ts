import {type Nux} from '#/state/queries/nuxs/nuxQueries'
export function useNuxDialogContext(): {
  activeNux: Nux | undefined
  dismissActiveNux: () => void
}
export function NuxDialogs(): React.ReactNode
