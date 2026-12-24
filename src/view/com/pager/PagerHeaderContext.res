type context = {scrollY: Bindings.Reanimated.sharedValue<float>, headerHeight: float}
let \"PagerHeaderContext" = React.createContext((Null.null: Null.t<context>))
\"PagerHeaderContext"->Bindings.ReactElements.setContextDisplayName("PagerHeaderContext")

type props = {
  scrollY: Bindings.Reanimated.sharedValue<float>,
  headerHeight: float,
  children: React.element,
}

let \"PagerHeaderProvider" = React.component(({scrollY, headerHeight, children}: props) => {
  let value = React.useMemo2(() => Null.Value({scrollY, headerHeight}), (scrollY, headerHeight))
  React.jsx(\"PagerHeaderContext"->React.Context.provider, {value, children})
})

@module("#/env") external isNative: bool = "IS_NATIVE"

let usePagerHeaderContext = () => {
  let ctx = React.useContext(\"PagerHeaderContext")
  if isNative {
    switch ctx {
    | Null.Null =>
      JsError.throwWithMessage("usePagerHeaderContext must be used within a HeaderProvider")
    | Value(_) => ctx
    }
  } else {
    Null.null
  }
}
