module View = Bindings.NativeView
module Collapsable = Bindings.NativeView.Collapsable
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module Ui = RescriptUi
module U = OnboardingAvatarUi
module Shot = Bindings.ViewShot

module LazyViewShot = {
  let make = Bindings.ReactElements.lazyModule(() => Shot.loadModule())
}

let sizeMultiplier = 5.
type canvasRef = {capture: unit => promise<option<string>>}
type props = {ref?: React.ref<Null.t<canvasRef>>}

// Hidden off-screen surface for ViewShot; keep the native module lazy.
let \"PlaceholderCanvas" = (_: props, ref) => {
  let {avatar} = U.useAvatar()
  let viewshotRef = React.useRef((Nullable.null: Nullable.t<Shot.instance>))
  let styles = React.useMemo0(() => {
    let dimensions = U.sizeStyle(150. *. sizeMultiplier)
    (
      Style.Array([Ui.absolute, Style.Object(dict{"top": V.toUnknown(-2000)})]),
      Style.Array([Ui.alignCenter, Ui.justifyCenter, dimensions]),
    )
  })
  let (container, imageContainer) = styles
  React.useImperativeHandleOnEveryRender(ref, () => {
    capture: async () =>
      switch viewshotRef.current {
      | Nullable.Value(node) if V.isTruthy(Shot.captureMethod(node)) =>
        Some(await Shot.capture(node))
      | _ => None
      },
  })
  <View style=container>
    <React.Suspense fallback=React.null>
      <LazyViewShot
        ref=viewshotRef
        options={{
          fileName: "placeholderAvatar",
          format: #jpg,
          quality: 0.8,
          height: 150. *. sizeMultiplier,
          width: 150. *. sizeMultiplier,
        }}
      >
        <Collapsable
          style={Style.Array([
            imageContainer,
            Style.Object(dict{"backgroundColor": V.toUnknown(avatar.backgroundColor :> string)}),
          ])}
          collapsable=false
        >
          {U.icon(avatar.placeholder.component, 85. *. sizeMultiplier, "white")}
        </Collapsable>
      </LazyViewShot>
    </React.Suspense>
  </View>
}

let \"PlaceholderCanvas" = React.forwardRef(\"PlaceholderCanvas")

let make = \"PlaceholderCanvas"
