import {type Context} from 'react'

export type Breakpoint = 'gtPhone' | 'gtMobile' | 'gtTablet'
export const BREAKPOINTS: {
  readonly phone: 500
  readonly mobile: 800
  readonly tablet: 1300
  readonly rightNav: 1100
}
export const BreakpointWidthContext: Context<number | undefined>
export function getBreakpoints(width: number): Record<Breakpoint, boolean> & {
  activeBreakpoint: Breakpoint | undefined
}
export function getLayoutBreakpoints(width: number): {
  rightNavVisible: boolean
  centerColumnOffset: boolean
  leftNavMinimal: boolean
}
export function shouldCenterNativeTabletContent(props: {
  gtMobile: boolean
  isWithinDialog: boolean
  isWithinSplitView: boolean
  isWithinOffsetView: boolean
  disabled?: boolean
}): boolean
