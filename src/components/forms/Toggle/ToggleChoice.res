module Style = NativeStyle

type flags = {hovered: bool, focused: bool, selected: bool, disabled: bool, isInvalid: bool}

type styleInput = {
  theme: RescriptUi.theme,
  hovered: bool,
  focused: bool,
  selected: bool,
  disabled: bool,
  isInvalid: bool,
}

type styles = {
  baseStyles: array<Style.t>,
  baseHoverStyles: array<Style.t>,
  indicatorStyles: array<Style.t>,
}

@get external inputTheme: styleInput => RescriptUi.theme = "theme"
@get external inputHovered: styleInput => bool = "hovered"
@get external inputSelected: styleInput => bool = "selected"
@get external inputDisabled: styleInput => bool = "disabled"
@get external inputInvalid: styleInput => bool = "isInvalid"
@get external palette: RescriptUi.theme => RescriptUi.palette = "palette"
@get external primary500: RescriptUi.palette => string = "primary_500"
@get external primary100: RescriptUi.palette => string = "primary_100"
@get external contrast50: RescriptUi.palette => string = "contrast_50"
@get external negative25: RescriptUi.palette => string = "negative_25"
@get external negative300: RescriptUi.palette => string = "negative_300"
@module("#/alf") @scope("atoms") external userSelectNone: Style.t = "user_select_none"

let colors = (backgroundColor, borderColor) => Style.Object(
  dict{
    "backgroundColor": JsValue.toUnknown(backgroundColor),
    "borderColor": JsValue.toUnknown(borderColor),
  },
)

// TODO(eric) refactor to memoize styles without knowledge of state.
let createSharedToggleStyles = input => {
  let theme = inputTheme(input)
  let hovered = inputHovered(input)
  let selected = inputSelected(input)
  let disabled = inputDisabled(input)
  let isInvalid = inputInvalid(input)
  let base = []
  let baseHover = []
  let indicator = []
  if selected {
    base->Array.push(colors(primary500(palette(theme)), primary500(palette(theme))))->ignore
    if hovered {
      baseHover
      ->Array.push(
        colors(RescriptUi.primary400(palette(theme)), RescriptUi.primary400(palette(theme))),
      )
      ->ignore
    }
  } else {
    base
    ->Array.push(
      colors(RescriptUi.contrast25(palette(theme)), RescriptUi.contrast100(palette(theme))),
    )
    ->ignore
    if hovered {
      baseHover
      ->Array.push(colors(contrast50(palette(theme)), RescriptUi.contrast200(palette(theme))))
      ->ignore
    }
  }
  if isInvalid {
    base->Array.push(colors(negative25(palette(theme)), negative300(palette(theme))))->ignore
    if hovered {
      baseHover
      ->Array.push(colors(negative25(palette(theme)), RescriptUi.negative600(palette(theme))))
      ->ignore
    }
    if selected {
      base
      ->Array.push(
        colors(RescriptUi.negative500(palette(theme)), RescriptUi.negative500(palette(theme))),
      )
      ->ignore
      if hovered {
        baseHover
        ->Array.push(
          colors(RescriptUi.negative400(palette(theme)), RescriptUi.negative400(palette(theme))),
        )
        ->ignore
      }
    }
  }
  if disabled {
    base
    ->Array.push(
      colors(RescriptUi.contrast100(palette(theme)), RescriptUi.contrast400(palette(theme))),
    )
    ->ignore
    if selected {
      base
      ->Array.push(colors(primary100(palette(theme)), RescriptUi.contrast400(palette(theme))))
      ->ignore
    }
  }
  {baseStyles: base, baseHoverStyles: disabled ? [] : baseHover, indicatorStyles: indicator}
}

type labelProps = {style?: Style.t, children?: React.element}
@get external labelChildren: labelProps => React.element = "children"
@get external labelStyle: labelProps => Style.t = "style"
@get external contextDisabled: ToggleItem.state => bool = "disabled"
@get external contextSelected: ToggleItem.state => bool = "selected"
@get external contextHovered: ToggleItem.state => bool = "hovered"
@get external contextFocused: ToggleItem.state => bool = "focused"
@get external contextInvalid: ToggleItem.state => bool = "isInvalid"

