module Style = NativeStyle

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

// Permission failures reject directly. Only the asset save is caught, and
// completion runs outside the raw catch just as in the native API flow.
let saveNativeQrCode = async (
  uri: string,
  onDenied: unit => unit,
  onError: JsPromise.reason => unit,
  onSaved: unit => unit,
) => {
  let permission = await MediaLibrary.requestPermissionsAsync(Some(true), None)
  if !permission.granted {
    let _ = onDenied()
  } else {
    let saved = ref(false)
    await NativeControl.createSelectedAwaitGuardAfter(_ => Some({
      start: () => ExpoMediaLibrary.createAsset(MediaLibrary.\"Asset", `file://${uri}`),
      onSuccess: () => saved := true,
      onFailure: reason => onError(reason),
      after: () =>
        if saved.contents {
          onSaved()
        },
    }))()
  }
}

type nativeLogDetails = {error: JsPromise.reason}

@module("#/logger") @scope("logger")
external logSaveError: (string, nativeLogDetails) => unit = "error"
