type options = {iosUseWillEvents?: bool}

let useIsKeyboardVisible = options => {
  let (isKeyboardVisible, setKeyboardVisible) = ReactState.useBoolState(false)
  let useWillEvents =
    AppEnv.isIos &&
    options->Option.flatMap(({?iosUseWillEvents}: options) => iosUseWillEvents)->Option.getOr(false)
  let showEvent = useWillEvents ? #keyboardWillShow : #keyboardDidShow
  let hideEvent = useWillEvents ? #keyboardWillHide : #keyboardDidHide
  React.useEffect2(() => {
    let showListener = NativeApi.Keyboard.addListener(showEvent, _ => setKeyboardVisible(true))
    let hideListener = NativeApi.Keyboard.addListener(hideEvent, _ => setKeyboardVisible(false))
    Some(
      () => {
        NativeApi.Keyboard.remove(hideListener)
        NativeApi.Keyboard.remove(showListener)
      },
    )
  }, (showEvent, hideEvent))
  [isKeyboardVisible]
}
