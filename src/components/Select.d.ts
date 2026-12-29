import {
  type ContentProps,
  type IconProps,
  type ItemIndicatorProps,
  type ItemProps,
  type ItemTextProps,
  type RootProps,
  type TriggerProps,
  type ValueProps,
} from '#/components/Select/types'

export function Root(props: RootProps): React.ReactNode
export function Trigger(props: TriggerProps): React.ReactNode
export function ValueText<T = unknown>(props: ValueProps<T>): React.ReactNode
export function Icon(props: IconProps): React.ReactNode
export function Content<T>(props: ContentProps<T>): React.ReactNode
export function Item(props: ItemProps): React.ReactNode
export function ItemText(props: ItemTextProps): React.ReactNode
export function ItemIndicator(props: ItemIndicatorProps): React.ReactNode
export function Separator(): React.ReactNode
export function useItemContext(): {
  selected: boolean
  hovered: boolean
  focused: boolean
  pressed: boolean
}
