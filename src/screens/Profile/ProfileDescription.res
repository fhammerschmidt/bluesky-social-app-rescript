type value = {text: string, richText: SdkRichText.t}
type state = Pending(value) | Resolved(value)

let value = state =>
  switch state {
  | Pending(value) | Resolved(value) => value
  }

let makePending = text => Pending({text, richText: SdkRichText.makeText({text: text})})

// Resolve facets through the public AppView client, including when logged out.
let use = text => {
  let client = SessionContexts.useAppviewClient()
  let (state, dispatch) = ReactState.useLazyDataDispatchState(() => makePending(text))
  let setState = ReactState.dispatchValue(dispatch)
  if value(state).text !== text {
    // React immediately re-renders this component before committing the new text.
    setState(makePending(text))
  }
  React.useEffect2(() => {
    let ignoreResult = ref(false)
    let resolve = async () => {
      let richText = SdkRichText.makeText({text: text})
      (await SdkRichText.detectFacets(richText, client))->ignore
      if !ignoreResult.contents {
        setState(Resolved({text, richText}))
      }
    }
    resolve()->ignore
    Some(() => ignoreResult := true)
  }, (text, client))
  state
}
