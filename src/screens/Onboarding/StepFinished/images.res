type asset = Bindings.ExpoImage.asset
type assetPlatform = {native: asset, web: asset}
@module("#/alf") external platform: assetPlatform => asset = "platform"

@module("../../../../assets/images/onboarding/value_prop_1_light.webp")
external light1: asset = "default"

@module("../../../../assets/images/onboarding/value_prop_1_light_borderless.webp")
external light1Web: asset = "default"

@module("../../../../assets/images/onboarding/value_prop_1_dim.webp")
external dim1: asset = "default"

@module("../../../../assets/images/onboarding/value_prop_1_dim_borderless.webp")
external dim1Web: asset = "default"

@module("../../../../assets/images/onboarding/value_prop_1_dark.webp")
external dark1: asset = "default"

@module("../../../../assets/images/onboarding/value_prop_1_dark_borderless.webp")
external dark1Web: asset = "default"

@module("../../../../assets/images/onboarding/value_prop_2_light.webp")
external light2: asset = "default"

@module("../../../../assets/images/onboarding/value_prop_2_dim.webp")
external dim2: asset = "default"

@module("../../../../assets/images/onboarding/value_prop_2_dark.webp")
external dark2: asset = "default"

@module("../../../../assets/images/onboarding/value_prop_3_light.webp")
external light3: asset = "default"

@module("../../../../assets/images/onboarding/value_prop_3_dim.webp")
external dim3: asset = "default"

@module("../../../../assets/images/onboarding/value_prop_3_dark.webp")
external dark3: asset = "default"

let \"PROP_1" = dict{
  "light": platform({native: light1, web: light1Web}),
  "dim": platform({native: dim1, web: dim1Web}),
  "dark": platform({native: dark1, web: dark1Web}),
}

let \"PROP_2" = dict{
  "light": light2,
  "dim": dim2,
  "dark": dark2,
}

let \"PROP_3" = dict{
  "light": light3,
  "dim": dim3,
  "dark": dark3,
}
