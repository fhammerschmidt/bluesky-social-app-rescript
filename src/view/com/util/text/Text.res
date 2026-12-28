module Style = NativeStyle

type props = {
  @as("type") kind?: LegacyThemeTypes.typographyVariant,
  children?: React.element,
  lineHeight?: float,
  title?: string,
  dataSet?: NativeView.dataSet,
  selectable?: bool,
  emoji?: bool,
  style?: Style.t,
  testID?: string,
  numberOfLines?: float,
  accessible?: bool,
  accessibilityLabel?: string,
  accessibilityHint?: string,
  accessibilityRole?: string,
  href?: string,
  onPress?: NativeEvents.gestureResponderEvent => unit,
  onLongPress?: NativeEvents.gestureResponderEvent => unit,
  allowFontScaling?: bool,
}

@get_index
external typographyStyle: (dict<LegacyThemeTypes.typographyStyle>, string) => Style.t = ""

@val @scope("Object")
external withTooltip: ({tooltip: option<string>}, NativeView.dataSet) => NativeView.dataSet =
  "assign"

let normalizeStyle = (
  ~theme: LegacyThemeTypes.theme,
  ~kind: LegacyThemeTypes.typographyVariant,
  ~typography,
  ~lineHeight,
  ~style,
  ~family,
  ~scale,
) => {
  let height = switch lineHeight {
  | Some(height) if JsValue.isTruthy(height) => Styles.lh(theme, kind, height)
  | _ => Style.Undefined
  }
  let flattened =
    NativeApi.StyleSheet.flatten(
      Style.Array([
        Styles.s->Dict.getUnsafe("black"),
        typography,
        height,
        style->Option.getOr(Style.Undefined),
      ]),
    )
    ->Option.getOr(dict{})
    ->JsObject.copy
  RescriptUi.applyFonts(flattened, family)
  switch TypographyStyles.fontSize(flattened) {
  | Some(size) if JsValue.isTruthy(size) =>
    flattened->Dict.set("fontSize", JsValue.toUnknown(Math.round(size * scale)))
  | _ => ()
  }
  flattened
}

@react.componentWithProps
let make = (props: props) => {
  let {?kind, ?children, emoji: ?_, ?lineHeight, ?style, ?title, ?dataSet, ?selectable} = props
  let kind = kind->Option.getOr(#md)
  let theme = ThemeContext.useTheme()
  let {fonts} = RescriptUi.useAlf()
  let rest = JsObject.omitBabelRest(
    props,
    ["type", "children", "emoji", "lineHeight", "style", "title", "dataSet", "selectable"],
  )
  let typography = typographyStyle(theme.typography, kind :> string)
  // Match the native style and dataset identities observed in the original
  // React Compiler output, independently of unrelated props or children.
  let normalized = React.useMemo7(
    () =>
      normalizeStyle(
        ~theme,
        ~kind,
        ~typography,
        ~lineHeight,
        ~style,
        ~family=fonts.family,
        ~scale=fonts.scaleMultiplier,
      ),
    (theme, kind, typography, lineHeight, style, fonts.family, fonts.scaleMultiplier),
  )
  let uiTextView = selectable->Option.map(value => value && AppEnv.isIos)
  let dataSet = React.useMemo2(
    () => AppEnv.isWeb ? Some(withTooltip({tooltip: title}, dataSet->Option.getOr(dict{}))) : None,
    (dataSet, title),
  )
  let textProps = React.useMemo5(
    () =>
      NativeTextView.Legacy.textProps({uiTextView, selectable, style: normalized, dataSet}, rest),
    (normalized, rest, selectable, uiTextView, dataSet),
  )
  React.jsx(
    NativeTextView.Legacy.make,
    NativeTextView.Legacy.renderProps(textProps, {children: children->Option.getUnsafe}),
  )
}

let \"Text" = make
