type size = {width: float, height: float}
let captureView: (React.ref<Nullable.t<NativeView.node>>, size) => promise<string>
let releaseCapturedView: string => unit
