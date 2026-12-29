type name = [#light | #dark | #dim]
type themes = {light: RescriptUi.theme, dark: RescriptUi.theme, dim: RescriptUi.theme}
type alf = {...RescriptUi.alf, themeName: name, themes: themes}
@module("#/alf") external useAlf: unit => alf = "useAlf"
@module("#/alf/util/useColorModeTheme") external useThemeName: unit => name = "useThemeName"
@module("#/alf") external context: React.Context.t<alf> = "Context"

module Provider = {
  let make = React.Context.provider(context)
}

type themeUpdate = {themeName: name, theme: RescriptUi.theme}

@react.component
let make = (~children) => {
  let alf = useAlf()
  let themeName = useThemeName()
  if alf.themeName === themeName {
    children
  } else {
    let theme = switch themeName {
    | #light => alf.themes.light
    | #dark => alf.themes.dark
    | #dim => alf.themes.dim
    }
    let value = ObjectSpread.copyUpdate(alf, (): themeUpdate => {themeName, theme})
    <Provider value>{children}</Provider>
  }
}

let \"AppThemeProvider" = make
