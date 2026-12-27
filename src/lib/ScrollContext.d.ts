import {type ReactNode} from 'react'
import {type ScrollHandlers} from 'react-native-reanimated'
export function useScrollHandlers(): ScrollHandlers<Record<string, unknown>>
export function ScrollProvider(
  props: {children: ReactNode} & ScrollHandlers<Record<string, unknown>>,
): ReactNode
