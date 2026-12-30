type statusEvent = {nativeEvent: {isActive: bool}}

type nativeProps = {
  onChangeStatus: statusEvent => unit,
  children: React.element,
  enabled: bool,
  style: Bindings.NativeStyle.t,
}

module NativeView = {
  @module("expo-modules-core")
  external requireNativeViewManager: string => React.component<nativeProps> =
    "requireNativeViewManager"

  let make = requireNativeViewManager("ExpoBlueskyVisibilityView")
}

type nativeModule

@module("expo-modules-core")
external requireNativeModule: string => nativeModule = "requireNativeModule"

@send external updateActiveView: nativeModule => promise<unknown> = "updateActiveViewAsync"
let nativeModule = requireNativeModule("ExpoBlueskyVisibilityView")

let updateActiveViewAsync = async () => {
  let _ = await nativeModule->updateActiveView
}

@react.componentWithProps
let make = (
  {children, onChangeStatus: outerOnChangeStatus, enabled}: SwissArmyTypes.visibilityProps,
) => {
  let onChangeStatus = React.useCallback1(
    (event: statusEvent) => outerOnChangeStatus(event.nativeEvent.isActive),
    [outerOnChangeStatus],
  )
  <NativeView
    onChangeStatus
    enabled
    style={Bindings.NativeStyle.Object(dict{"flex": Bindings.JsValue.toUnknown(1.)})}
  >
    {children}
  </NativeView>
}

let default = make
