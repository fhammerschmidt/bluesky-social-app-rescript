// The default implementation is the inert web fallback.
type props = LightboxTypes.itemProps
let make = React.memo(React.component((_props: props) => <Bindings.NativeView />))
