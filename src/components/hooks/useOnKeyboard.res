let useOnKeyboard = (eventName, callback) => React.useEffect2(() => {
    let subscription = NativeApi.Keyboard.addListener(eventName, callback)
    Some(() => NativeApi.Keyboard.remove(subscription))
  }, (eventName, callback))
