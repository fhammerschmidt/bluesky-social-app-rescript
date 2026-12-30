import {useSaveNux} from '#/state/queries/nuxs/nuxQueries'
export type PolicyUpdateState = {
  completed: boolean
  complete: () => void
}
type Flags = {
  nuxIsReady: boolean
  nuxIsCompleted: boolean
  nuxIsOptimisticallyCompleted: boolean
  completedForDevice: boolean | undefined
}
export function usePolicyUpdateState(input: {
  enabled: boolean
}): PolicyUpdateState
export function computeCompletedState(flags: Flags): boolean
export function syncCompletedState(
  flags: Flags & {
    save: ReturnType<typeof useSaveNux>['mutate']
    setCompletedForDevice: (value: boolean) => void
  },
): void
export function usePreemptivelyCompleteActivePolicyUpdate(): () => void
