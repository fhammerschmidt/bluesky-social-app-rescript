let getMaterialColors = (theme: AlfSdk.theme) => {
  let {palette, atoms, name} = theme
  let light = name == #light
  let bg = RescriptUi.backgroundColor(atoms.bg)
  let text = RescriptUi.color(atoms.text)
  let raised = light ? bg : RescriptUi.backgroundColor(atoms.bg_contrast_25)
  dict{
    "primary": palette.primary_500,
    "onPrimary": palette.white,
    "primaryContainer": palette.primary_50,
    "onPrimaryContainer": text,
    "inversePrimary": palette.primary_300,
    // ALF uses one accent for all three Material roles.
    "secondary": palette.primary_500,
    "onSecondary": palette.white,
    "secondaryContainer": palette.primary_50,
    "onSecondaryContainer": text,
    "tertiary": palette.primary_500,
    "onTertiary": palette.white,
    "tertiaryContainer": palette.primary_50,
    "onTertiaryContainer": text,
    "background": bg,
    "onBackground": text,
    "surface": bg,
    "onSurface": text,
    "surfaceVariant": RescriptUi.backgroundColor(atoms.bg_contrast_25),
    "onSurfaceVariant": RescriptUi.color(atoms.text_contrast_medium),
    "surfaceTint": "#00000000",
    "inverseSurface": palette.contrast_900,
    "inverseOnSurface": palette.contrast_0,
    "error": palette.negative_500,
    "onError": palette.white,
    "errorContainer": palette.negative_50,
    "onErrorContainer": text,
    "outline": RescriptUi.borderColor(atoms.border_contrast_high),
    "outlineVariant": RescriptUi.borderColor(atoms.border_contrast_low),
    "scrim": palette.black,
    "surfaceBright": light ? bg : palette.contrast_100,
    "surfaceDim": light ? palette.contrast_50 : bg,
    "surfaceContainerLowest": bg,
    "surfaceContainerLow": raised,
    "surfaceContainer": light ? palette.contrast_25 : palette.contrast_50,
    "surfaceContainerHigh": light ? palette.contrast_50 : palette.contrast_100,
    "surfaceContainerHighest": light ? palette.contrast_100 : palette.contrast_200,
  }
}

type materialTheme = {colorScheme: [#light | #dark], colorOverrides: dict<string>}

let useMaterialTheme = () => {
  let theme = RescriptUi.useTheme()
  {colorScheme: theme.scheme, colorOverrides: getMaterialColors(theme)}
}
