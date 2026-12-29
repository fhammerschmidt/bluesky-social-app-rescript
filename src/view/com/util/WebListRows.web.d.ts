import {type ReactNode, type RefObject} from 'react'
import {type ListRenderItemInfo, type ViewProps} from 'react-native'

import {type ListProps} from './List.web'

type ScrollRoot = RefObject<HTMLDivElement | null> | null
export function useResizeObserver(
  ref: RefObject<Element | null>,
  onResize: undefined | ((w: number, h: number) => void),
): void
export function Visibility(props: {
  root?: ScrollRoot
  topMargin?: string
  bottomMargin?: string
  onVisibleChange: (isVisible: boolean) => void
  style?: ViewProps['style']
}): ReactNode
export function EdgeVisibility(props: {
  root?: ScrollRoot
  topMargin?: string
  bottomMargin?: string
  containerRef: RefObject<Element | null>
  onVisibleChange: (isVisible: boolean) => void
}): ReactNode
export function Row<ItemT>(props: {
  rowKey: string
  item: ItemT
  index: number
  renderItem:
    null | undefined | ((info: ListRenderItemInfo<ItemT>) => ReactNode)
  extraData: unknown
  onItemSeen: ListProps<ItemT>['onItemSeen']
  registerRowNode: (index: number, node: HTMLElement | null) => void
  observeRow: ((key: string, node: HTMLElement | null) => void) | undefined
}): ReactNode
export function FindablePlaceholder(props: {
  height: number
  text: string
}): ReactNode
