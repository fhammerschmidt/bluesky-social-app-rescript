import {
  type LayoutChangeEvent,
  type ScrollView,
  type StyleProp,
  type ViewStyle,
} from 'react-native'

import {type ListMethods, type ListProps} from '#/view/com/util/List'
import {type DialogInnerProps} from '#/components/Dialog/types'
export {
  useDialogContext,
  useDialogControl,
} from '#/components/Dialog/DialogContext'
export {Backdrop, Outer} from '#/components/Dialog/DialogPresentation'
export {Header, HeaderText} from '#/components/Dialog/DialogShared'
export {useAutoOpen} from '#/components/Dialog/DialogUtils'
export * from '#/components/Dialog/types'
export {Input} from '#/components/forms/TextField'
/** @deprecated Use ScrollableInner. */
export function Inner(props: DialogInnerProps): React.ReactNode
export function ScrollableInner(
  props: DialogInnerProps & {
    ref?: React.Ref<React.ComponentRef<typeof ScrollView>>
  },
): React.ReactNode
export function InnerFlatList(
  props: ListProps & {
    ref?: React.Ref<ListMethods>
    label?: string
    webInnerStyle?: StyleProp<ViewStyle>
    webInnerContentContainerStyle?: StyleProp<ViewStyle>
    footer?: React.ReactNode
  },
): React.ReactNode
export function FlatListFooter(props: {
  children: React.ReactNode
  onLayout?: (event: LayoutChangeEvent) => void
  border?: boolean
}): React.ReactNode
export function Handle(props: {
  difference?: boolean
  fill?: string
}): React.ReactNode
export function Close(): React.ReactNode
