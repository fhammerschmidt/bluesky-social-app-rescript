// IMPORTANT: This is unused. Expo statically extracts these fonts.
// All used fonts MUST be configured here. Unused fonts can be commented out.
let \"DO_NOT_USE" = () =>
  ExpoFont.useAssetFonts(
    dict{
      "Inter-Regular": ExpoAsset.requireAsset("../../../assets/fonts/inter/Inter-Regular.otf"),
      "Inter-Italic": ExpoAsset.requireAsset("../../../assets/fonts/inter/Inter-Italic.otf"),
      "Inter-Medium": ExpoAsset.requireAsset("../../../assets/fonts/inter/Inter-Medium.otf"),
      "Inter-MediumItalic": ExpoAsset.requireAsset(
        "../../../assets/fonts/inter/Inter-MediumItalic.otf",
      ),
      "Inter-SemiBold": ExpoAsset.requireAsset("../../../assets/fonts/inter/Inter-SemiBold.otf"),
      "Inter-SemiBoldItalic": ExpoAsset.requireAsset(
        "../../../assets/fonts/inter/Inter-SemiBoldItalic.otf",
      ),
      "Inter-Bold": ExpoAsset.requireAsset("../../../assets/fonts/inter/Inter-Bold.otf"),
      "Inter-BoldItalic": ExpoAsset.requireAsset(
        "../../../assets/fonts/inter/Inter-BoldItalic.otf",
      ),
    },
  )