let \"LabelText" = React.component(@directive("'use no memo'") (props: labelProps) => {
  let children = labelChildren(props)
  let style = labelStyle(props)
  let theme = RescriptUi.useTheme()
  let disabled = ToggleItem.useItemContext()->contextDisabled
  let color = disabled
    ? RescriptUi.color(RescriptUi.textContrastLow(theme.atoms))
    : RescriptUi.color(theme.atoms.text_contrast_high)
  let textColor = React.useMemo1(
    () => Style.Object(dict{"color": JsValue.toUnknown(color)}),
    [color],
  )
  let padding = React.useMemo0(() =>
    RescriptUi.native(Style.Object(dict{"paddingTop": JsValue.toUnknown(2)}))
  )
  let style = React.useMemo2(
    () => Style.Array([
      RescriptUi.fontSemiBold,
      RescriptUi.leadingTight,
      userSelectNone,
      textColor,
      padding,
      style,
    ]),
    (style, textColor),
  )
  React.useMemo2(() => <RescriptUi.Text style>{children}</RescriptUi.Text>, (children, style))
})

type empty = {}

let useChoiceStyles = (theme, hovered, focused, selected, disabled, isInvalid) =>
  React.useMemo6(
    () => createSharedToggleStyles({theme, hovered, focused, selected, disabled, isInvalid}),
    (disabled, focused, hovered, isInvalid, selected, theme),
  )

let \"Checkbox" = React.component(@directive("'use no memo'") (_: empty) => {
  let theme = RescriptUi.useTheme()
  let context = ToggleItem.useItemContext()
  let selected = contextSelected(context)
  let hovered = contextHovered(context)
  let focused = contextFocused(context)
  let disabled = contextDisabled(context)
  let isInvalid = contextInvalid(context)
  let {baseStyles, baseHoverStyles} = useChoiceStyles(
    theme,
    hovered,
    focused,
    selected,
    disabled,
    isInvalid,
  )
  let dimensions = React.useMemo0(() => Style.Object(
    dict{
      "borderWidth": JsValue.toUnknown(1),
      "height": JsValue.toUnknown(24),
      "width": JsValue.toUnknown(24),
      "borderRadius": JsValue.toUnknown(6),
    },
  ))
  let hover = React.useMemo2(
    () => hovered ? Style.Array(baseHoverStyles) : Style.Object(dict{}),
    (baseHoverStyles, hovered),
  )
  let border = RescriptUi.borderContrastHigh(theme.atoms)
  let style = React.useMemo3(
    () => Style.Array([
      RescriptUi.justifyCenter,
      RescriptUi.alignCenter,
      Style.Object(border),
      RescriptUi.transitionColor,
      dimensions,
      Style.Array(baseStyles),
      hover,
    ]),
    (baseStyles, border, hover),
  )
  let colors = palette(theme)
  let mark = React.useMemo2(() =>
    selected
      ? React.jsx(
          SvgIconCheck.\"CheckThick_Stroke2_Corner0_Rounded",
          dict{
            "width": JsValue.toUnknown(14),
            "fill": JsValue.toUnknown(RescriptUi.white(colors)),
          },
        )
      : ReactElements.FalsyChild.make(JsValue.toUnknown(selected))
  , (selected, colors))
  React.useMemo2(() => <NativeView style>{mark}</NativeView>, (style, mark))
})

@get external flagHovered: flags => bool = "hovered"
@get external flagFocused: flags => bool = "focused"
@get external flagSelected: flags => bool = "selected"
@get external flagDisabled: flags => bool = "disabled"
@get external flagInvalid: flags => bool = "isInvalid"

