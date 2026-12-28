import {type Breakpoint} from './breakpointsShared'
export {type Breakpoint, BreakpointWidthContext} from './breakpointsShared'
export function useBreakpoints(): Record<Breakpoint, boolean> & {
  activeBreakpoint: Breakpoint | undefined
}
export function useLayoutBreakpoints(): {
  rightNavVisible: boolean
  centerColumnOffset: boolean
  leftNavMinimal: boolean
}
