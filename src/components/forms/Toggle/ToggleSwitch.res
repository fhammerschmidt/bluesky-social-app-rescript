module Style = NativeStyle

type empty = ToggleChoice.empty

type styles = {
  baseStyles: array<Style.t>,
  baseHoverStyles: array<Style.t>,
  indicatorStyles: array<Style.t>,
}

@get external primary500: RescriptUi.palette => string = "primary_500"
@get external primary100: RescriptUi.palette => string = "primary_100"
@get external contrast50: RescriptUi.palette => string = "contrast_50"
@get external negative100: RescriptUi.palette => string = "negative_100"
@get external negative200: RescriptUi.palette => string = "negative_200"
@get external selected: ToggleItem.state => bool = "selected"
@get external hovered: ToggleItem.state => bool = "hovered"
@get external disabled: ToggleItem.state => bool = "disabled"
@get external invalid: ToggleItem.state => bool = "isInvalid"

// Preserve the original separate cache entries when an empty hover style or
// alignment object is selected again after a state transition.
let hoverStyle = (hovered, baseHoverStyles) =>
  hovered ? Style.Array(baseHoverStyles) : Style.Object(dict{})

let alignmentStyle = selected => Style.Object(
  dict{"alignSelf": JsValue.toUnknown(selected ? "flex-end" : "flex-start")},
)

let \"Switch" = React.component(@directive("'use memo'") (_: empty) => {
  let theme = RescriptUi.useTheme()
  let state = ToggleItem.useItemContext()
  let selected = selected(state)
  let hovered = hovered(state)
  let disabled = disabled(state)
  let isInvalid = invalid(state)
  let {baseStyles, baseHoverStyles, indicatorStyles} = React.useMemo5((): styles => {
    let base = []
    let baseHover = []
    let indicator = []
    if selected {
      base
      ->Array.push(
        Style.Object(dict{"backgroundColor": JsValue.toUnknown(primary500(theme.palette))}),
      )
      ->ignore
      if hovered {
        baseHover
        ->Array.push(
          Style.Object(
            dict{"backgroundColor": JsValue.toUnknown(RescriptUi.primary400(theme.palette))},
          ),
        )
        ->ignore
      }
    } else {
      base
      ->Array.push(
        Style.Object(
          dict{"backgroundColor": JsValue.toUnknown(RescriptUi.contrast200(theme.palette))},
        ),
      )
      ->ignore
      if hovered {
        baseHover
        ->Array.push(
          Style.Object(
            dict{"backgroundColor": JsValue.toUnknown(RescriptUi.contrast100(theme.palette))},
          ),
        )
        ->ignore
      }
    }
    if isInvalid {
      base
      ->Array.push(
        Style.Object(dict{"backgroundColor": JsValue.toUnknown(negative200(theme.palette))}),
      )
      ->ignore
      if hovered {
        baseHover
        ->Array.push(
          Style.Object(dict{"backgroundColor": JsValue.toUnknown(negative100(theme.palette))}),
        )
        ->ignore
      }
      if selected {
        base
        ->Array.push(
          Style.Object(
            dict{"backgroundColor": JsValue.toUnknown(RescriptUi.negative500(theme.palette))},
          ),
        )
        ->ignore
        if hovered {
          baseHover
          ->Array.push(
            Style.Object(
              dict{"backgroundColor": JsValue.toUnknown(RescriptUi.negative400(theme.palette))},
            ),
          )
          ->ignore
        }
      }
    }
    if disabled {
      base
      ->Array.push(
        Style.Object(dict{"backgroundColor": JsValue.toUnknown(contrast50(theme.palette))}),
      )
      ->ignore
      if selected {
        base
        ->Array.push(
          Style.Object(dict{"backgroundColor": JsValue.toUnknown(primary100(theme.palette))}),
        )
        ->ignore
      }
    }
    {baseStyles: base, baseHoverStyles: disabled ? [] : baseHover, indicatorStyles: indicator}
  }, (theme, hovered, disabled, selected, isInvalid))
  let dimensions = React.useMemo0(() => Style.Object(
    dict{
      "height": JsValue.toUnknown(28),
      "width": JsValue.toUnknown(48),
      "padding": JsValue.toUnknown(3),
    },
  ))
  let hover = React.useMemo2(() => hoverStyle(hovered, baseHoverStyles), (baseHoverStyles, hovered))
  let background = theme.atoms.bg
  let outerStyle = React.useMemo3(
    () => Style.Array([
      RescriptUi.relative,
      RescriptUi.roundedFull,
      Style.Object(background),
      dimensions,
      RescriptUi.transitionColor,
      Style.Array(baseStyles),
      hover,
    ]),
    (baseStyles, background, hover),
  )
  let layout = React.useMemo0(() =>
    Reanimated.linearTransition
    ->Reanimated.duration(RescriptUi.platformNumber({web: 100.0, default_: 200.0}))
    ->Reanimated.easeBuilder(Reanimated.inOut(Reanimated.cubic))
  )
  let white = RescriptUi.white(theme.palette)
  let indicatorSize = React.useMemo1(() => Style.Object(
    dict{
      "backgroundColor": JsValue.toUnknown(white),
      "height": JsValue.toUnknown(22),
      "width": JsValue.toUnknown(22),
    },
  ), [white])
  let indicatorAlignment = React.useMemo1(() => alignmentStyle(selected), [selected])
  let indicatorView = React.useMemo3(
    () =>
      <Reanimated.LayoutStyle
        layout
        style={Style.Array([
          RescriptUi.roundedFull,
          indicatorSize,
          indicatorAlignment,
          Style.Array(indicatorStyles),
        ])}
      />,
    (indicatorStyles, indicatorSize, indicatorAlignment),
  )
  React.useMemo2(
    () => <NativeView style=outerStyle>{indicatorView}</NativeView>,
    (outerStyle, indicatorView),
  )
})

let make = \"Switch"
