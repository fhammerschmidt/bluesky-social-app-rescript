module Style = NativeStyle
type props = {header: string, children?: React.element}

let \"ContentBlock" = React.component(({header, ?children}: props) => {
  let t = RescriptUi.useTheme()
  <NativeView
    style={Style.Array([
      RescriptUi.pyMd,
      RescriptUi.pxLg,
      RescriptUi.gapMd,
      RescriptUi.roundedMd,
      RescriptUi.border,
      Style.Object(t.atoms.bg_contrast_25),
      Style.Object(t.atoms.border_contrast_low),
    ])}
  >
    <RescriptUi.Heading2
      accessibilityRole=#header style={Style.Array([RescriptUi.textMd, RescriptUi.fontSemiBold])}
    >
      {React.string(header)}
    </RescriptUi.Heading2>
    {children->Option.getOr(ReactElements.undefined)}
  </NativeView>
})

let make = \"ContentBlock"
