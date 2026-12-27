import {type ScrollHandlers, type SharedValue} from 'react-native-reanimated'

import {type SettleAtTopHandlers} from './useSettleAtTop'
export type ListScrollReports = SettleAtTopHandlers & {onReachTop: () => void}
export function useSettleScrollHandlers(
  inner: ScrollHandlers<Record<string, unknown>>,
  handlers: ListScrollReports | undefined,
  offsetY: SharedValue<number>,
): ScrollHandlers<Record<string, unknown>>
