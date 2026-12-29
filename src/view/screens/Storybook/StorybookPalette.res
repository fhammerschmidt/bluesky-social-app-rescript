module Style = NativeStyle
module Ui = RescriptUi

let swatchRow = colors =>
  <NativeView style={Style.Array([Ui.flexRow, Ui.gapMd])}>
    {React.array(
      colors->Array.mapWithIndex((color, index) =>
        <NativeView
          key={Int.toString(index)}
          style={Style.Array([
            Ui.flex1,
            color,
            Style.Object(dict{"height": JsValue.toUnknown(60.)}),
          ])}
        />
      ),
    )}
  </NativeView>

let colorRow = colors =>
  <NativeView style={Style.Array([Ui.flexRow, Ui.gapMd])}>
    {React.array(
      colors->Array.mapWithIndex((color, index) =>
        <NativeView
          key={Int.toString(index)}
          style={Style.Array([
            Ui.flex1,
            Style.Object(
              dict{"height": JsValue.toUnknown(60.), "backgroundColor": JsValue.toUnknown(color)},
            ),
          ])}
        />
      ),
    )}
  </NativeView>

type props = {}

@react.componentWithProps
let make = (_: props) => {
  let {atoms, palette} = Ui.useTheme()
  <NativeView style={Style.Array([Ui.gapMd])}>
    {swatchRow([
      Style.Object(atoms.bg_contrast_25),
      Style.Object(atoms.bg_contrast_50),
      Style.Object(atoms.bg_contrast_100),
      Style.Object(atoms.bg_contrast_200),
      Style.Object(atoms.bg_contrast_300),
      Style.Object(atoms.bg_contrast_400),
      Style.Object(atoms.bg_contrast_500),
      Style.Object(atoms.bg_contrast_600),
      Style.Object(atoms.bg_contrast_700),
      Style.Object(atoms.bg_contrast_800),
      Style.Object(atoms.bg_contrast_900),
      Style.Object(atoms.bg_contrast_950),
      Style.Object(atoms.bg_contrast_975),
    ])}
    {colorRow([
      palette.primary_25,
      palette.primary_50,
      palette.primary_100,
      palette.primary_200,
      palette.primary_300,
      palette.primary_400,
      palette.primary_500,
      palette.primary_600,
      palette.primary_700,
      palette.primary_800,
      palette.primary_900,
      palette.primary_950,
      palette.primary_975,
    ])}
    {colorRow([
      palette.positive_25,
      palette.positive_50,
      palette.positive_100,
      palette.positive_200,
      palette.positive_300,
      palette.positive_400,
      palette.positive_500,
      palette.positive_600,
      palette.positive_700,
      palette.positive_800,
      palette.positive_900,
      palette.positive_950,
      palette.positive_975,
    ])}
    {colorRow([
      palette.negative_25,
      palette.negative_50,
      palette.negative_100,
      palette.negative_200,
      palette.negative_300,
      palette.negative_400,
      palette.negative_500,
      palette.negative_600,
      palette.negative_700,
      palette.negative_800,
      palette.negative_900,
      palette.negative_950,
      palette.negative_975,
    ])}
  </NativeView>
}

let \"Palette" = make
