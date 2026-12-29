module Style = NativeStyle
module Ui = RescriptUi

type variant = [#solid | #outline | #ghost]

type color = [
  | #primary
  | #secondary
  | #secondary_inverted
  | #negative
  | #primary_subtle
  | #negative_subtle
]

type size = [#tiny | #small | #medium | #large]
type shape = [#round | #square | #rectangular | #default]
type styles = {baseStyles: array<Style.t>, hoverStyles: array<Style.t>}

let background = color => Style.Object(dict{"backgroundColor": JsValue.toUnknown(color)})
let borderColor = color => Style.Object(dict{"borderColor": JsValue.toUnknown(color)})
let textColor = color => Style.Object(dict{"color": JsValue.toUnknown(color)})

let disabledText = color => Style.Object(
  dict{"color": JsValue.toUnknown(color), "opacity": JsValue.toUnknown(0.5)},
)

let visualStyles = (
  theme: Ui.theme,
  variant: option<variant>,
  color: option<color>,
  disabled: bool,
) => {
  let palette = theme.palette
  let atoms = theme.atoms
  let solid = (base, hover, inactive) =>
    disabled
      ? {baseStyles: [inactive], hoverStyles: []}
      : {baseStyles: [base], hoverStyles: [hover]}
  let outline = (border, inactive, hover) => {
    baseStyles: [
      Ui.border,
      Style.Object(atoms.bg),
      Style.Object(dict{"borderWidth": JsValue.toUnknown(1)}),
      Ui.border,
      borderColor(disabled ? inactive : border),
    ],
    hoverStyles: disabled ? [] : hover,
  }
  let ghost = hover =>
    disabled
      ? {baseStyles: [], hoverStyles: []}
      : {baseStyles: [Style.Object(atoms.bg)], hoverStyles: [background(hover)]}
  switch (variant, color) {
  | (Some(#solid), Some(#primary)) =>
    solid(
      background(palette.primary_500),
      background(palette.primary_600),
      background(palette->Ui.primary200),
    )
  | (Some(#solid), Some(#secondary)) =>
    solid(
      Style.Object(atoms->Ui.bgContrast50),
      Style.Object(atoms.bg_contrast_100),
      Style.Object(atoms->Ui.bgContrast50),
    )
  | (Some(#solid), Some(#secondary_inverted)) =>
    solid(
      background(palette->Ui.contrast900),
      background(palette->Ui.contrast975),
      background(palette->Ui.contrast600),
    )
  | (Some(#solid), Some(#negative)) =>
    solid(
      background(palette->Ui.negative500),
      background(palette->Ui.negative600),
      background(palette->Ui.negative700),
    )
  | (Some(#solid), Some(#primary_subtle)) =>
    solid(
      background(palette.primary_50),
      background(palette.primary_100),
      background(palette.primary_50),
    )
  | (Some(#solid), Some(#negative_subtle)) =>
    solid(
      background(palette->Ui.negative50),
      background(palette->Ui.negative100),
      background(palette->Ui.negative50),
    )
  | (Some(#outline), Some(#primary)) =>
    outline(
      palette.primary_500,
      palette->Ui.primary200,
      [Ui.border, background(palette.primary_50)],
    )
  | (Some(#outline), Some(#secondary | #secondary_inverted)) =>
    outline(
      palette->Ui.contrast300,
      palette->Ui.contrast200,
      [Style.Object(atoms->Ui.bgContrast50)],
    )
  | (Some(#outline), Some(#negative | #negative_subtle)) =>
    outline(
      palette->Ui.negative500,
      palette->Ui.negative200,
      [Ui.border, background(palette->Ui.negative50)],
    )
  | (Some(#ghost), Some(#primary)) => ghost(palette.primary_100)
  | (Some(#ghost), Some(#secondary | #secondary_inverted)) => ghost(palette.contrast_50)
  | (Some(#ghost), Some(#negative | #negative_subtle)) => ghost(palette->Ui.negative100)
  | _ => {baseStyles: [], hoverStyles: []}
  }
}

let padding = (vertical, horizontal, gap) => Style.Object(
  dict{
    "paddingVertical": JsValue.toUnknown(vertical),
    "paddingHorizontal": JsValue.toUnknown(horizontal),
    "gap": JsValue.toUnknown(gap),
  },
)

let rectangular = (vertical, horizontal, radius, gap) => Style.Object(
  dict{
    "paddingVertical": JsValue.toUnknown(vertical),
    "paddingHorizontal": JsValue.toUnknown(horizontal),
    "borderRadius": JsValue.toUnknown(radius),
    "gap": JsValue.toUnknown(gap),
  },
)

let square = side => Style.Object(
  dict{"height": JsValue.toUnknown(side), "width": JsValue.toUnknown(side)},
)

let sizeStyles = (shape: shape, size: option<size>) =>
  switch shape {
  | #default =>
    switch size {
    | Some(#large) => [Ui.roundedFull, padding(12., 24., 6.)]
    | Some(#medium) => [Ui.roundedFull, padding(9., 28., 5.)]
    | Some(#small) => [Ui.roundedFull, padding(8., 14., 5.)]
    | Some(#tiny) => [Ui.roundedFull, padding(5., 10., 3.)]
    | None => []
    }
  | #rectangular =>
    switch size {
    | Some(#large) => [rectangular(12., 25., 10., 3.)]
    | Some(#medium) => [rectangular(9., 16., 8., 3.)]
    | Some(#small) => [rectangular(8., 13., 8., 3.)]
    | Some(#tiny) => [rectangular(5., 9., 6., 2.)]
    | None => []
    }
  | #round | #square =>
    let dimensions = switch size {
    | Some(#large) => [square(44.)]
    | Some(#medium | #small) => [square(33.)]
    | Some(#tiny) => [square(25.)]
    | None => []
    }
    let rounding = if shape === #round {
      Ui.roundedFull
    } else if size === Some(#tiny) {
      Style.Object(dict{"borderRadius": JsValue.toUnknown(6.)})
    } else {
      Ui.roundedSm
    }
    Array.concat(dimensions, [rounding])
  }

let get = (theme, variant, color, size, shape, disabled) => {
  let {baseStyles, hoverStyles} = visualStyles(theme, variant, color, disabled)
  {baseStyles: Array.concat(baseStyles, sizeStyles(shape, size)), hoverStyles}
}

let foreground = (theme: Ui.theme, variant, color, disabled) => {
  let palette = theme.palette
  let atoms = theme.atoms
  switch (variant, color) {
  | (Some(#solid), Some(#primary)) => [
      textColor(
        disabled
          ? Ui.selectThemeColor(
              Ui.themeName(theme),
              {
                light: palette->Ui.white,
                dim: atoms->Ui.textInverted->Ui.color,
                dark: atoms->Ui.textInverted->Ui.color,
              },
            )
          : palette->Ui.white,
      ),
    ]
  | (Some(#solid), Some(#secondary)) => [
      disabled ? textColor(palette->Ui.contrast300) : Style.Object(atoms.text_contrast_medium),
    ]
  | (Some(#solid), Some(#secondary_inverted)) => [
      disabled ? textColor(palette->Ui.contrast300) : Style.Object(atoms->Ui.textInverted),
    ]
  | (Some(#solid), Some(#negative)) => [
      textColor(disabled ? palette->Ui.negative300 : palette->Ui.white),
    ]
  | (Some(#solid), Some(#primary_subtle)) => [
      textColor(disabled ? palette->Ui.primary200 : palette.primary_600),
    ]
  | (Some(#solid), Some(#negative_subtle)) => [
      textColor(disabled ? palette->Ui.negative200 : palette->Ui.negative600),
    ]
  | (Some(#outline | #ghost), Some(#primary)) => [
      disabled ? disabledText(palette.primary_600) : textColor(palette.primary_600),
    ]
  | (Some(#outline | #ghost), Some(#secondary | #secondary_inverted)) => [
      textColor(disabled ? palette->Ui.contrast300 : palette->Ui.contrast600),
    ]
  | (Some(#outline | #ghost), Some(#negative | #negative_subtle)) => [
      disabled ? disabledText(palette->Ui.negative400) : textColor(palette->Ui.negative400),
    ]
  | _ => []
  }
}

let text = (theme, variant, color, size, disabled) => {
  let typeStyles = switch size {
  | Some(#large) => [Ui.textMd, Ui.fontMedium]
  | Some(#medium | #small) => [Ui.textSm, Ui.fontMedium]
  | Some(#tiny) => [Ui.textXs, Ui.fontSemiBold]
  | None => []
  }
  Ui.flattenStyleObject(
    Style.Array(Array.concat(foreground(theme, variant, color, disabled), typeStyles)),
  )
}
