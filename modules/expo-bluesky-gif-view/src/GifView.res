type nativeModule
@module("expo") external requireNativeModule: string => nativeModule = "requireNativeModule"
@send external prefetch: (nativeModule, array<string>) => promise<unit> = "prefetchAsync"

type nativeHandle
@send external play: nativeHandle => promise<unknown> = "playAsync"
@send external pause: nativeHandle => promise<unknown> = "pauseAsync"
@send external toggle: nativeHandle => promise<unknown> = "toggleAsync"

@module("expo-modules-core")
external requireNativeViewManager: string => React.component<dict<unknown>> =
  "requireNativeViewManager"

// ViewProps is an open native interface; forward all supplied fields unchanged.
external nativeProps: GifViewTypes.props => dict<unknown> = "%identity"
let native = requireNativeModule("ExpoBlueskyGifView")
let nativeView = requireNativeViewManager("ExpoBlueskyGifView")
let prefetchAsync = async sources => await prefetch(native, sources)

@react.componentWithProps
let make = (props: GifViewTypes.props) => {
  let nativeRef = React.useRef(Nullable.null)
  let handle = React.useMemo0((): GifViewTypes.handle => {
    let run = async action => {
      let pending = switch nativeRef.current {
      | Nullable.Value(view) => action(view)
      | _ => Promise.resolve(Bindings.JsValue.toUnknown())
      }
      let _ = await pending
    }
    {playAsync: () => run(play), pauseAsync: () => run(pause), toggleAsync: () => run(toggle)}
  })
  Bindings.ReactState.useImperativeHandleRef(props.ref, () => handle, [handle])
  let forwarded = dict{}
  Bindings.JsObject.copyOwnEnumerableTo(forwarded, nativeProps(props))
  forwarded->Dict.set("ref", Bindings.JsValue.toUnknown(nativeRef))
  React.jsx(nativeView, forwarded)
}

let \"GifView" = GifViewTypes.withPrefetch(React.memo(make), prefetchAsync)
