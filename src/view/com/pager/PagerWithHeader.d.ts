import type {ScrollView} from 'react-native'
import type {ComponentRef, JSX, MutableRefObject, ReactNode, Ref} from 'react'

import type {ListMethods} from '../util/List'
import type {PagerRef} from './Pager'

export interface PagerWithHeaderChildParams {
  headerHeight: number
  isFocused: boolean
  scrollElRef: MutableRefObject<
    ListMethods | ComponentRef<typeof ScrollView> | null
  >
}

export interface PagerWithHeaderProps {
  ref?: Ref<PagerRef>
  testID?: string
  children:
    | (((props: PagerWithHeaderChildParams) => JSX.Element) | null)[]
    | ((props: PagerWithHeaderChildParams) => JSX.Element)
  items: string[]
  isHeaderReady: boolean
  renderHeader?: ({
    setMinimumHeight,
  }: {
    setMinimumHeight: (height: number) => void
  }) => JSX.Element
  initialPage?: number
  onPageSelected?: (index: number) => void
  onCurrentPageSelected?: (index: number) => void
  allowHeaderOverScroll?: boolean
  /** Extra vertical clipping bounds for a header that must clip horizontally. */
  headerOverflowInset?: number
}
export function PagerWithHeader(props: PagerWithHeaderProps): ReactNode
