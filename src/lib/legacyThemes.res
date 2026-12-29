type sourcePalette = {
  white: string,
  black: string,
  contrast_0: string,
  contrast_25: string,
  contrast_50: string,
  contrast_100: string,
  contrast_600: string,
  contrast_700: string,
  primary_500: string,
}

@module("#/alf/alfThemes") external lightPalette: sourcePalette = "lightPalette"
@module("#/alf/alfThemes") external darkPalette: sourcePalette = "darkPalette"
@module("#/alf/alfThemes") external dimPalette: sourcePalette = "dimPalette"
@module("#/alf/tokens") @scope("fontWeight") external normal: string = "normal"
@module("#/alf/tokens") @scope("fontWeight") external semiBold: string = "semiBold"
@module("#/alf/tokens") @scope("fontWeight") external bold: string = "bold"

let textStyle = (fontSize, fontWeight): LegacyThemeTypes.typographyStyle => {
  fontSize,
  letterSpacing: RescriptUi.tracking,
  fontWeight,
}

let defaultTheme: LegacyThemeTypes.theme = {
  colorScheme: #light,
  palette: {
    default_: {
      background: lightPalette.white,
      backgroundLight: lightPalette.contrast_25,
      text: lightPalette.black,
      textLight: lightPalette.contrast_700,
      textInverted: lightPalette.white,
      link: lightPalette.primary_500,
      border: lightPalette.contrast_100,
    },
    primary: {
      background: Styles.colors->Dict.getUnsafe("blue3"),
      backgroundLight: Styles.colors->Dict.getUnsafe("blue2"),
      text: Styles.colors->Dict.getUnsafe("white"),
      textLight: Styles.colors->Dict.getUnsafe("blue0"),
      textInverted: Styles.colors->Dict.getUnsafe("blue3"),
      link: Styles.colors->Dict.getUnsafe("blue0"),
      border: Styles.colors->Dict.getUnsafe("blue4"),
    },
    secondary: {
      background: Styles.colors->Dict.getUnsafe("green3"),
      backgroundLight: Styles.colors->Dict.getUnsafe("green2"),
      text: Styles.colors->Dict.getUnsafe("white"),
      textLight: Styles.colors->Dict.getUnsafe("green1"),
      textInverted: Styles.colors->Dict.getUnsafe("green4"),
      link: Styles.colors->Dict.getUnsafe("green1"),
      border: Styles.colors->Dict.getUnsafe("green4"),
    },
    inverted: {
      background: darkPalette.black,
      backgroundLight: darkPalette.contrast_50,
      text: darkPalette.white,
      textLight: darkPalette.contrast_700,
      textInverted: darkPalette.black,
      link: darkPalette.primary_500,
      border: darkPalette.contrast_100,
    },
    error: {
      background: Styles.colors->Dict.getUnsafe("red3"),
      backgroundLight: Styles.colors->Dict.getUnsafe("red2"),
      text: Styles.colors->Dict.getUnsafe("white"),
      textLight: Styles.colors->Dict.getUnsafe("red1"),
      textInverted: Styles.colors->Dict.getUnsafe("red3"),
      link: Styles.colors->Dict.getUnsafe("red1"),
      border: Styles.colors->Dict.getUnsafe("red4"),
    },
  },
  shapes: {
    button: NativeStyle.Object(dict{}),
    bigButton: NativeStyle.Object(dict{}),
    smallButton: NativeStyle.Object(dict{}),
  },
  typography: dict{
    "2xl-thin": textStyle(18.0, normal),
    "2xl": textStyle(18.0, normal),
    "2xl-medium": textStyle(18.0, semiBold),
    "2xl-bold": textStyle(18.0, semiBold),
    "2xl-heavy": textStyle(18.0, bold),
    "xl-thin": textStyle(17.0, normal),
    "xl": textStyle(17.0, normal),
    "xl-medium": textStyle(17.0, semiBold),
    "xl-bold": textStyle(17.0, semiBold),
    "xl-heavy": textStyle(17.0, bold),
    "lg-thin": textStyle(16.0, normal),
    "lg": textStyle(16.0, normal),
    "lg-medium": textStyle(16.0, semiBold),
    "lg-bold": textStyle(16.0, semiBold),
    "lg-heavy": textStyle(16.0, bold),
    "md-thin": textStyle(15.0, normal),
    "md": textStyle(15.0, normal),
    "md-medium": textStyle(15.0, semiBold),
    "md-bold": textStyle(15.0, semiBold),
    "md-heavy": textStyle(15.0, bold),
    "sm-thin": textStyle(14.0, normal),
    "sm": textStyle(14.0, normal),
    "sm-medium": textStyle(14.0, semiBold),
    "sm-bold": textStyle(14.0, semiBold),
    "sm-heavy": textStyle(14.0, bold),
    "xs-thin": textStyle(13.0, normal),
    "xs": textStyle(13.0, normal),
    "xs-medium": textStyle(13.0, semiBold),
    "xs-bold": textStyle(13.0, semiBold),
    "xs-heavy": textStyle(13.0, bold),
    "title-2xl": textStyle(34.0, semiBold),
    "title-xl": textStyle(28.0, semiBold),
    "title-lg": {fontSize: 22.0, fontWeight: semiBold},
    "title": {fontWeight: semiBold, fontSize: 20.0, letterSpacing: RescriptUi.tracking},
    "title-sm": {fontWeight: semiBold, fontSize: 17.0, letterSpacing: RescriptUi.tracking},
    "post-text": textStyle(16.0, normal),
    "post-text-lg": textStyle(20.0, normal),
    "button-lg": {fontWeight: semiBold, fontSize: 18.0, letterSpacing: RescriptUi.tracking},
    "button": {fontWeight: semiBold, fontSize: 14.0, letterSpacing: RescriptUi.tracking},
    "mono": {
      fontSize: 14.0,
      fontFamily: NativeApi.Platform.os === "android" ? "monospace" : "Courier New",
    },
  },
}

let darkTheme: LegacyThemeTypes.theme = {
  ...defaultTheme,
  colorScheme: #dark,
  palette: {
    ...defaultTheme.palette,
    default_: {
      background: darkPalette.contrast_0,
      backgroundLight: darkPalette.contrast_25,
      text: darkPalette.white,
      textLight: darkPalette.contrast_600,
      textInverted: darkPalette.black,
      link: darkPalette.primary_500,
      border: darkPalette.contrast_100,
    },
    primary: {
      ...defaultTheme.palette.primary,
      textInverted: Styles.colors->Dict.getUnsafe("blue2"),
    },
    secondary: {
      ...defaultTheme.palette.secondary,
      textInverted: Styles.colors->Dict.getUnsafe("green2"),
    },
    inverted: {
      background: darkPalette.white,
      backgroundLight: lightPalette.contrast_50,
      text: lightPalette.black,
      textLight: lightPalette.contrast_700,
      textInverted: darkPalette.white,
      link: lightPalette.primary_500,
      border: lightPalette.contrast_100,
    },
  },
}

let dimTheme: LegacyThemeTypes.theme = {
  ...darkTheme,
  palette: {
    ...darkTheme.palette,
    default_: {
      background: dimPalette.contrast_0,
      backgroundLight: dimPalette.contrast_25,
      text: dimPalette.white,
      textLight: dimPalette.contrast_700,
      textInverted: dimPalette.black,
      link: dimPalette.primary_500,
      border: dimPalette.contrast_100,
    },
  },
}
