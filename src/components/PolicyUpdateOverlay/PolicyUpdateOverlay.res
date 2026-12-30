@react.component
let make = () => {
  let {state, setIsReadyToShowOverlay} = PolicyUpdateContext.usePolicyUpdateContext()
  React.useEffect1(() => {
    setIsReadyToShowOverlay()
    None
  }, [setIsReadyToShowOverlay])
  if state.completed {
    React.null
  } else {
    <PolicyUpdatePortal>
      <FullWindowOverlay>
        <NativeView
          style={NativeStyle.Array([
            RescriptUi.fixed,
            RescriptUi.inset0,
            // iOS uses the native full-window overlay; a zIndex makes taps pass through.
            if AppEnv.isIos {
              NativeStyle.False
            } else {
              NativeStyle.Object(dict{"zIndex": JsValue.toUnknown(9999.0)})
            },
          ])}
        >
          <PolicyUpdate202508 state />
        </NativeView>
      </FullWindowOverlay>
    </PolicyUpdatePortal>
  }
}

let \"PolicyUpdateOverlay" = make
