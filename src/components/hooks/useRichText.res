// Resolve facets for the active text/client only; an outdated request must
// never replace the immediate raw SDK instance after an edit or unmount.
let useRichText = text => {
  let (prevText, setPrevText) = ReactState.useStringState(text)
  let (raw, setRaw) = SdkRichText.useLazyState(() => SdkRichText.makeText({text: text}))
  let (resolved, setResolved) = ReactState.useDataDispatchState(None)
  let setResolved = ReactState.dispatchValue(setResolved)
  let client = ListQueryContext.useAppviewClient()
  if text !== prevText {
    setPrevText(text)
    setRaw(SdkRichText.makeText({text: text}))
    setResolved(None)
  }
  React.useEffect2(() => {
    let ignored = ref(false)
    let resolve = async () => {
      let richText = SdkRichText.makeText({text: text})
      let _ = await SdkRichText.detectFacets(richText, client)
      if !ignored.contents {
        setResolved(Some(richText))
      }
    }
    resolve()->ignore
    Some(() => ignored := true)
  }, (text, client))
  (resolved->Option.getOr(raw), resolved->Option.isNone)
}
