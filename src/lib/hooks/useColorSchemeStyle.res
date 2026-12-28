let useColorSchemeStyle = (lightStyle, darkStyle) =>
  ThemeContext.useTheme().colorScheme === #dark ? darkStyle : lightStyle
