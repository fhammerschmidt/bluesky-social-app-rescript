import {type StyleProp, type ViewStyle} from 'react-native'

import {type GalleryRef} from './types'

export {Bleed, useGalleryBleed} from './Bleed'
export {useGalleryContext} from './GalleryContext'
export {ITEM_GAP} from './galleryOffsets'
export {PageDots} from './PageDots'
export type {GalleryRef}

export type ItemFocusProps = {
  focusRef: React.RefCallback<unknown>
  tabIndex: 0 | -1 | undefined
  onFocus: () => void
}

export function useItemCursorStyle(): StyleProp<ViewStyle> | undefined
export function Root(props: {
  children?: React.ReactNode
  footer?: React.ReactNode
  label: string
  testID?: string
  ref?: React.Ref<GalleryRef>
  stretch?: boolean
  snapToItems?: boolean
  onIndexChange?: (index: number, previousIndex: number) => void
}): React.JSX.Element
export function Item(props: {
  children: React.ReactNode | ((focusProps: ItemFocusProps) => React.ReactNode)
  label?: string
  testID?: string
}): React.JSX.Element
