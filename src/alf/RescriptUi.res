// App-specific ALF and Typography interop, deliberately separate from native
// and third-party bindings in the bindings workspace.
module Style = NativeStyle

type colorAtom = AlfSdk.colorAtom
type themeAtoms = AlfSdk.themeAtoms
type palette = AlfSdk.palette
type theme = AlfSdk.theme
@module("#/alf") external useTheme: unit => theme = "useTheme"
@get external color: colorAtom => string = "color"
@get external backgroundColor: colorAtom => string = "backgroundColor"

@module("#/alf") @scope("atoms") external roundedFull: Style.t = "rounded_full"
@module("#/alf") @scope("atoms") external pxSm: Style.t = "px_sm"
@module("#/alf") @scope("atoms") external textXs: Style.t = "text_xs"
@module("#/alf") @scope("atoms") external textSm: Style.t = "text_sm"
@module("#/alf") @scope("atoms") external leadingSnug: Style.t = "leading_snug"
@module("#/alf") @scope("atoms") external leadingRelaxed: Style.t = "leading_relaxed"
@module("#/alf") @scope("atoms") external pbXs: Style.t = "pb_xs"
@module("#/alf") @scope("atoms") external fontSemiBold: Style.t = "font_semi_bold"
@module("#/alf") @scope("atoms") external leadingTight: Style.t = "leading_tight"
@module("#/alf") @scope("atoms") external inlineStyle: Style.t = "inline"
@module("#/alf") @scope("atoms") external flexShrink: Style.t = "flex_shrink"
@module("#/alf") @scope("atoms") external flexRow: Style.t = "flex_row"
@module("#/alf") @scope("atoms") external alignCenter: Style.t = "align_center"
@module("#/alf") @scope("atoms") external gap2xs: Style.t = "gap_2xs"
@module("#/alf") @scope("atoms") external gapXs: Style.t = "gap_xs"
@module("#/alf") @scope("atoms") external z10: Style.t = "z_10"

