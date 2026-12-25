type state = {activeLightbox: Null.t<LightboxTypes.lightbox>}

type methods = {
  openLightbox: LightboxTypes.openLightbox => unit,
  closeLightbox: unit => bool,
}

let lightboxContext: React.Context.t<state> = React.createContext({activeLightbox: Null.null})
Bindings.ReactState.setContextDisplayName(lightboxContext, "LightboxContext")

let controlContext: React.Context.t<methods> = React.createContext({
  openLightbox: _ => (),
  closeLightbox: () => false,
})

Bindings.ReactState.setContextDisplayName(controlContext, "LightboxControlContext")

let isOpenContext: React.Context.t<
  Null.t<Bindings.Reanimated.sharedValue<bool>>,
> = React.createContext(Null.null)

Bindings.ReactState.setContextDisplayName(isOpenContext, "LightboxIsOpenContext")

type scopes = {disableScope: string => unit, enableScope: string => unit}
@module("#/lib/hotkeys") external useHotkeysContext: unit => scopes = "useHotkeysContext"

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: 'fn => 'fn = "useNonReactiveCallback"

// These private conversions preserve the original open-object spread:
// foreign enumerable keys and symbols survive the writes without reconstructing
// a closed ReScript record. Each result adds only the specified typed field.
external imageView: LightboxTypes.imageSource => dict<unknown> = "%identity"
external withRect: dict<unknown> => LightboxTypes.imageSource = "%identity"
external openView: LightboxTypes.openLightbox => dict<unknown> = "%identity"
external withImages: dict<unknown> => LightboxTypes.openLightbox = "%identity"
external withId: dict<unknown> => LightboxTypes.lightbox = "%identity"

type props = {children: React.element}

let \"Provider" = React.component(({children}: props) => {
  let (activeLightbox, setActiveLightbox) = Bindings.ReactState.NullUpdate.useState(Null.null)
  let isOpen = Bindings.Reanimated.useSharedValue(false)
  let {disableScope, enableScope} = useHotkeysContext()
  React.useEffect3(() => {
    if Bindings.JsValue.isTruthy(activeLightbox) {
      disableScope("global")
    } else {
      enableScope("global")
    }
    None
  }, (activeLightbox, disableScope, enableScope))
  let openLightbox = useNonReactiveCallback((lightbox: LightboxTypes.openLightbox) => {
    let lightbox = switch Bindings.JsArray.getOptional(lightbox.images, lightbox.index) {
    | Some(image) =>
      let thumbRef = image.thumbRef
      if Bindings.JsValue.isTruthy(thumbRef) {
        let thumbRect = MeasureThumb.measureThumb(thumbRef)
        withImages(
          dict{
            ...openView(lightbox),
            "images": Bindings.JsValue.toUnknown(
              lightbox.images->Bindings.JsArray.mapWithIndex(
                (image, i) =>
                  if i == lightbox.index {
                    withRect(
                      dict{...imageView(image), "thumbRect": Bindings.JsValue.toUnknown(thumbRect)},
                    )
                  } else {
                    image
                  },
              ),
            ),
          },
        )
      } else {
        lightbox
      }
    | None => lightbox
    }
    setActiveLightbox(
      Modify(
        previous =>
          if Bindings.JsValue.isTruthy(previous) {
            previous
          } else {
            Null.make(
              withId(
                dict{
                  ...openView(lightbox),
                  "id": Bindings.JsValue.toUnknown(Bindings.Nanoid.nonSecure()),
                },
              ),
            )
          },
      ),
    )
    isOpen->Bindings.Reanimated.set(true)
  })
  let closeLightbox = useNonReactiveCallback(() => {
    let wasActive = Bindings.JsValue.isTruthy(activeLightbox)
    setActiveLightbox(Clear)
    isOpen->Bindings.Reanimated.set(false)
    wasActive
  })
  let state = React.useMemo1(() => {activeLightbox: activeLightbox}, [activeLightbox])
  let methods = React.useMemo2(() => {openLightbox, closeLightbox}, (openLightbox, closeLightbox))
  React.jsx(
    lightboxContext->React.Context.provider,
    {
      value: state,
      children: React.jsx(
        controlContext->React.Context.provider,
        {
          value: methods,
          children: React.jsx(
            isOpenContext->React.Context.provider,
            {
              value: Null.make(isOpen),
              children,
            },
          ),
        },
      ),
    },
  )
})

let make = \"Provider"

let useLightbox = () => React.useContext(lightboxContext)
let useLightboxControls = () => React.useContext(controlContext)
let useLightboxIsOpenSharedValue = () => React.useContext(isOpenContext)
