module Style = Bindings.NativeStyle

module Logo = {
  type props = {allowVariants: bool, width: float, height?: float, fill?: string}
  @module("#/view/icons/Logo") external make: React.component<props> = "Logo"
}

module Logotype = {
  type props = {width: float, fill: string}
  @module("#/view/icons/Logotype") external make: React.component<props> = "Logotype"
}

module ScrollableInner = {
  type props = {label: string, children: React.element}
  @module("#/components/Dialog") external make: React.component<props> = "ScrollableInner"
}

module Button = {
  type props<'a> = {
    label: string,
    color: [#primary_subtle | #secondary],
    size: [#large],
    onPress: unit => 'a,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props<'a>> = "Button"
}

module ButtonIcon = {
  type props = {icon: TEMPLATE.icon}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

@module("#/lib/media/save-image")
external useSaveImageToMediaLibrary: unit => string => promise<unit> = "useSaveImageToMediaLibrary"

// Retain the raw native error argument rather than normalizing it to exn.
@module("./qrCodeNativeSave")
external saveNativeQrCode: (
  string,
  unit => unit,
  Bindings.JsPromise.reason => unit,
  unit => unit,
) => promise<unit> = "saveNativeQrCode"

type nativeLogDetails = {error: Bindings.JsPromise.reason}

@module("#/logger") @scope("logger")
external logSaveError: (string, nativeLogDetails) => unit = "error"
