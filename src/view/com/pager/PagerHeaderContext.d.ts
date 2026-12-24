import {type Context, type ReactElement, type ReactNode} from 'react'
import {type SharedValue} from 'react-native-reanimated'
type HeaderContext = {scrollY: SharedValue<number>; headerHeight: number}
export const PagerHeaderContext: Context<HeaderContext | null>
export function PagerHeaderProvider(
  props: HeaderContext & {children: ReactNode},
): ReactElement
export function usePagerHeaderContext(): HeaderContext | null
