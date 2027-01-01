type themeName = [#light | #dark | #dim]

@module("#/alf/alfThemes") external light: RescriptUi.theme = "light"
@module("#/alf/alfThemes") external dark: RescriptUi.theme = "dark"
@module("#/alf/alfThemes") external dim: RescriptUi.theme = "dim"

let getBackgroundColor = (theme: themeName) => {
  let theme = switch theme {
  | #light => light
  | #dark => dark
  | #dim => dim
  }
  theme.atoms.bg->RescriptUi.backgroundColor
}

let useThemeName = (): themeName => {
  let colorScheme = NativeApi.useColorScheme()
  let {colorMode, darkTheme} = ShellState.useThemePrefs()
  if (colorMode === #system && colorScheme === Nullable.make(#light)) || colorMode === #light {
    #light
  } else {
    (darkTheme->Option.getOr(#dim) :> themeName)
  }
}

let updateDocument = (theme: themeName) => {
  if AppEnv.isWeb {
    switch BrowserGeometry.windowIfPresent {
    | None => ()
    | Some(window) =>
      let doc = BrowserGeometry.windowDocument(window)
      let html = BrowserGeometry.documentElement(doc)
      let meta = BrowserGeometry.querySelector(doc, "meta[name=\"theme-color\"]")
      // Remove any other color-mode classes before setting the current theme.
      BrowserGeometry.setClassName(
        html,
        BrowserGeometry.className(html)->String.replaceRegExp(/(theme)--\w+/g, ""),
      )
      BrowserNavigation.addClass(BrowserNavigation.classList(html), "theme--" ++ (theme :> string))
      meta->Option.forEach(meta =>
        BrowserGeometry.setAttribute(meta, "content", getBackgroundColor(theme))
      )
      BrowserStorage.setItem(
        BrowserGeometry.windowLocalStorage(window),
        "ALF_THEME",
        Nullable.make(theme :> string),
      )
    }
  }
}

let useColorModeTheme = () => {
  let theme = useThemeName()
  React.useLayoutEffect1(() => {
    updateDocument(theme)
    None
  }, [theme])
  theme
}
