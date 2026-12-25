type scrollOptions = {offset: float, animated?: bool}

type navigationArgs = {
  scrollRef: React.ref<Nullable.t<Bindings.BrowserNavigation.scrollHandle>>,
  itemWidthsRef: React.ref<Map.t<float, float>>,
  currentIndexRef: React.ref<float>,
  scrollTo: scrollOptions => unit,
  onSettle: float => unit,
  itemCount: float,
  resetKey: string,
}

type scrollArgs = {
  scrollRef: React.ref<Nullable.t<Bindings.BrowserNavigation.scrollHandle>>,
  itemWidthsRef: React.ref<Map.t<float, float>>,
  currentIndexRef: React.ref<float>,
  itemCount: float,
  resetKey: string,
  onNavigate: float => unit,
}

let node = (scrollRef: React.ref<Nullable.t<Bindings.BrowserNavigation.scrollHandle>>) =>
  switch scrollRef.current->Nullable.toOption {
  | Some(handle) => handle->Bindings.BrowserNavigation.getScrollableNode
  | None => Nullable.undefined
  }
