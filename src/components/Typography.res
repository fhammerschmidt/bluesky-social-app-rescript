module Style = NativeStyle
module Ui = RescriptUi

type hrefAttributes = {target: option<string>, rel: option<string>, download: option<string>}

type props = {
  children?: React.element,
  emoji?: bool,
  style?: Style.t,
  selectable?: bool,
  title?: string,
  dataSet?: NativeView.dataSet,
  numberOfLines?: float,
  ellipsizeMode?: [#middle | #head | #tail | #clip],
  allowFontScaling?: bool,
  maxFontSizeMultiplier?: float,
  minimumFontScale?: float,
  role?: [#heading | #paragraph | #link],
  @as("aria-level") ariaLevel?: int,
  testID?: string,
  nativeID?: string,
  accessible?: bool,
  accessibilityLabel?: string,
  accessibilityHint?: string,
  accessibilityRole?: string,
  href?: string,
  hrefAttrs?: hrefAttributes,
  onPress?: NativeEvents.gestureResponderEvent => unit,
  onLongPress?: NativeEvents.gestureResponderEvent => unit,
  onMouseEnter?: unit => unit,
  onMouseLeave?: unit => unit,
  onFocus?: NativeEvents.targetedEvent => unit,
  onBlur?: NativeEvents.targetedEvent => unit,
  onLayout?: NativeEvents.layoutEvent => unit,
  onTextLayout?: NativeEvents.textLayoutEvent => unit,
}

type tooltip = {tooltip: option<string>}

@val @scope("Object")
external dataSetWithTooltip: (tooltip, NativeView.dataSet) => NativeView.dataSet = "assign"

@val @scope("Object")
external nativeProps: (
  NativeTextView.props,
  dict<unknown>,
  {children: React.element},
) => NativeTextView.renderProps = "assign"

let numberOfLinesClippingFix = Style.Object(
  dict{
    "overflowY": JsValue.toUnknown("visible"),
    "overflowX": JsValue.toUnknown("clip"),
    "minWidth": JsValue.toUnknown(0),
  },
)

module TextView = {
  @react.componentWithProps
  let make = (props: props) => {
    let {
      ?children,
      emoji: ?_,
      ?style,
      ?selectable,
      ?title,
      ?dataSet,
      ?numberOfLines,
      ?allowFontScaling,
    } = props
    let rest = JsObject.omitBabelRest(
      props,
      [
        "children",
        "emoji",
        "style",
        "selectable",
        "title",
        "dataSet",
        "numberOfLines",
        "allowFontScaling",
      ],
    )
    let {fonts, flags} = Ui.useAlf()
    let theme = Ui.useTheme()
    let allowFontScaling = allowFontScaling->Option.getOr(true)
    let style = TypographyStyles.normalizeTextStyles(
      Style.Array([
        Ui.textSm,
        Style.Object(theme.atoms.text),
        Ui.leadingSnug,
        Ui.web(numberOfLines === Some(1.) ? numberOfLinesClippingFix : Style.False),
        style->Option.getOr(Style.Undefined),
      ]),
      {fontScale: allowFontScaling ? fonts.scaleMultiplier : 1., fontFamily: fonts.family, flags},
    )
    let dataSet = dataSetWithTooltip({tooltip: title}, dataSet->Option.getOr(dict{}))
    React.jsx(
      NativeTextView.make,
      nativeProps(
        {uiTextView: true, selectable, numberOfLines, style, dataSet, allowFontScaling},
        rest,
        {children: children->Option.getUnsafe},
      ),
    )
  }
}

let \"Text" = TextView.make
let make = TextView.make
let \"Span" = NativeControls.Text.make

type attributes = {role?: [#heading | #paragraph], @as("aria-level") ariaLevel?: int}

@val @scope("Object")
external textProps: (attributes, dict<unknown>, {style: option<Style.t>}) => props = "assign"

let createHeadingElement = level =>
  React.component((props: props) => {
    let {?style} = props
    let rest = JsObject.omitBabelRest(props, ["style"])
    let attr = AppEnv.isWeb ? {role: #heading, ariaLevel: level} : {}
    React.jsx(TextView.make, textProps(attr, rest, {style: style}))
  })

let \"H1" = createHeadingElement(1)
let \"H2" = createHeadingElement(2)
let \"H3" = createHeadingElement(3)
let \"H4" = createHeadingElement(4)
let \"H5" = createHeadingElement(5)
let \"H6" = createHeadingElement(6)

module Paragraph = {
  @react.componentWithProps
  let make = (props: props) => {
    let {?style} = props
    let rest = JsObject.omitBabelRest(props, ["style"])
    let attr = AppEnv.isWeb ? {role: #paragraph} : {}
    React.jsx(
      TextView.make,
      textProps(
        attr,
        rest,
        {
          style: Some(
            Style.Array([Ui.textMd, Ui.leadingRelaxed, style->Option.getOr(Style.Undefined)]),
          ),
        },
      ),
    )
  }
}

let \"P" = Paragraph.make

module H1View = {
  let make = \"H1"
}

module H3View = {
  let make = \"H3"
}
