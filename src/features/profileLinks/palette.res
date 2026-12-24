type palette = {
  bg: string,
  bgHover: string,
  fg: string,
  tintBg: string,
  tintBorder: string,
  tintText: string,
}

// Dark themes mirror the palette scale; keeping the same support green
// requires opposite steps for the solid button, but not for tints.
let useSupportPalette = () => {
  let t = RescriptUi.useTheme()
  let light = t->RescriptUi.themeName === "light"
  {
    bg: light ? t.palette->RescriptUi.positive600 : t.palette->RescriptUi.positive400,
    bgHover: light ? t.palette->RescriptUi.positive700 : t.palette->RescriptUi.positive300,
    fg: t.palette->RescriptUi.white,
    tintBg: t.palette->RescriptUi.positive25,
    tintBorder: t.palette->RescriptUi.positive100,
    tintText: t.palette->RescriptUi.positive700,
  }
}
