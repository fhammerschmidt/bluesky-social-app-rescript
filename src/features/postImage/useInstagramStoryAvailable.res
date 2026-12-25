type props = {enabled: bool}

let useInstagramStoryAvailable = ({enabled}: props) => {
  let (isAvailable, setIsAvailable) = ReactState.useBoolState(false)
  React.useEffect1(() => {
    if !enabled {
      None
    } else {
      let cancelled = ref(false)
      InstagramStory.isAvailable()
      ->JsPromise.thenDo(available => {
        if !cancelled.contents {
          setIsAvailable(available)
        }
      })
      ->JsPromise.catchRaw(_ => ())
      ->ignore
      Some(() => cancelled.contents = true)
    }
  }, [enabled])
  enabled && isAvailable
}
