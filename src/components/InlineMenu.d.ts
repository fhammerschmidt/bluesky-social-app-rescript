import {
  type ItemIconProps,
  type ItemProps,
  type ItemRadioProps,
  type ItemTextProps,
  type LabelTextProps,
  type OuterProps,
  type RootProps,
  type TriggerProps,
} from '#/components/InlineMenu/types'

export {type MenuControlProps, useMenuControl} from '#/components/Menu'

export const Root: (props: RootProps) => React.ReactNode
export const Trigger: (props: TriggerProps) => React.ReactNode
export const Outer: (props: OuterProps) => React.ReactNode
export const Item: (props: ItemProps) => React.ReactNode
export const ItemText: (props: ItemTextProps) => React.ReactNode
export const ItemIcon: (props: ItemIconProps) => React.ReactNode
export const ItemRadio: (props: ItemRadioProps) => React.ReactNode
export const LabelText: (props: LabelTextProps) => React.ReactNode
export const Divider: () => React.ReactNode
