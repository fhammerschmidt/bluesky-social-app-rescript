module Style = NativeStyle

@react.component
let make = (~title, ~subtitle=?, ~description=?, ~divider, ~testID=?) => {
  let theme = RescriptUi.useTheme()
  <NativeView
    ?testID
    style={Style.Array([
      RescriptUi.gap2xs,
      RescriptUi.pxLg,
      RescriptUi.pbXs,
      divider
        ? Style.Array([
            RescriptUi.mtMd,
            RescriptUi.pt4xl,
            RescriptUi.borderT,
            Style.Object(theme.atoms.border_contrast_low),
          ])
        : RescriptUi.pt2xl,
    ])}
  >
    {switch subtitle {
    | Some(subtitle) if subtitle !== "" =>
      <RescriptUi.Text
        style={Style.Array([RescriptUi.textSm, Style.Object(theme.atoms.text_contrast_medium)])}
      >
        {React.string(subtitle)}
      </RescriptUi.Text>
    | _ => ReactElements.undefined
    }}
    <RescriptUi.Text
      role=#heading
      style={Style.Array([RescriptUi.textXl, RescriptUi.fontBold, Style.Object(theme.atoms.text)])}
    >
      {React.string(title)}
    </RescriptUi.Text>
    {switch description {
    | Some(description) if description !== "" =>
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.ptXs,
          RescriptUi.textSm,
          RescriptUi.leadingSnug,
          Style.Object(theme.atoms.text_contrast_medium),
        ])}
      >
        {React.string(description)}
      </RescriptUi.Text>
    | _ => ReactElements.undefined
    }}
  </NativeView>
}

let \"SectionHeader" = make
