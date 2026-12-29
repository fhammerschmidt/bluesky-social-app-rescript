import {type StyleProp, type ViewStyle} from 'react-native'

import {atoms as a, useTheme} from '#/alf'
import * as Menu from '#/components/Menu'
import {Text} from '#/components/Typography'
import {type AuxiliaryViewProps} from './types'

export {Provider} from './ContextMenuProvider'
export {
  ContainerItem,
  type MenuControlProps as ContextMenuControlProps,
  Divider,
  Group,
  Item,
  ItemIcon,
  ItemRadio,
  ItemText,
  LabelText,
  Root,
  useMenuContext as useContextMenuContext,
  useMenuControl as useContextMenuControl,
} from '#/components/Menu'

// native only
export function AuxiliaryView({}: AuxiliaryViewProps) {
  return null
}

export {Trigger} from './ContextMenuTrigger'

export function Outer({
  children,
  label,
  align: _align,
  style,
  onCloseAutoFocus,
}: {
  children: React.ReactNode
  label?: string
  /**
   * Native positions the menu against the message bubble explicitly; the web
   * dropdown is anchored by radix, so this is accepted only for parity.
   */
  align?: 'left' | 'right'
  style?: StyleProp<ViewStyle>
  onCloseAutoFocus?: (event: Event) => void
}) {
  const t = useTheme()
  return (
    <Menu.Outer style={style} onCloseAutoFocus={onCloseAutoFocus}>
      {label ? (
        <Text
          numberOfLines={1}
          style={[
            a.pl_sm,
            a.pt_md,
            a.pr_lg,
            a.pb_md,
            a.text_xs,
            t.atoms.text_contrast_medium,
          ]}>
          {label}
        </Text>
      ) : null}
      {children}
    </Menu.Outer>
  )
}
