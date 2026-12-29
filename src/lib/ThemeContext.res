let context = React.createContext(LegacyThemes.defaultTheme)
ReactState.setContextDisplayName(context, "ThemeContext")
let \"ThemeContext" = context
let useTheme = () => React.useContext(context)

module Provider = {
  let make = React.Context.provider(context)
}

@react.component
let make = (~theme: [#light | #dim | #dark], ~children=?) => {
  let value = switch theme {
  | #dark => LegacyThemes.darkTheme
  | #dim => LegacyThemes.dimTheme
  | _ => LegacyThemes.defaultTheme
  }
  <Provider value>{children->Option.getOr(ReactElements.undefined)}</Provider>
}

let \"ThemeProvider" = make
