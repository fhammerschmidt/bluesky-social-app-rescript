type themeName = [#light | #dark | #dim]
let getBackgroundColor: themeName => string
let useThemeName: unit => themeName
let useColorModeTheme: unit => themeName
