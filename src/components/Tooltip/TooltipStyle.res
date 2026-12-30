module Ui = RescriptUi
let bubbleMaxWidth = 240.0
let arrowSize = 12.0
let arrowHalfSize = arrowSize / 2.0
let minEdgeSpace = Ui.paddingLeft(Ui.pxLg)
type border = {color: option<string>, width: float}
type colors = {surface: string, text: string, border: border}

let getTooltipStyle = (theme: Ui.theme, color: TooltipTypes.color) => {
  let border =
    color === #outlined || color === #primary
      ? {color: Some(Ui.borderColor(theme.atoms.border_contrast_low)), width: 1.0}
      : {color: None, width: 0.0}
  switch color {
  | #primary => {surface: theme.palette.primary_50, text: theme.palette.primary_600, border}
  | #default | #outlined =>
    let dark = Ui.backgroundColor(theme.atoms.bg_contrast_100)
    {
      surface: Ui.selectThemeColor(
        Ui.themeName(theme),
        {light: Ui.backgroundColor(theme.atoms.bg), dark, dim: dark},
      ),
      text: Ui.color(theme.atoms.text),
      border,
    }
  }
}
