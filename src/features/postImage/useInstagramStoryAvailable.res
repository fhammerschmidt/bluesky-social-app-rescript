type props = {enabled: bool}

let useInstagramStoryAvailable = ({enabled}: props) => {
  let (isAvailable, setIsAvailable) = Bindings.ReactState.useBoolState(false)
  React.useEffect1(() => {
    if !enabled {
      None
    } else {
      let cancelled = ref(false)
      Bindings.InstagramStory.isAvailable()
      ->Bindings.JsPromise.thenDo(available => {
        if !cancelled.contents {
          setIsAvailable(available)
        }
      })
      ->Bindings.JsPromise.catchRaw(_ => ())
      ->ignore
      Some(() => cancelled.contents = true)
    }
  }, [enabled])
  enabled && isAvailable
}
