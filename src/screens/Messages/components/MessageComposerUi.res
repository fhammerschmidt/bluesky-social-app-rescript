module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Ui = RescriptUi
module Animated = Bindings.Reanimated

@module("#/env") external isAndroid: bool = "IS_ANDROID"
@module("#/env") external isIos: bool = "IS_IOS"
@module("#/env") external isNative: bool = "IS_NATIVE"
@module("#/env") external isWeb: bool = "IS_WEB"
@module("#/env") external isLiquidGlass: bool = "IS_LIQUID_GLASS"
@module("#/lib/constants") external maxDmGraphemeLength: int = "MAX_DM_GRAPHEME_LENGTH"
@module("unicode-segmenter/grapheme") external countGraphemes: string => int = "countGraphemes"

type haptics
@module("#/lib/haptics") external useHaptics: unit => haptics = "useHaptics"
@send external confirm: haptics => unit = "confirm"
type draft = {getDraft: unit => string, clearDraft: unit => unit}

@module("#/state/messages/message-drafts")
external useMessageDraft: unit => draft = "useMessageDraft"

@module("#/state/messages/message-drafts")
external useSaveMessageDraft: string => unit = "useSaveMessageDraft"

@module("react") external useTextState: (unit => string) => (string, string => unit) = "useState"
@module("react") external useEffectEvent: (string => unit) => string => unit = "useEffectEvent"

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: (unit => unit) => unit => unit = "useNonReactiveCallback"

type routeParams = {text: option<string>}
type route = {params: routeParams}
type navigation
@module("@react-navigation/native") external useRoute: unit => route = "useRoute"
@module("@react-navigation/native") external useNavigation: unit => navigation = "useNavigation"
@send external setParams: (navigation, routeParams) => unit = "setParams"

// The composer exposes native JS method receivers and a mutable ref.
type node
type inputElement
type input
type composerApi = {input: Nullable.t<input>}

@module("#/components/Composer")
external useComposerInternalApiRef: unit => React.ref<Nullable.t<composerApi>> =
  "useComposerInternalApiRef"

@send external clear: composerApi => unit = "clear"
@send external insert: (composerApi, string) => unit = "insert"
@send external setAutocompleteAnchor: (composerApi, Null.t<node>) => unit = "setAutocompleteAnchor"
@send external focus: input => unit = "focus"
@send external blur: input => unit = "blur"
@get external element: input => Nullable.t<inputElement> = "element"

@get external rawReply: MessageReplies.context => Nullable.t<dict<unknown>> = "replyTo"
@val external requestFrame: (unit => unit) => unknown = "requestAnimationFrame"
type toastOptions = {@as("type") kind: [#error]}
@module("#/components/Toast") external toast: (string, toastOptions) => unit = "show"
type keyboardEvent = {progress: float}
type keyboardHandler = {onEnd: keyboardEvent => unit}

@module("react-native-keyboard-controller")
external useKeyboardHandler: keyboardHandler => unit = "useKeyboardHandler"

type keyboardAnimation = {progress: Animated.sharedValue<float>}

@module("react-native-keyboard-controller")
external useKeyboardAnimation: unit => keyboardAnimation = "useReanimatedKeyboardAnimation"

type anchorRef = Null.t<node> => unit
@module("#/alf") external nativeRef: anchorRef => option<anchorRef> = "native"
type spaces = {sm: float, lg: float}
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

module AnchorView = {
  type props = {collapsable: bool, ref: option<anchorRef>, children: React.element}
  @module("react-native") external make: React.component<props> = "View"
}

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

  @module("#/components/EmojiPicker") external make: React.component<props> = "Root"
}

type emojiControl = {isOpen: bool}
type trigger = {props: dict<unknown>, state: Ui.interaction, control: emojiControl}

module EmojiTrigger = {
  type props = {label: string, children: trigger => React.element}
  @module("#/components/EmojiPicker") external make: React.component<props> = "Trigger"
}

@module("#/components/EmojiPicker") external emojiPicker: React.component<dict<unknown>> = "Picker"
@module("react-native") external rawPressable: React.component<dict<unknown>> = "Pressable"

type facet = {@as("type") kind: string, value: string}
type submitRequest = {platform: string, shiftKey: option<bool>, nativeEvent: Ui.gestureEvent}
type padding = {paddingLeft: float, paddingTop: float, paddingBottom: float, paddingRight: float}

module Composer = {
  type props = {
    nativeID: option<string>,
    label: string,
    placeholder: string,
    autocompletePlacement: [#"top-start"],
    internalApiRef: React.ref<Nullable.t<composerApi>>,
    defaultValue: string,
    editable: bool,
    maxRows: float,
    outerStyle: Style.t,
    contentTextStyle: Style.t,
    contentPaddingStyle: padding,
    onChange: string => unit,
    onFacetCommitted: facet => unit,
    onRequestSubmit: submitRequest => unit,
  }

  @module("#/components/Composer") external make: React.component<props> = "Composer"
}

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
