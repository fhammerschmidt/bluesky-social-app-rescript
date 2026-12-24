module Lingui = Bindings.Lingui

// Keep Metro asset requires inside their original lazy platform callbacks.
@val external requireAsset: string => Bindings.ExpoImage.asset = "require"

let useAppIconSets = () => {
  let {translate: l} = Lingui.useLingui()
  React.useMemo1(() => {
    let defaults: array<AppIconTypes.icon> = [
      {
        id: "default_light",
        name: l(Lingui.msg({context: "Name of app icon variant", message: "Light"})),
        iosImage: () => requireAsset("../../../../assets/app-icons/ios_icon_legacy_light.png"),
        androidImage: () =>
          requireAsset("../../../../assets/app-icons/android_icon_legacy_light.png"),
      },
      {
        id: "default_dark",
        name: l(Lingui.msg({context: "Name of app icon variant", message: "Dark"})),
        iosImage: () => requireAsset("../../../../assets/app-icons/ios_icon_legacy_dark.png"),
        androidImage: () =>
          requireAsset("../../../../assets/app-icons/android_icon_legacy_dark.png"),
      },
    ]
    let core: array<AppIconTypes.icon> = [
      {
        id: "core_aurora",
        name: l(Lingui.msg({context: "Name of app icon variant", message: "Aurora"})),
        iosImage: () => requireAsset("../../../../assets/app-icons/ios_icon_core_aurora.png"),
        androidImage: () =>
          requireAsset("../../../../assets/app-icons/android_icon_core_aurora.png"),
      },
      {
        id: "core_sunrise",
        name: l(Lingui.msg({context: "Name of app icon variant", message: "Sunrise"})),
        iosImage: () => requireAsset("../../../../assets/app-icons/ios_icon_core_sunrise.png"),
        androidImage: () =>
          requireAsset("../../../../assets/app-icons/android_icon_core_sunrise.png"),
      },
      {
        id: "core_sunset",
        name: l(Lingui.msg({context: "Name of app icon variant", message: "Sunset"})),
        iosImage: () => requireAsset("../../../../assets/app-icons/ios_icon_core_sunset.png"),
        androidImage: () =>
          requireAsset("../../../../assets/app-icons/android_icon_core_sunset.png"),
      },
      {
        id: "core_midnight",
        name: l(Lingui.msg({context: "Name of app icon variant", message: "Midnight"})),
        iosImage: () => requireAsset("../../../../assets/app-icons/ios_icon_core_midnight.png"),
        androidImage: () =>
          requireAsset("../../../../assets/app-icons/android_icon_core_midnight.png"),
      },
      {
        id: "core_flat_blue",
        name: l(Lingui.msg({context: "Name of app icon variant", message: "Flat Blue"})),
        iosImage: () => requireAsset("../../../../assets/app-icons/ios_icon_core_flat_blue.png"),
        androidImage: () =>
          requireAsset("../../../../assets/app-icons/android_icon_core_flat_blue.png"),
      },
      {
        id: "core_flat_white",
        name: l(Lingui.msg({context: "Name of app icon variant", message: "Flat White"})),
        iosImage: () => requireAsset("../../../../assets/app-icons/ios_icon_core_flat_white.png"),
        androidImage: () =>
          requireAsset("../../../../assets/app-icons/android_icon_core_flat_white.png"),
      },
      {
        id: "core_flat_black",
        name: l(Lingui.msg({context: "Name of app icon variant", message: "Flat Black"})),
        iosImage: () => requireAsset("../../../../assets/app-icons/ios_icon_core_flat_black.png"),
        androidImage: () =>
          requireAsset("../../../../assets/app-icons/android_icon_core_flat_black.png"),
      },
      {
        id: "core_classic",
        name: l(Lingui.msg({context: "Name of app icon variant", message: "Bluesky Classic™"})),
        iosImage: () => requireAsset("../../../../assets/app-icons/ios_icon_core_classic.png"),
        androidImage: () =>
          requireAsset("../../../../assets/app-icons/android_icon_core_classic.png"),
      },
    ]
    {AppIconTypes.defaults, core}
  }, [l])
}
