import {type ReactElement} from 'react'

export {Panel, PanelGroup, PanelIcon, PanelText} from './Toggle/Panel'
export {
  BaseRadio,
  Checkbox,
  createSharedToggleStyles,
  LabelText,
  Radio,
  RadioWithLabel,
} from './Toggle/ToggleChoice'
export {Group, type GroupProps} from './Toggle/ToggleGroup'
export {
  Item,
  type ItemProps,
  type ItemState,
  useItemContext,
} from './Toggle/ToggleItem'
export function Switch(): ReactElement
export const Platform: typeof Switch
