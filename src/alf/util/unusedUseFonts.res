// IMPORTANT: This is unused. Expo statically extracts these fonts.
// All used fonts MUST be configured here. Unused fonts can be commented out.
// This is used for both web fonts and native fonts.
let \"DO_NOT_USE" = () =>
  ExpoFont.useAssetFonts(
    dict{
      "InterVariable": ExpoAsset.requireAsset("../../../assets/fonts/inter/InterVariable.woff2"),
      "InterVariable-Italic": ExpoAsset.requireAsset(
        "../../../assets/fonts/inter/InterVariable-Italic.woff2",
      ),
    },
  )
