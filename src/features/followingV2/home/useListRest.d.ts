import {type ScrollHandlers} from 'react-native-reanimated'
export const LIST_REST_QUIET_MS: number
export function useListRest(
  inner: ScrollHandlers<Record<string, unknown>>,
  enabled: boolean,
): {
  scrollHandlers: ScrollHandlers<Record<string, unknown>>
  onLayout: () => void
  atRest: () => Promise<void>
}