let \"BaseRadio" = React.component(@directive("'use no memo'") (props: flags) => {
  let hovered = flagHovered(props)
  let focused = flagFocused(props)
  let selected = flagSelected(props)
  let disabled = flagDisabled(props)
  let isInvalid = flagInvalid(props)
  let theme = RescriptUi.useTheme()
  let {baseStyles, baseHoverStyles, indicatorStyles} = useChoiceStyles(
    theme,
    hovered,
    focused,
    selected,
    disabled,
    isInvalid,
  )
  let dimensions = React.useMemo0(() => Style.Object(
    dict{
      "borderWidth": JsValue.toUnknown(1),
      "height": JsValue.toUnknown(25),
      "width": JsValue.toUnknown(25),
      "margin": JsValue.toUnknown(-1),
    },
  ))
  let hover = React.useMemo2(
    () => hovered ? Style.Array(baseHoverStyles) : Style.Object(dict{}),
    (baseHoverStyles, hovered),
  )
  let border = RescriptUi.borderContrastHigh(theme.atoms)
  let style = React.useMemo3(
    () => Style.Array([
      RescriptUi.justifyCenter,
      RescriptUi.alignCenter,
      RescriptUi.roundedFull,
      Style.Object(border),
      RescriptUi.transitionColor,
      dimensions,
      Style.Array(baseStyles),
      hover,
    ]),
    (baseStyles, border, hover),
  )
  let colors = palette(theme)
  let mark = React.useMemo3(
    () =>
      selected
        ? <NativeView
            style={Style.Array([
              RescriptUi.absolute,
              RescriptUi.roundedFull,
              Style.Object(dict{"height": JsValue.toUnknown(12), "width": JsValue.toUnknown(12)}),
              Style.Object(dict{"backgroundColor": JsValue.toUnknown(RescriptUi.white(colors))}),
              Style.Array(indicatorStyles),
            ])}
          />
        : ReactElements.FalsyChild.make(JsValue.toUnknown(selected)),
    (indicatorStyles, selected, colors),
  )
  React.useMemo2(() => <NativeView style>{mark}</NativeView>, (style, mark))
})

// Radio forwards every context property, including the original name field.
// The complete context is structurally a superset of the five BaseRadio flags.
external copiedFlags: ToggleItem.state => flags = "%identity"
external copiedWebFlags: dict<unknown> => flags = "%identity"

let \"Radio" = React.component(@directive("'use no memo'") (_: empty) => {
  let context = ToggleItem.useItemContext()
  React.useMemo1(
    () =>
      React.jsx(
        \"BaseRadio",
        AppEnv.isNative
          ? JsObject.copy(context)->copiedFlags
          : JsObject.omitOwnEnumerable(context, [])->copiedWebFlags,
      ),
    [context],
  )
})

type labeledProps = {label: string, selected: bool}
@get external rawLabel: labeledProps => string = "label"
@get external rawSelected: labeledProps => bool = "selected"

let \"RadioWithLabel" = React.component(@directive("'use no memo'") (props: labeledProps) => {
  let label = rawLabel(props)
  let selected = rawSelected(props)
  let theme = RescriptUi.useTheme()
  let (style, radio) = React.useMemo0(() => (
    Style.Array([RescriptUi.flex1, RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapSm]),
    React.jsx(\"Radio", {}),
  ))
  let color = selected ? theme.atoms.text : theme.atoms.text_contrast_high
  let textStyle = React.useMemo1(
    () => Style.Array([
      RescriptUi.fontMedium,
      RescriptUi.flex1,
      RescriptUi.textMd,
      RescriptUi.leadingTight,
      Style.Object(color),
    ]),
    [color],
  )
  React.useMemo2(() =>
    <NativeView style>
      {radio}
      {React.jsx(\"LabelText", {style: textStyle, children: React.string(label)})}
    </NativeView>
  , (label, textStyle))
})

module LabelTextView = {
  type props = labelProps
  let make = \"LabelText"
}

module CheckboxView = {
  let make = \"Checkbox"
}

module RadioView = {
  let make = \"Radio"
}
