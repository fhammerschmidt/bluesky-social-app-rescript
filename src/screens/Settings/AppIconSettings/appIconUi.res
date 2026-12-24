module Style = Bindings.NativeStyle
@module("#/env") external isAndroid: bool = "IS_ANDROID"
@module("#/env") external isInternal: bool = "IS_INTERNAL"
type assetOptions = {ios: Bindings.ExpoImage.asset, android: Bindings.ExpoImage.asset}
type styleOptions = {ios: Style.t, android: Style.t}
@module("#/alf") external platformAsset: assetOptions => Bindings.ExpoImage.asset = "platform"
@module("#/alf") external platformStyle: styleOptions => Style.t = "platform"
@module("#/alf") @scope("atoms") external curveContinuous: Style.t = "curve_continuous"
@module("#/alf") @scope("atoms") external pLg: Style.t = "p_lg"
@module("#/alf") @scope("atoms") external mtXl: Style.t = "mt_xl"
@module("#/alf") @scope("atoms") external mbSm: Style.t = "mb_sm"
@module("#/alf") @scope("atoms") external borderB: Style.t = "border_b"

module Content = {
  type props = {contentContainerStyle: Style.t, children: React.element}
  @module("#/components/Layout") external make: React.component<props> = "Content"
}

module Group = {
  type props = {
    @as("type") kind: [#radio],
    label: string,
    values: array<string>,
    maxSelections: int,
    onChange: array<string> => unit,
    children: React.element,
  }

  @module("#/components/forms/Toggle") external make: React.component<props> = "Group"
}

module Row = {
  type interaction = {hovered: bool, pressed: bool}
  type props = {label: string, name: string, children: interaction => React.element}
  @module("#/components/forms/Toggle") external make: React.component<props> = "Item"
}

module Pressable = {
  type props = {
    accessibilityLabel: string,
    accessibilityHint: string,
    targetScale: float,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/lib/custom-animations/PressableScale")
  external make: React.component<props> = "PressableScale"
}

@get external bgContrast50: RescriptUi.themeAtoms => RescriptUi.colorAtom = "bg_contrast_50"

@get
external borderContrastHigh: RescriptUi.themeAtoms => RescriptUi.colorAtom = "border_contrast_high"

@get
external borderContrastMedium: RescriptUi.themeAtoms => RescriptUi.colorAtom =
  "border_contrast_medium"
