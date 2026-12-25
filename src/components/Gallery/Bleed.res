module Style = Bindings.NativeStyle
module Ref = Bindings.ReactRef
type context = {bleedRef: React.ref<Nullable.t<Bindings.NativeView.node>>}
let context = React.createContext({bleedRef: {React.current: Nullable.null}})
Bindings.ReactState.setContextDisplayName(context, "GalleryBleedContext")

type nodeProps = {
  ref: Ref.t<Bindings.NativeView.node>,
  style: Style.t,
}

@get external nodeProps: React.element => nodeProps = "props"
@get @return(nullable) external optionalNodeProps: React.element => option<nodeProps> = "props"
type cloneProps = {ref: Ref.callback<Bindings.NativeView.node>, style: Style.t}
type props = {children: React.element}

/** The gallery measures itself against this host ref. */
let \"Bleed" = React.component(({children}: props) => {
  let ref = React.useRef(Nullable.null)
  if !React.isValidElement(children) {
    JsError.throwWithMessage("Gallery.Bleed children must be a single React element")
  } else {
    let externalRef = switch optionalNodeProps(children) {
    | Some(props) => props.ref
    | None => Ref.Undefined
    }
    React.jsx(
      context->React.Context.provider,
      {
        value: {bleedRef: ref},
        children: React.cloneElement(
          children,
          {
            ref: ReactRefInterop.mergeRefs([Ref.Object(ref), externalRef]),
            style: Style.Array([nodeProps(children).style, RescriptUi.overflowHidden]),
          },
        ),
      },
    )
  }
})

let make = \"Bleed"
let useGalleryBleed = () => React.useContext(context)
