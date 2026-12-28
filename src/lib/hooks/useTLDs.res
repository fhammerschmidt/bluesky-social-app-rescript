let loaded: ref<option<Tldts.t>> = ref(None)
let loading: ref<option<promise<Tldts.t>>> = ref(None)

// Keep the literal import at module scope so it remains lazy in the web bundle.
let loadTLDs = () =>
  switch loading.contents {
  | Some(pending) => pending
  | None =>
    let pending = Tldts.loadCjsModule()->JsPromise.thenMapWithRejection(
      module_ => {
        loaded := Some(module_)
        module_
      },
      error => {
        loading := None
        JsExn.throw(error)
      },
    )
    loading := Some(pending)
    pending
  }

let useTLDs = () => {
  let (tlds, setTlds) = ReactState.useOptionalDataState(loaded.contents)
  React.useEffect0(() => {
    loadTLDs()->JsPromise.thenWithRejection(module_ => setTlds(Some(module_)), _ => ())->ignore
    None
  })
  tlds
}
