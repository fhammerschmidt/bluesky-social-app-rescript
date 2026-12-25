module Style = NativeStyle

// Preserve raw width/rest values from ALF's native style flattening.
@module("#/alf") external flatten: Style.t => dict<unknown> = "flatten"
@get external width: dict<unknown> => unknown = "width"
@get external lineHeight: dict<unknown> => option<float> = "lineHeight"

type textProps = {style?: Style.t, blend?: bool}

let \"Text" = React.component(({?blend, ?style}: textProps) => {
  let {fonts, flags, theme: t} = RescriptUi.useAlf()
  let flat = flatten(style->Option.getOr(Style.Undefined))
  let maxWidth = width(flat)
  let flattened = JsObject.omitOwnEnumerable(flat, ["width"])
  let normalized = RescriptUi.normalizeTextStyles(
    Style.Array([RescriptUi.textSm, RescriptUi.leadingSnug, Style.Object(flattened)]),
    {fontScale: fonts.scaleMultiplier, fontFamily: fonts.family, flags},
  )
  let lineHeight = lineHeight(normalized)->Option.getOr(14.0)
  let rest = JsObject.omitOwnEnumerable(normalized, ["lineHeight"])
  <NativeView
    style={Style.Array([
      RescriptUi.flexGrow,
      Style.Object(
        dict{
          "maxWidth": maxWidth,
          "paddingVertical": JsValue.toUnknown(lineHeight * 0.15),
        },
      ),
    ])}
  >
    <NativeView
      style={Style.Array([
        RescriptUi.roundedMd,
        Style.Object(t.atoms->RescriptUi.bgContrast50),
        Style.Object(
          dict{
            "height": JsValue.toUnknown(lineHeight * 0.7),
            "opacity": JsValue.toUnknown(blend->Option.getOr(false) ? 0.6 : 1.0),
          },
        ),
        Style.Object(rest),
      ])}
    />
  </NativeView>
})

module TextLine = {
  let make = \"Text"
}

type circleProps = {children?: React.element, size: float, blend?: bool, style?: Style.t}

let \"Circle" = React.component(({?children, size, ?blend, ?style}: circleProps) => {
  let t = RescriptUi.useTheme()
  <NativeView
    style={Style.Array([
      RescriptUi.justifyCenter,
      RescriptUi.alignCenter,
      RescriptUi.roundedFull,
      Style.Object(t.atoms->RescriptUi.bgContrast50),
      Style.Object(
        dict{
          "width": JsValue.toUnknown(size),
          "height": JsValue.toUnknown(size),
          "opacity": JsValue.toUnknown(blend->Option.getOr(false) ? 0.6 : 1.0),
        },
      ),
      style->Option.getOr(Style.Undefined),
    ])}
  >
    {children->Option.getOr(ReactElements.undefined)}
  </NativeView>
})

module Round = {
  let make = \"Circle"
}

type pillProps = {size: float, blend?: bool, style?: Style.t}

let \"Pill" = React.component(({size, ?blend, ?style}: pillProps) => {
  let t = RescriptUi.useTheme()
  <NativeView
    style={Style.Array([
      RescriptUi.roundedFull,
      Style.Object(t.atoms->RescriptUi.bgContrast50),
      Style.Object(
        dict{
          "width": JsValue.toUnknown(size * 1.618),
          "height": JsValue.toUnknown(size),
          "opacity": JsValue.toUnknown(blend->Option.getOr(false) ? 0.6 : 1.0),
        },
      ),
      style->Option.getOr(Style.Undefined),
    ])}
  />
})

module RoundedPill = {
  let make = \"Pill"
}

// A rounded rectangle for images and square avatars.
let \"Block" = React.component(({?blend, ?style}: textProps) => {
  let t = RescriptUi.useTheme()
  <NativeView
    style={Style.Array([
      RescriptUi.roundedMd,
      Style.Object(t.atoms->RescriptUi.bgContrast50),
      Style.Object(dict{"opacity": JsValue.toUnknown(blend->Option.getOr(false) ? 0.6 : 1.0)}),
      style->Option.getOr(Style.Undefined),
    ])}
  />
})

module Box = {
  let make = \"Block"
}

type layoutProps = {children?: React.element, style?: Style.t}

let \"Col" = React.component(({?children, ?style}: layoutProps) =>
  <NativeView style={Style.Array([RescriptUi.flexGrow, style->Option.getOr(Style.Undefined)])}>
    {children->Option.getOr(ReactElements.undefined)}
  </NativeView>
)

module Column = {
  let make = \"Col"
}

let \"Row" = React.component(({?children, ?style}: layoutProps) =>
  <NativeView style={Style.Array([RescriptUi.flexRow, style->Option.getOr(Style.Undefined)])}>
    {children->Option.getOr(ReactElements.undefined)}
  </NativeView>
)

module RowView = {
  let make = \"Row"
}
