import {type GestureResponderEvent, type View} from 'react-native'
import {type LinkProps as RNLinkProps} from '@react-navigation/native'

import {type FlatNavigatorParams} from '#/lib/routes/types'
import {type TextStyleProp} from '#/alf'
import {type ButtonProps} from '#/components/Button'
import {type TextProps} from '#/components/Typography'

export {useButtonContext as useLinkContext} from '#/components/Button'

type BaseLinkProps = {
  testID?: string

  to: RNLinkProps<FlatNavigatorParams> | string

  /**
   * The React Navigation `StackAction` to perform when the link is pressed.
   */
  action?: 'push' | 'replace' | 'navigate'

  /**
   * If true, will warn the user if the link text does not match the href.
   *
   * Note: atm this only works for `InlineLink`s with a string child.
   */
  disableMismatchWarning?: boolean

  /**
   * Callback for when the link is pressed. Prevent default and return `false`
   * to exit early and prevent navigation.
   *
   * DO NOT use this for navigation, that's what the `to` prop is for.
   */
  onPress?: (e: GestureResponderEvent) => void | false

  /**
   * Callback for when the link is long pressed (on native). Prevent default
   * and return `false` to exit early and prevent default long press hander.
   */
  onLongPress?: (e: GestureResponderEvent) => void | false

  /**
   * Web-only attribute. Sets `download` attr on web.
   */
  download?: string

  /**
   * Native-only attribute. If true, will open the share sheet on long press.
   */
  shareOnLongPress?: boolean

  /**
   * Whether the link should be opened through the redirect proxy.
   */
  shouldProxy?: boolean

  /**
   * On native, try handing the link off to an installed app before falling back
   * to the browser flow.
   */
  preferNativeApp?: boolean

  /**
   * iOS only. Wraps the link in a peek menu: long-pressing previews the live
   * page in an in-app browser (morphing into it on tap when the in-app browser
   * preference is on), with a share action in the menu. No-op elsewhere.
   */
  peek?: boolean

  /**
   * Web only
   */
  onMouseEnter?: () => void
  /**
   * Web only
   */
  onMouseLeave?: () => void
}

export function useLink(
  props: BaseLinkProps & {
    displayText: string
    overridePresentation?: boolean
    shouldProxy?: boolean
  },
): {
  isExternal: boolean
  href: string
  onPress: (event: GestureResponderEvent) => void
  onLongPress: (event: GestureResponderEvent) => void
  openExternally: () => void
}

export type LinkProps = Omit<BaseLinkProps, 'disableMismatchWarning'> &
  Omit<ButtonProps, 'onPress' | 'disabled'> & {
    overridePresentation?: boolean
    /**
     * Forwarded to the underlying `Button`, e.g. for a roving focus target.
     */
    ref?: React.Ref<React.ComponentRef<typeof View>>
    /**
     * Web-only attribute. Overrides the default `rel` attr on web.
     */
    rel?: string
  }

export function Link(props: LinkProps): React.JSX.Element

export type InlineLinkProps = React.PropsWithChildren<
  BaseLinkProps &
    TextStyleProp &
    Pick<TextProps, 'selectable' | 'numberOfLines' | 'emoji'> &
    Pick<ButtonProps, 'label' | 'accessibilityHint' | 'onFocus' | 'onBlur'> & {
      disableUnderline?: boolean
      title?: TextProps['title']
      overridePresentation?: boolean
    }
>

export function InlineLinkText(props: InlineLinkProps): React.JSX.Element
export function SimpleInlineLinkText(
  props: Omit<
    InlineLinkProps,
    | 'to'
    | 'action'
    | 'disableMismatchWarning'
    | 'overridePresentation'
    | 'onLongPress'
    | 'shareOnLongPress'
    | 'preferNativeApp'
  > & {to: string},
): React.JSX.Element
export function WebOnlyInlineLinkText(
  props: Omit<InlineLinkProps, 'onLongPress'>,
): React.JSX.Element

export function createStaticClick(
  onPressHandler: Exclude<BaseLinkProps['onPress'], undefined>,
): {to: string; onPress: Exclude<BaseLinkProps['onPress'], undefined>}
export function createStaticClickIfUnmodified(
  onPressHandler: Exclude<BaseLinkProps['onPress'], undefined>,
): {onPress: Exclude<BaseLinkProps['onPress'], undefined>}
export function isClickEventWithMetaKey(e: GestureResponderEvent): boolean
export function isClickTargetExternal(e: GestureResponderEvent): boolean | ''
export function isModifiedClickEvent(e: GestureResponderEvent): boolean
export function shouldClickOpenNewTab(e: GestureResponderEvent): boolean
