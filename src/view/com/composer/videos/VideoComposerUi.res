module View = Bindings.NativeView
module V = Bindings.JsValue
module Style = Bindings.NativeStyle
module Ui = RescriptUi

type asset = Bindings.ExpoImagePicker.asset
type video = MediaVideoTypes.compressedVideo
type previewProps = {asset: asset, video: video, isActivePost: bool, clear: unit => unit}
type backdropProps = {uri: string}
type queryClient

let aspectRatio = asset => {
  let raw =
    V.isTruthy(asset->Bindings.ExpoImagePicker.width) &&
    V.isTruthy(asset->Bindings.ExpoImagePicker.height)
      ? Some(asset->Bindings.ExpoImagePicker.width /. asset->Bindings.ExpoImagePicker.height)
      : None
  switch raw {
  | Some(ratio) if !Float.isNaN(ratio) => Math.max(ratio, 0.5)
  | _ => 1.
  }
}

@module("#/state/preferences") external useAutoplayDisabled: unit => bool = "useAutoplayDisabled"
@module("#/alf") @scope("atoms") external absolute: Style.t = "absolute"
@module("#/alf") @scope("atoms") external inset0: Style.t = "inset_0"
@module("#/alf") @scope("atoms") external ptXs: Style.t = "pt_xs"
@module("#/alf") @scope("atoms") external gapLg: Style.t = "gap_lg"
@module("#/alf") @scope("atoms") external pxLg: Style.t = "px_lg"
@module("#/alf") @scope("atoms") external hFull: Style.t = "h_full"
@module("#/alf") @scope("atoms") external wFull: Style.t = "w_full"
@module("#/alf") @scope("atoms") external textCenter: Style.t = "text_center"
@module("#/alf") @scope("atoms") external roundedMd: Style.t = "rounded_md"
@module("#/alf") @scope("atoms") external overflowHidden: Style.t = "overflow_hidden"
@get external bgContrast50: Ui.themeAtoms => Style.t = "bg_contrast_50"

module ConstrainedImage = {
  type props = {aspectRatio: float, minMobileAspectRatio: float, children: React.element}

  @module("#/components/images/AutoSizedImage")
  external make: React.component<props> = "ConstrainedImage"
}

module RemoveBtn = {
  type props = {onRemove: unit => unit}

  @module("#/view/com/composer/ExternalEmbedRemoveBtn")
  external make: React.component<props> = "ExternalEmbedRemoveBtn"
}

module PlayButtonIcon = {
  @module("#/components/video/PlayButtonIcon")
  external make: React.component<dict<unknown>> = "PlayButtonIcon"
}

let previewContainer = Style.Array([
  Ui.flex1,
  Style.Object(dict{"backgroundColor": V.toUnknown("black")}),
])

let playOverlay = () =>
  <View style={Style.Array([absolute, inset0, Ui.justifyCenter, Ui.alignCenter])}>
    {React.jsx(PlayButtonIcon.make, dict{})}
  </View>
