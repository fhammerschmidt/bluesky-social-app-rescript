type themeUpdate = {themeName: AlfSdk.themeName, theme: AlfSdk.theme}

module Provider = {
  let make = React.Context.provider(Alf.\"Context")
}

@react.component
let make = (~children) => {
  let alf = Alf.useAlf()
  let themeName = UseColorModeTheme.useThemeName()
  if alf.themeName === themeName {
    children
  } else {
    let value = ObjectSpread.copyUpdate(alf, (): themeUpdate => {
      themeName,
      theme: Alf.themeForName(alf.themes, themeName),
    })
    <Provider value>{children}</Provider>
  }
}

let \"AppThemeProvider" = make
