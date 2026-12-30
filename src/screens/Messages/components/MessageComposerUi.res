module Style = NativeStyle
module JsValue = Bindings.JsValue
module Ui = RescriptUi
module Animated = Reanimated

@module("#/env") external isAndroid: bool = "IS_ANDROID"
@module("#/env") external isIos: bool = "IS_IOS"
@module("#/env") external isWeb: bool = "IS_WEB"
@module("#/env") external isLiquidGlass: bool = "IS_LIQUID_GLASS"
@module("#/lib/constants") external maxDmGraphemeLength: int = "MAX_DM_GRAPHEME_LENGTH"
@module("unicode-segmenter/grapheme") external countGraphemes: string => int = "countGraphemes"

type haptics
@module("#/lib/haptics/Haptics") external useHaptics: unit => haptics = "useHaptics"
@send external confirm: haptics => unit = "confirm"

@module("react") external useTextState: (unit => string) => (string, string => unit) = "useState"

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: (unit => unit) => unit => unit = "useNonReactiveCallback"

type routeParams = {text: option<string>}
type route = {params: routeParams}
type navigation
@module("@react-navigation/native") external useRoute: unit => route = "useRoute"
@module("@react-navigation/native") external useNavigation: unit => navigation = "useNavigation"
@send external setParams: (navigation, routeParams) => unit = "setParams"

type node = NativeView.node
type inputElement = NativeTextInput.target

@get external rawReply: MessageReplies.context => Nullable.t<ConvoStateTypes.message> = "replyTo"
@val external requestFrame: (unit => unit) => unknown = "requestAnimationFrame"
type toastOptions = {@as("type") kind: [#error]}
@module("#/components/Toast") external toast: (string, toastOptions) => unit = "show"

type anchorRef = NativeView.anchorRef
@module("#/alf") external nativeRef: anchorRef => option<anchorRef> = "native"
type spaces = {sm: float, md: float, lg: float}
type tokens = {space: spaces}
@module("#/alf") external tokens: tokens = "tokens"
type platformNumber = {web: float, @as("default") default_: float}
@module("#/alf") external platformNumber: platformNumber => float = "platform"
type platformStyle = {native: Style.t, web: Style.t}
@module("#/alf") external platformStyle: platformStyle => Style.t = "platform"
@module("#/alf") @scope("utils") external alpha: (string, float) => string = "alpha"
@get external themeName: Ui.theme => string = "name"
@get external contrast100: Ui.palette => string = "contrast_100"
@get external white: Ui.palette => string = "white"
@get external bgContrast50: Ui.themeAtoms => Ui.colorAtom = "bg_contrast_50"
@module("#/alf") @scope("atoms") external roundedXl: Style.t = "rounded_xl"
@module("#/alf") @scope("atoms") external z30: Style.t = "z_30"
@module("#/alf") @scope("atoms") external inset0: Style.t = "inset_0"
@module("#/alf") @scope("atoms") external pbLg: Style.t = "pb_lg"
@module("#/alf") @scope("atoms") external ptSm: Style.t = "pt_sm"
@module("#/alf") @scope("atoms") external pxLg: Style.t = "px_lg"
@module("#/alf") @scope("atoms") external ptXs: Style.t = "pt_xs"
@module("#/alf") @scope("atoms") external plLg: Style.t = "pl_lg"
@module("#/alf") @scope("atoms") external left0: Style.t = "left_0"
@module("#/alf") @scope("atoms") external right0: Style.t = "right_0"

module AnchorView = NativeView.Anchor

module GlassContainer = {
  type props = {style: Style.t, spacing: float, children: React.element}
  @module("expo-glass-effect") external make: React.component<props> = "GlassContainer"
}

module Glass = {
  type props = {
    isInteractive?: bool,
    pointerEvents?: [#none],
    glassEffectStyle: [#regular],
    style: Style.t,
    tintColor: string,
    fallbackStyle: Style.t,
    children?: React.element,
  }

  @module("#/components/GlassView") external make: React.component<props> = "GlassView"
}

type emoji = {@as("native") native_: string}

module EmojiRoot = {
  type props = {
    onEmojiSelect: emoji => unit,
    nextFocusRef: unit => Nullable.t<inputElement>,
    children: React.element,
  }

  @module("#/components/EmojiPicker/EmojiPicker") external make: React.component<props> = "Root"
}

type emojiControl = {isOpen: bool}
type trigger = {props: dict<unknown>, state: Ui.interaction, control: emojiControl}

module EmojiTrigger = {
  type props = {label: string, children: trigger => React.element}
  @module("#/components/EmojiPicker/EmojiPicker") external make: React.component<props> = "Trigger"
}

@module("#/components/EmojiPicker/EmojiPicker")
external emojiPicker: React.component<dict<unknown>> = "Picker"

module PressableScale = {
  type props = {
    accessibilityRole: [#button],
    accessibilityLabel: string,
    accessibilityHint: string,
    hitSlop: Ui.hitSlop,
    targetScale: float,
    style: Style.t,
    onPress: unit => unit,
    disabled: bool,
    children: React.element,
  }

  @module("#/lib/custom-animations/PressableScale")
  external make: React.component<props> = "PressableScale"
}

module Loader = {
  type props = {size: [#md], fill: string, style: Style.t}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

module ScrollEdgeEffect = {
  type props = {edge: [#bottom], effect: [#soft], children: React.element}

  @module("@bsky.app/expo-scroll-edge-effect")
  external make: React.component<props> = "ScrollEdgeEffect"
}

module Gradient = {
  type props = {
    style: Style.t,
    start: array<float>,
    end: array<float>,
    colors: array<string>,
    children: React.element,
  }

  @module("expo-linear-gradient") external make: React.component<props> = "LinearGradient"
}

// This intentionally reproduces the original sparse native style array.
@new external styleArray: int => array<Style.t> = "Array"

let nativeGradientStyle = () => {
  let styles = styleArray(5)
  styles->Array.setUnsafe(0, ptSm)
  styles->Array.setUnsafe(1, pxLg)
  styles->Array.setUnsafe(3, pbLg)
  styles->Array.setUnsafe(4, Ui.wFull)
  Style.Array(styles)
}

@val external undefinedElement: React.element = "undefined"