module Text = {
  type props = {
    role?: [#heading],
    @as("aria-level") ariaLevel?: int,
    style?: Style.t,
    children: React.element,
    numberOfLines?: float,
    maxFontSizeMultiplier?: float,
    allowFontScaling?: bool,
    testID?: string,
    emoji?: bool,
    accessible?: bool,
    selectable?: bool,
    nativeID?: string,
    accessibilityLabel?: string,
    accessibilityHint?: string,
    accessibilityRole?: [#header],
    title?: string,
  }

  @module("#/components/Typography") external make: React.component<props> = "Text"
}

@module("#/alf") @scope("atoms") external selfCenter: Style.t = "self_center"
@module("#/alf") @scope("atoms") external plXs: Style.t = "pl_xs"
@module("#/alf") @scope("atoms") external underline: Style.t = "underline"
@module("#/alf") external native: Style.t => Style.t = "native"
@module("#/alf") external web: Style.t => Style.t = "web"
@module("#/alf") external webProps: dict<unknown> => dict<unknown> = "web"

type hitSlop = NativeEvents.hitSlop
@module("#/lib/constants") external hitSlop10: hitSlop = "HITSLOP_10"
@module("#/lib/constants") external hitSlop10Input: NativeEvents.hitSlopInput = "HITSLOP_10"
type interaction = {hovered: bool, focused: bool, pressed: bool}

module RenderLink = {
  type props = {
    to: string,
    label: string,
    hitSlop: hitSlop,
    style: Style.t,
    children: interaction => React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

@module("#/alf") @scope("atoms") external fontMedium: Style.t = "font_medium"
@module("#/alf") @scope("atoms") external flexShrink0: Style.t = "flex_shrink_0"
type gestureEvent
@send external stopPropagation: gestureEvent => unit = "stopPropagation"

module InlineLinkText = {
  type props = {
    style: Style.t,
    children: React.element,
    numberOfLines?: float,
    maxFontSizeMultiplier?: float,
    testID?: string,
    to: string,
    label: string,
    disableMismatchWarning?: bool,
    disableUnderline?: bool,
    emoji?: bool,
    onPress?: gestureEvent => unit,
  }

  @module("#/components/Link") external make: React.component<props> = "InlineLinkText"
}

type staticClick = {to: string, onPress: gestureEvent => bool}

@module("#/components/Link")
external createStaticClick: (unit => unit) => staticClick = "createStaticClick"

// Lingui supplies translated children to these app link slots.
module StaticLinkSlot = {
  type props = {
    label: string,
    to: string,
    onPress: gestureEvent => bool,
    style?: Style.t,
    children?: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "InlineLinkText"
}

module SimpleStaticLinkSlot = {
  type props = StaticLinkSlot.props
  @module("#/components/Link") external make: React.component<props> = "SimpleInlineLinkText"
}

@module("#/alf") @scope("atoms") external selfStart: Style.t = "self_start"

module RenderButton = {
  type props = {
    label: string,
    onPress: gestureEvent => unit,
    hitSlop: hitSlop,
    style: Style.t,
    children: interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

@module("#/alf") @scope("atoms") external relative: Style.t = "relative"
@module("#/alf") @scope("atoms") external ml2xs: Style.t = "ml_2xs"
@module("#/alf") @scope("atoms") external mt2xs: Style.t = "mt_2xs"
@module("#/alf") @scope("atoms") external alignEnd: Style.t = "align_end"
@module("#/alf") @scope("atoms") external prSm: Style.t = "pr_sm"
@module("#/alf") @scope("atoms") external pt2xs: Style.t = "pt_2xs"
type platformStyle = {native: Style.t, web: Style.t}
@module("#/alf") external platform: platformStyle => Style.t = "platform"

module WebOnlyInlineLinkText = {
  @module("#/components/Link")
  external make: React.component<InlineLinkText.props> = "WebOnlyInlineLinkText"
}

@module("#/alf") @scope("atoms") external maxWFull: Style.t = "max_w_full"
@module("#/alf") @scope("atoms") external textMd: Style.t = "text_md"
@module("#/alf") @scope("atoms") external pl2xs: Style.t = "pl_2xs"
@module("#/alf") @scope("atoms") external flex1: Style.t = "flex_1"
@module("#/alf") @scope("atoms") external z20: Style.t = "z_20"
@module("#/alf") @scope("atoms") external mr2xs: Style.t = "mr_2xs"
@module("#/alf") @scope("atoms") external transitionTransform: Style.t = "transition_transform"
@module("#/alf") @scope("atoms") external pbMd: Style.t = "pb_md"
@module("#/alf") @scope("atoms") external shadowSm: Style.t = "shadow_sm"
@module("#/alf") @scope("atoms") external textCenter: Style.t = "text_center"
@module("#/alf") @scope("atoms") external pbXl: Style.t = "pb_xl"
@module("#/alf") @scope("atoms") external hFullVh: NativeStyle.t = "h_full_vh"
@module("#/alf") @scope("atoms") external wFull: Style.t = "w_full"
@module("#/alf") @scope("atoms") external gapSm: Style.t = "gap_sm"
@module("#/alf") @scope("atoms") external justifyEnd: Style.t = "justify_end"
@module("#/alf") @scope("atoms") external px2xs: Style.t = "px_2xs"
@get external gapValue: Style.t => float = "gap"
@module("#/alf") @scope("atoms") external gapLg: Style.t = "gap_lg"
@module("#/alf") @scope("atoms") external roundedMd: Style.t = "rounded_md"
@module("#/alf") @scope("atoms") external overflowHidden: Style.t = "overflow_hidden"
@module("#/alf") @scope("atoms") external overflowVisible: Style.t = "overflow_visible"
@module("#/alf") @scope("atoms") external marginMd: Style.t = "m_md"
@module("#/alf") @scope("atoms") external text2xl: Style.t = "text_2xl"
@module("#/alf") @scope("atoms") external pr4xl: Style.t = "pr_4xl"
@module("#/alf") @scope("atoms") external flexCol: Style.t = "flex_col"
@module("#/alf") @scope("atoms") external justifyCenter: Style.t = "justify_center"
@module("#/alf") @scope("atoms") external pbLg: Style.t = "pb_lg"
@module("#/alf") @scope("atoms") external gapMd: Style.t = "gap_md"
@module("#/alf") @scope("atoms") external mtXs: Style.t = "mt_xs"
@module("#/alf") @scope("atoms") external flexRowReverse: Style.t = "flex_row_reverse"
@module("#/alf") @scope("atoms") external justifyStart: Style.t = "justify_start"
@module("#/alf") @scope("atoms") external pxMd: Style.t = "px_md"
@module("#/alf") @scope("atoms") external mtMd: Style.t = "mt_md"

@module("#/alf") @scope("atoms") external selfEnd: Style.t = "self_end"
@module("#/alf") @scope("atoms") external mlSm: Style.t = "ml_sm"
@module("#/alf") @scope("atoms") external roundedXl: Style.t = "rounded_xl"
@module("#/alf") @scope("atoms") external border0: Style.t = "border_0"
@module("#/alf") @scope("atoms") external pMd: Style.t = "p_md"
@module("#/alf") @scope("atoms") external pyLg: Style.t = "py_lg"
@module("#/alf") @scope("atoms") external pySm: Style.t = "py_sm"
@module("#/alf") @scope("atoms") external border: Style.t = "border"
@module("#/alf") @scope("atoms") external absolute: Style.t = "absolute"

@module("#/alf")
external nativeAnimation: Reanimated.builder => option<Reanimated.builder> = "native"

@get external positive500: palette => string = "positive_500"
@get external negative500: palette => string = "negative_500"
@get external contrast500: palette => string = "contrast_500"
@get external contrast700: palette => string = "contrast_700"
@module("#/alf") @scope("atoms") external mbLg: Style.t = "mb_lg"
@module("#/alf") @scope("atoms") external ptLg: Style.t = "pt_lg"
@module("#/alf") @scope("atoms") external borderB: Style.t = "border_b"
@module("#/alf") @scope("atoms") external fontBold: Style.t = "font_bold"
@module("#/alf") @scope("atoms") external justifyBetween: Style.t = "justify_between"

@module("#/alf")
external nativeHitSlop: NativeEvents.hitSlop => option<NativeEvents.hitSlop> = "native"

@get external primary200: palette => string = "primary_200"
@get external primary900: palette => string = "primary_900"
@get external textContrastLow: themeAtoms => colorAtom = "text_contrast_low"
@module("#/alf") @scope("atoms") external pLg: Style.t = "p_lg"
@module("#/alf") @scope("atoms") external curveContinuous: Style.t = "curve_continuous"
@module("#/alf") @scope("atoms") external hFull: Style.t = "h_full"
@module("#/alf") @scope("atoms") external plLg: Style.t = "pl_lg"
@module("#/alf") @scope("atoms") external pyXl: Style.t = "py_xl"
@module("#/alf") @scope("atoms") external pr5xl: Style.t = "pr_5xl"
@module("#/alf") @scope("atoms") external bgTransparent: Style.t = "bg_transparent"
@module("#/alf") @scope("atoms") external mtSm: Style.t = "mt_sm"
@module("#/alf") @scope("atoms") external mtLg: Style.t = "mt_lg"
@module("#/alf") @scope("atoms") external mt2xl: Style.t = "mt_2xl"
@module("#/alf") external android: Style.t => Style.t = "android"
@module("#/lib/constants") external hitSlop20: hitSlop = "HITSLOP_20"
@module("#/lib/constants") external hitSlop20Input: NativeEvents.hitSlopInput = "HITSLOP_20"

@get external bgContrast50: themeAtoms => colorAtom = "bg_contrast_50"
@get external bgContrast700: themeAtoms => colorAtom = "bg_contrast_700"
@module("#/alf") @scope("atoms") external inset0: Style.t = "inset_0"
type mobileStyles = {ios: Style.t, android: Style.t}
@module("#/alf") external mobileStyle: mobileStyles => Style.t = "platform"
type smsAutocomplete = [#"sms-otp" | #"one-time-code"]
type mobileAutocomplete = {android: smsAutocomplete, ios: smsAutocomplete}

@module("#/alf")
external mobileAutocomplete: mobileAutocomplete => option<smsAutocomplete> = "platform"

@module("#/alf") @scope("atoms") external ptSm: Style.t = "pt_sm"
@module("#/alf") @scope("atoms") external pt3xl: Style.t = "pt_3xl"
@module("#/alf") @scope("atoms") external px5xl: Style.t = "px_5xl"
@module("#/alf") @scope("atoms") external pb4xl: Style.t = "pb_4xl"
@module("#/alf") @scope("atoms") external gap5xl: Style.t = "gap_5xl"
@module("#/alf") @scope("atoms") external gap4xl: Style.t = "gap_4xl"
@module("#/alf") @scope("atoms") external pt2xl: Style.t = "pt_2xl"
@module("#/alf") @scope("atoms") external ptXl: Style.t = "pt_xl"
@module("#/alf") @scope("atoms") external pxXl: Style.t = "px_xl"
@module("#/alf") @scope("atoms") external px2xl: Style.t = "px_2xl"
@module("#/alf") @scope("atoms") external text4xl: Style.t = "text_4xl"
@module("#/alf") @scope("atoms") external text3xl: Style.t = "text_3xl"
@module("#/alf") @scope("atoms") external pt0: Style.t = "pt_0"
@module("#/alf") @scope("atoms") external px0: Style.t = "px_0"
@module("#/alf") @scope("atoms") external pbSm: Style.t = "pb_sm"
@module("#/alf") @scope("atoms") external gap2xl: Style.t = "gap_2xl"
@get external primary400: palette => string = "primary_400"

@module("#/alf") @scope("atoms") external gapXl: Style.t = "gap_xl"
@module("#/alf") @scope("atoms") external px4xl: Style.t = "px_4xl"
@module("#/alf") @scope("atoms") external p0: Style.t = "p_0"
@module("#/alf") @scope("atoms") external pxLg: Style.t = "px_lg"
@module("#/alf") @scope("atoms") external pb2xl: Style.t = "pb_2xl"
@get external primary800: palette => string = "primary_800"

@get external themeName: theme => string = "name"
@get external primary25: palette => string = "primary_25"
@get external primary700: palette => string = "primary_700"
@get external black: palette => string = "black"
@get external shadowMd: themeAtoms => colorAtom = "shadow_md"
@module("#/alf") @scope("utils") external alpha: (string, float) => string = "alpha"
type themeColors = {light: string, dark: string, dim: string}
@module("#/alf") external selectThemeColor: (string, themeColors) => string = "select"

@module("#/alf") @scope("atoms") external plSm: Style.t = "pl_sm"
@module("#/alf") @scope("atoms") external prMd: Style.t = "pr_md"
@module("#/alf") @scope("atoms") external alignStart: Style.t = "align_start"
@module("#/alf") @scope("atoms") external textLg: Style.t = "text_lg"
@module("#/alf") @scope("atoms") external gap3xl: Style.t = "gap_3xl"

module Span = {
  type props = {style: Style.t, children?: React.element}
  @module("#/components/Typography") external make: React.component<props> = "Span"
}

@module("#/alf") @scope("atoms") external ptMd: Style.t = "pt_md"

@module("#/alf") @scope("atoms") external pXl: Style.t = "p_xl"
@module("#/alf") @scope("atoms") external textXl: Style.t = "text_xl"
@get external white: palette => string = "white"

module EllipsizedText = {
  type props = {
    style: Style.t,
    numberOfLines: float,
    ellipsizeMode: [#middle | #head | #tail | #clip],
    children: React.element,
  }

  @module("#/components/Typography") external make: React.component<props> = "Text"
}

@module("#/alf") @scope("atoms") external pSm: Style.t = "p_sm"
@get external contrast800: palette => string = "contrast_800"

@module("#/alf") @scope("atoms") external pyXs: Style.t = "py_xs"
@module("#/alf") @scope("atoms") external pyMd: Style.t = "py_md"
@get external gap: Style.t => float = "gap"

module TextSlot = {
  type props = {style: Style.t}
  @module("#/components/Typography") external make: React.component<props> = "Text"
}

@module("#/alf") @scope("atoms") external flexWrap: Style.t = "flex_wrap"
@module("#/alf") @scope("atoms") external plMd: Style.t = "pl_md"
@module("#/alf") @scope("atoms") external prLg: Style.t = "pr_lg"
@module("#/alf") @scope("atoms") external textRight: Style.t = "text_right"
@module("#/lib/constants") external createHitslop: float => hitSlop = "createHitslop"

@module("#/alf") @scope("atoms") external shadowMdAtom: Style.t = "shadow_md"
@module("#/alf") @scope("atoms") external fadeIn: Style.t = "fade_in"
@module("#/alf") @scope("atoms") external zoomFadeIn: Style.t = "zoom_fade_in"

@module("#/alf") @scope("atoms") external roundedLg: Style.t = "rounded_lg"
@module("#/alf") @scope("atoms") external transitionOpacity: Style.t = "transition_opacity"
@module("#/alf") @scope("atoms") external plXl: Style.t = "pl_xl"
@module("#/alf") @scope("atoms") external text2Xs: Style.t = "text_2xs"
@module("#/alf") @scope("atoms") external text3Xl: Style.t = "text_3xl"
@module("#/alf") @scope("atoms") external prXl: Style.t = "pr_xl"

module Toast = {
  module ConfigProvider = {
    type props = {
      id: string,
      @as("type") kind: [#success | #warning | #error],
      children: React.element,
    }

    @module("#/components/Toast") external make: React.component<props> = "ToastConfigProvider"
  }

  type children = {children: React.element}

  module Outer = {
    @module("#/components/Toast") external make: React.component<children> = "Outer"
  }

  module Icon = {
    type props = {icon?: TEMPLATE.icon, children?: React.element}
    @module("#/components/Toast") external make: React.component<props> = "Icon"
  }

  module Text = {
    @module("#/components/Toast") external make: React.component<children> = "Text"
  }

  module Action = {
    type props = {label: string, onPress: unit => unit, children: React.element}
    @module("#/components/Toast") external make: React.component<props> = "Action"
  }

  module PromiseAction = {
    type props<'result> = {
      label: string,
      onPress: unit => promise<'result>,
      children: React.element,
    }

    @module("#/components/Toast") external make: React.component<props<'result>> = "Action"
  }

  type options = {@as("type") kind: [#success | #warning | #error | #info | #default]}
  @module("#/components/Toast") external show: (React.element, options) => unit = "show"
  @module("#/components/Toast") external showDefault: React.element => unit = "show"
  @module("#/components/Toast") external showRaw: (unknown, options) => unit = "show"
  @module("#/components/Toast") external showText: (string, options) => unit = "show"
}

@module("#/alf") @scope("atoms") external pointerEventsNone: Style.t = "pointer_events_none"
@module("#/alf") @scope("atoms") external alignStretch: Style.t = "align_stretch"
@module("#/alf") @scope("atoms") external roundedSm: Style.t = "rounded_sm"
@module("#/alf") @scope("tokens") external tracking: float = "TRACKING"
@module("#/alf") @scope(("tokens", "borderRadius")) external borderRadiusXs: float = "xs"

@module("#/alf") external ios: Style.t => Style.t = "ios"
@module("#/alf") @scope("atoms") external mlXs: Style.t = "ml_xs"
@module("#/alf") @scope("atoms") external fontNormal: Style.t = "font_normal"

@module("#/alf") @scope("atoms") external aspectCard: Style.t = "aspect_card"
@module("#/alf") @scope("atoms") external borderT: Style.t = "border_t"
@module("#/alf") @scope("atoms") external italic: Style.t = "italic"
@module("#/alf") @scope(("atoms", "rounded_md")) external roundedMdRadius: float = "borderRadius"
@module("#/alf") @scope(("tokens", "space")) external spaceLg: float = "lg"

@get external positive600: palette => string = "positive_600"
@get external positive400: palette => string = "positive_400"
@get external positive700: palette => string = "positive_700"
@get external positive300: palette => string = "positive_300"
@get external positive25: palette => string = "positive_25"
@get external positive100: palette => string = "positive_100"
@module("#/alf") external flattenToCSS: array<Style.t> => JsxDOMStyle.t = "flattenToCSS"

@module("#/components/Button") external rawButton: React.component<dict<unknown>> = "Button"
@module("#/components/Link") external rawLink: React.component<dict<unknown>> = "Link"

@get external contrast600: palette => string = "contrast_600"

@module("#/env") external isLiquidGlass: bool = "IS_LIQUID_GLASS"
@module("#/alf") @scope(("tokens", "space")) external spaceXl: float = "xl"
@module("#/alf") @scope(("tokens", "space")) external space2xl: float = "_2xl"
@get external negative400: palette => string = "negative_400"

@module("#/alf") @scope("atoms") external roundedXs: Style.t = "rounded_xs"
@get external contrast200: palette => string = "contrast_200"
@module("#/alf") external useBreakpoints: unit => {gtPhone: bool, gtMobile: bool} = "useBreakpoints"

@module("#/alf") @scope("atoms") external pr2xs: Style.t = "pr_2xs"
@get external yellow: palette => string = "yellow"

@module("#/alf") @scope("atoms") external pointer: Style.t = "pointer"
@module("#/alf") @scope("atoms") external ptXs: Style.t = "pt_xs"
@module("#/alf") @scope("atoms") external pointerEventsAuto: Style.t = "pointer_events_auto"
type platformNumber = {web: float, @as("default") default_: float}
@module("#/alf") external platformNumber: platformNumber => float = "platform"

@module("#/alf") @scope("atoms") external z50: Style.t = "z_50"

@get external contrast25: palette => string = "contrast_25"
@module("#/alf") @scope(("tokens", "color")) external tempPurple: string = "temp_purple"
@module("#/alf") @scope(("tokens", "color")) external tempPurpleDark: string = "temp_purple_dark"

@module("#/alf") @scope("atoms") external flexGrow: Style.t = "flex_grow"

type fontFamily = StorageKeys.fontFamily
type fonts = {scaleMultiplier: float, family: fontFamily}
type alf = {theme: theme, fonts: fonts, flags: dict<unknown>}
@module("#/alf") external useAlf: unit => alf = "useAlf"
type normalizeOptions = {fontScale: float, fontFamily: fontFamily, flags: dict<unknown>}

@module("#/alf/typographyStyles")
external normalizeTextStyles: (Style.t, normalizeOptions) => dict<unknown> = "normalizeTextStyles"

@get external negative600: palette => string = "negative_600"
@module("#/alf") @scope("atoms") external shadowLg: Style.t = "shadow_lg"
@module("#/alf") @scope(("atoms", "border")) external borderWidth: float = "borderWidth"

@module("#/alf") @scope("atoms") external mrMd: Style.t = "mr_md"
@module("#/alf") @scope("atoms") external mb5xl: NativeStyle.t = "mb_5xl"
@module("#/alf") @scope("atoms") external mt5xl: Style.t = "mt_5xl"

@module("#/alf") @scope("atoms") external mt4xl: Style.t = "mt_4xl"
@module("#/alf") @scope("atoms") external mbMd: Style.t = "mb_md"

@module("#/alf") @scope("atoms") external pt4xl: Style.t = "pt_4xl"
@module("#/alf") @scope("atoms") external mbSm: Style.t = "mb_sm"
@module("#/alf") @scope("atoms") external py0: Style.t = "py_0"

@module("#/alf") @scope("atoms") external borderL: Style.t = "border_l"
@module("#/alf") @scope("atoms") external borderX: NativeStyle.t = "border_x"
@module("#/alf") @scope("atoms") external borderR: Style.t = "border_r"
@get external paddingBottom: Style.t => float = "paddingBottom"

@module("#/alf") @scope("atoms") external mxXl: Style.t = "mx_xl"

@module("#/alf") @scope("atoms") external flex: Style.t = "flex"
@module("#/alf") @scope("atoms") external mxLg: Style.t = "mx_lg"
@module("#/alf") @scope("atoms") external my2xl: Style.t = "my_2xl"
@module("#/alf") @scope("atoms") external py2xl: Style.t = "py_2xl"
@module("#/alf") @scope("atoms") external py4xl: Style.t = "py_4xl"

@module("#/alf") @scope("atoms") external aspectSquare: Style.t = "aspect_square"
@get external borderContrastHigh: themeAtoms => colorAtom = "border_contrast_high"
@get external contrast975: palette => string = "contrast_975"
type nativeWebNumber = {native: float, web: float}
@module("#/alf") external platformNativeWebNumber: nativeWebNumber => float = "platform"

@module("#/alf") @scope("atoms") external pXs: Style.t = "p_xs"
@get external padding: Style.t => float = "padding"
@module("#/alf") @scope(("tokens", "borderRadius")) external borderRadiusMd: float = "md"

type accessibility = A11y.state
let useA11y = A11y.useA11y
@get external contrast300: palette => string = "contrast_300"
@module("#/alf") @scope("atoms") external pxXs: Style.t = "px_xs"
@module("#/alf") @scope("atoms") external selfStretch: Style.t = "self_stretch"
@module("#/alf") @scope("atoms") external top0: Style.t = "top_0"
@module("#/alf") @scope("atoms") external left0: Style.t = "left_0"
@module("#/alf") @scope("atoms") external right0: Style.t = "right_0"
@module("#/alf") @scope("atoms") external bottom0: Style.t = "bottom_0"
@module("#/alf") @scope("atoms") external pointerEventsBoxNone: Style.t = "pointer_events_box_none"
@module("#/alf") @scope("atoms") external mxMd: Style.t = "mx_md"
@module("#/alf") @scope(("tokens", "space")) external spaceMd: float = "md"

module SelectableText = {
  type props = {
    emoji: bool,
    selectable: bool,
    style: Style.t,
    numberOfLines: option<int>,
    onPress: unit => unit,
    onLongPress: option<unit => unit>,
    children: React.element,
  }

  @module("#/components/Typography") external make: React.component<props> = "Text"
}

@module("#/alf") @scope("atoms") external fixed: Style.t = "fixed"
@module("#/alf") @scope("atoms") external transitionColor: Style.t = "transition_color"
@module("#/alf") @scope("atoms") external srOnlyCss: JsxDOMStyle.t = "sr_only"
@module("#/alf") external flattenCss: array<Style.t> => JsxDOMStyle.t = "flatten"

module ThemeProvider = {
  type props = {theme: [#light | #dark | #dim], children: React.element}
  @module("#/alf") external make: React.component<props> = "ThemeProvider"
}

@get external bgContrast975: themeAtoms => colorAtom = "bg_contrast_975"
@module("#/lib/constants") external hitSlop30: NativeEvents.hitSlop = "HITSLOP_30"

@module("#/alf") @scope("atoms") external mbXs: Style.t = "mb_xs"

type mobileStyle = {android: Style.t, ios: Style.t}
@module("#/alf") external platformMobileStyle: mobileStyle => Style.t = "platform"

@module("#/alf") @scope("atoms") external mb2xl: Style.t = "mb_2xl"

@module("#/alf") @scope("atoms") external py2xs: Style.t = "py_2xs"
@module("#/alf") @scope("atoms") external leadingNormal: Style.t = "leading_normal"
@get external atomPaddingBottom: Style.t => float = "paddingBottom"
@get external atomFontSize: Style.t => float = "fontSize"
@get external atomLineHeight: Style.t => float = "lineHeight"
type allPlatformStyles = {android: Style.t, ios: Style.t, web: Style.t}
@module("#/alf") external allPlatformStyles: allPlatformStyles => Style.t = "platform"
@module("#/alf/util/dimensions") external useNativeFontScale: unit => float = "useNativeFontScale"

module Heading2 = {
  type props = {accessibilityRole?: [#header], style?: Style.t, children: React.element}
  @module("#/components/Typography") external make: React.component<props> = "H2"
}

module LayoutCenter = {
  type props = {
    style?: Style.t,
    pointerEvents?: [#"box-none" | #none | #auto],
    onLayout?: NativeEvents.sizeEvent => unit,
    children: React.element,
  }

  @module("#/components/Layout") external make: React.component<props> = "Center"
}

@get external contrast100: palette => string = "contrast_100"

@module("#/alf") @scope("atoms") external p5xl: Style.t = "p_5xl"

@module("#/alf") @scope("atoms") external borderT0: Style.t = "border_t_0"

@module("#/alf") @scope("atoms") external mbXl: Style.t = "mb_xl"
@module("#/alf") @scope("atoms") external py5xl: Style.t = "py_5xl"
@module("#/alf") @scope("atoms") external pb2xs: Style.t = "pb_2xs"

@get external bgContrast900: themeAtoms => colorAtom = "bg_contrast_900"
@get external textInverted: themeAtoms => colorAtom = "text_inverted"
@get external contrast900: palette => string = "contrast_900"

@module("#/alf") @scope("atoms") external mtAuto: Style.t = "mt_auto"

@module("#/alf") @scope("atoms") external pt5xl: Style.t = "pt_5xl"
@get external bgContrast400: themeAtoms => colorAtom = "bg_contrast_400"
@get external contrast0: palette => string = "contrast_0"

@module("#/alf") @scope("atoms") external mtXl: Style.t = "mt_xl"

module LegacyText = {
  type props = {@as("type") kind?: [#lg | #md], style: Style.t, children: React.element}
  @module("#/view/com/util/text/Text") external make: React.component<props> = "Text"
}

@module("#/alf") @scope("atoms") external sticky: Style.t = "sticky"

@module("#/alf") @scope("atoms") external py3xl: Style.t = "py_3xl"
@module("#/alf") @scope("atoms") external text5xl: Style.t = "text_5xl"

@module("#/alf") @scope("atoms") external mlMd: Style.t = "ml_md"

@get external contrast400: palette => string = "contrast_400"
@get external pink: palette => string = "pink"
@module("#/alf") external nativeCallback: (unit => unit) => option<unit => unit> = "native"

@module("#/alf") @scope("atoms") external mxSm: Style.t = "mx_sm"
@get external aspectRatio: Style.t => float = "aspectRatio"

@get external borderColor: colorAtom => string = "borderColor"
type fontStyle = {fontSize: Nullable.t<float>}
@module("#/alf") external flattenNativeStyle: Style.t => Nullable.t<fontStyle> = "flatten"
@module("#/alf/typographyStyles") external isOnlyEmoji: string => bool = "isOnlyEmoji"

module Heading3 = {
  type props = {children: React.element}
  @module("#/components/Typography") external make: React.component<props> = "H3"
}

@module("#/alf") @scope("atoms") external flex0: Style.t = "flex_0"

@module("#/alf") @scope(("atoms", "rounded_sm")) external roundedSmRadius: float = "borderRadius"

@module("#/alf") @scope("atoms") external mxAuto: Style.t = "mx_auto"

@module("#/alf") @scope("atoms") external pl0: Style.t = "pl_0"
@module("#/alf") @scope("atoms") external mrXs: Style.t = "mr_xs"

@module("#/alf") @scope("atoms") external pb0: Style.t = "pb_0"
@module("#/alf") @scope(("atoms", "gap_xs")) external gapXsValue: float = "gap"

module LayoutText = {
  type props = {onLayout: NativeEvents.sizeEvent => unit, style: Style.t, children: React.element}
  @module("#/components/Typography") external make: React.component<props> = "Text"
}

@get external paddingTop: Style.t => float = "paddingTop"

@module("#/alf") @scope(("atoms", "px_md")) external pxMdPaddingLeft: float = "paddingLeft"

@module("#/alf") @scope("atoms") external utilScreenOuter: Style.t = "util_screen_outer"
@module("#/alf") @scope("atoms") external p2xl: Style.t = "p_2xl"

@module("#/alf") @scope("atoms") external pb3xl: Style.t = "pb_3xl"

@get external themeShadowSm: themeAtoms => NativeStyle.t = "shadow_sm"
@module("#/alf") @scope(("tokens", "borderRadius")) external borderRadiusSm: float = "sm"
@module("#/alf") @scope("atoms") external borderB0: NativeStyle.t = "border_b_0"

@module("#/alf") @scope("atoms") external prXs: Style.t = "pr_xs"
@get external negative25: palette => string = "negative_25"
@get external negative300: palette => string = "negative_300"
@module("#/alf") @scope(("tokens", "space")) external spaceXs: float = "xs"
@module("#/alf") @scope(("tokens", "space")) external spaceSm: float = "sm"
@module("#/alf") external flattenStyleObject: Style.t => dict<unknown> = "flatten"
@module("#/alf") external applyFonts: (dict<unknown>, fontFamily) => unit = "applyFonts"

type platformAllStyles = {web: Style.t, ios: Style.t, android: Style.t}
@module("#/alf") external platformAllStyles: platformAllStyles => Style.t = "platform"
@get external bgContrast300: themeAtoms => colorAtom = "bg_contrast_300"

type wideGutters = (float, [#wide])
@module("#/alf") external useWideGutters: wideGutters => Style.t = "useGutters"

@module("#/alf") @scope("atoms") external mlAuto: Style.t = "ml_auto"

@module("#/alf") @scope("atoms") external pr2xl: Style.t = "pr_2xl"

@module("#/alf") @scope("atoms") external myAuto: Style.t = "my_auto"

@module("#/alf") @scope("atoms") external pb5xl: Style.t = "pb_5xl"

@module("#/alf") @scope("atoms") external textLeft: Style.t = "text_left"

@module("#/lib/custom-animations/PressableScale")
external pressableScale: NativeControls.pressableComponent = "PressableScale"

@module("#/alf")
external nativePressable: NativeControls.pressableComponent => option<
  NativeControls.pressableComponent,
> = "native"

type baseGutters = (float, [#base])
@module("#/alf") external useBaseGutters: baseGutters => Style.t = "useGutters"
type layoutBreakpoints = {rightNavVisible: bool, centerColumnOffset: bool}
@module("#/alf") external useLayoutBreakpoints: unit => layoutBreakpoints = "useLayoutBreakpoints"

@module("#/alf/util/systemUI")
external setSystemUITheme: ([#theme | #lightbox], theme) => unit = "setSystemUITheme"

@module("#/alf") @scope("atoms") external gap0: Style.t = "gap_0"

// Pure sizing helpers must not initialize the ALF UI barrel (and its native dependencies).
@module("#/alf/tokens") @scope("space") external tokenSpaceSm: float = "sm"
@module("#/alf/tokens") @scope("space") external tokenSpaceXs: float = "xs"

@module("#/alf") @scope(("tokens", "borderRadius")) external borderRadius2xs: float = "_2xs"

@send external preventDefault: gestureEvent => unit = "preventDefault"

@module("#/alf") @scope(("tokens", "fontSize")) external fontSizeMd: float = "md"
@module("#/alf") @scope(("tokens", "lineHeight")) external lineHeightSnug: float = "snug"

@get external contrast1000: palette => string = "contrast_1000"

@get external bgContrast200: themeAtoms => colorAtom = "bg_contrast_200"

@module("#/alf") @scope("atoms")
external transitionTimingDefault: Style.t = "transition_timing_default"

@module("#/alf") external useNamedTheme: [#light | #dark | #dim] => theme = "useTheme"

@get external negative50: palette => string = "negative_50"
@get external negative100: palette => string = "negative_100"
@get external negative200: palette => string = "negative_200"
@get external negative700: palette => string = "negative_700"

@module("#/alf") @scope("atoms") external overflowAuto: Style.t = "overflow_auto"
@module("#/alf") @scope("atoms") external myXs: Style.t = "my_xs"

@module("#/alf") @scope("atoms") external transitionDelay50ms: Style.t = "transition_delay_50ms"
@module("#/alf") @scope("atoms") external outlineInset1: Style.t = "outline_inset_1"
@module("#/alf") @scope("atoms") external mlLg: Style.t = "ml_lg"
@module("#/alf") @scope("atoms") external flexGrow0: Style.t = "flex_grow_0"
@module("#/alf") @scope("atoms") external overflowXHidden: Style.t = "overflow_x_hidden"

@module("#/alf") @scope(("atoms", "scrollbar_offset"))
external scrollbarOffsetTransforms: array<dict<unknown>> = "transform"

type sidebarGutters = ([#base], float, [#base], [#wide])
@module("#/alf") external useSidebarGutters: sidebarGutters => Style.t = "useGutters"
@get external paddingLeft: Style.t => float = "paddingLeft"
@module("#/alf") @scope("atoms") external slideInLeft: Style.t = "slide_in_left"
@module("#/alf") @scope("atoms") external slideOutLeft: Style.t = "slide_out_left"

@module("#/alf") @scope("atoms") external userSelectNone: Style.t = "user_select_none"

@module("#/alf") @scope("atoms") external pr3xl: Style.t = "pr_3xl"
@module("#/alf") external useCompactGutters: array<[#compact]> => Style.t = "useGutters"

@get external shadowXs: themeAtoms => colorAtom = "shadow_xs"
@module("#/alf") @scope(("atoms", "rounded_2xs")) external rounded2xsRadius: float = "borderRadius"

@get external themeShadowLg: themeAtoms => Style.t = "shadow_lg"

@get @return(nullable)
external flattenedMarginLeft: dict<unknown> => option<float> = "marginLeft"

@get external primary975: palette => string = "primary_975"
@get external negative900: palette => string = "negative_900"
@get external negative975: palette => string = "negative_975"
@get external fontScaleName: fonts => string = "scale"

@module("#/alf") @scope("atoms") external fadeOut: Style.t = "fade_out"

@module("#/alf") @scope("atoms") external zoomIn: Style.t = "zoom_in"

@module("#/alf") @scope("atoms") external p4xl: Style.t = "p_4xl"

@module("#/alf") @scope("atoms") external my4xl: Style.t = "my_4xl"

@module("#/alf") external useSingleBaseGutter: array<[#base]> => Style.t = "useGutters"
