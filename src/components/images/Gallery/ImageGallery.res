module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Lingui = Bindings.Lingui
module Animated = Bindings.Reanimated

type viewContext = [#ThreadHighlighted | #Feed | #ChatMessage]

type props = {
  images: array<Post.viewImage>,
  onPress?: LightboxTypes.imagePress,
  onPressIn?: int => unit,
  viewContext: option<viewContext>,
  isWithinQuote: option<bool>,
  metricsPostContext: option<LightboxTypes.postContext>,
}

@get @return(nullable) external onPressValue: props => option<LightboxTypes.imagePress> = "onPress"
@get @return(nullable) external onPressInValue: props => option<int => unit> = "onPressIn"
type a11y = {screenReaderEnabled: bool}
@module("#/state/a11y") external useA11y: unit => a11y = "useA11y"

@module("#/state/preferences/large-alt-badge")
external useLargeAltBadgeEnabled: unit => bool = "useLargeAltBadgeEnabled"

@module("#/lib/hooks/useNonReactiveCallback")
external useNonReactiveCallback: 'fn => 'fn = "useNonReactiveCallback"

type galleryRef

@get @return(nullable)
external metricsPostContextValue: props => option<LightboxTypes.postContext> = "metricsPostContext"

@send external scrollIntoView: (galleryRef, int) => unit = "scrollIntoView"

type focusProps = {
  focusRef: Bindings.ReactRef.callback<unknown>,
  tabIndex: option<int>,
  onFocus: unit => unit,
}

module Root = {
  type props = {
    ref: React.ref<Nullable.t<galleryRef>>,
    label: string,
    onIndexChange: (int, int) => unit,
    children: array<React.element>,
  }

  @module("#/components/Gallery") external make: React.component<props> = "Root"
}

module Item = {
  type props = {label: string, children: focusProps => React.element}
  @module("#/components/Gallery") external make: React.component<props> = "Item"
}

type bleedProps = {children: React.element}
@module("#/components/Gallery") external bleed: React.component<bleedProps> = "Bleed"
let \"GalleryBleed" = bleed
type bleedContext = {bleedRef: React.ref<Null.t<Bindings.NativeView.node>>}
type useGalleryBleedFn = unit => bleedContext

@module("#/components/Gallery")
external primitiveUseGalleryBleed: useGalleryBleedFn = "useGalleryBleed"

let useGalleryBleed = primitiveUseGalleryBleed
let \"MIN_ASPECT_RATIO" = GallerySizing.\"MIN_ASPECT_RATIO"
let \"MAX_ASPECT_RATIO" = GallerySizing.\"MAX_ASPECT_RATIO"

let pruneMap = (map, images) => {
  for index of map->Map.keys->IteratorObject.asIterable {
    if index >= images->Array.length {
      map->Map.delete(index)->ignore
    }
  }
}

let \"Gallery" = React.component((props: props) => {
  let images = props.images
  let onPress = onPressValue(props)
  let onPressIn = onPressInValue(props)
  let viewContext = props.viewContext
  let isWithinQuote = props.isWithinQuote
  let metricsPostContext = metricsPostContextValue(props)
  let l = Lingui.useLingui().translate
  let ax = PostUi.useAnalytics()
  let {screenReaderEnabled} = useA11y()
  let largeAltBadge = useLargeAltBadgeEnabled()
  let bps = RescriptUi.useBreakpoints()
  let contentHeight = GallerySizing.getContentHeight({
    isWithinChat: viewContext === Some(#ChatMessage),
    isWithinQuote,
    gtPhone: bps.gtPhone,
    gtMobile: bps.gtMobile,
  })

  let galleryRef = React.useRef(Nullable.null)
  let containerRefsRef: React.ref<Map.t<int, Animated.animatedRef>> = React.useRef(Map.make())
  let thumbDimsRef: React.ref<Map.t<int, MediaUtil.dimensions>> = React.useRef(Map.make())

  // One event per flick; the callback reads the latest context at call time.
  let emitSwipeMetric = useNonReactiveCallback((fromIndex, toIndex) =>
    switch metricsPostContext {
    | Some(context) if JsValue.isTruthy(context) =>
      ax->PostUi.metric(
        "post:photoEmbed:carouselSwipe",
        dict{
          "fromImage": JsValue.toUnknown(Int.toFloat(fromIndex) + 1.),
          "toImage": JsValue.toUnknown(Int.toFloat(toIndex) + 1.),
          "totalImages": JsValue.toUnknown(images->Array.length),
          "postUri": JsValue.toUnknown(context.postUri),
          "postAuthorDid": JsValue.toUnknown(context.postAuthorDid),
          "feedDescriptor": JsValue.toUnknown(context.feedDescriptor),
        },
      )
    | _ => ()
    }
  )
  let debouncedSwipeMetric = React.useMemo1(
    () => Bindings.Debounce.indexPair(emitSwipeMetric, 200),
    [emitSwipeMetric],
  )
  let postUri = metricsPostContext->Option.map(context => context.postUri)
  let postAuthorDid = metricsPostContext->Option.map(context => context.postAuthorDid)
  let feedDescriptor = metricsPostContext->Option.flatMap(context => context.feedDescriptor)
  let imagesSignature = images->Bindings.JsArray.map(image => image.thumb)->Array.join("\n")
  React.useEffect5(
    () => Some(() => Bindings.Debounce.cancelIndexPair(debouncedSwipeMetric)),
    (debouncedSwipeMetric, postUri, postAuthorDid, feedDescriptor, imagesSignature),
  )

  // The lightbox holds onto the callback while the carousel's layout can change.
  let scrollIntoView = useNonReactiveCallback(index =>
    switch galleryRef.current->Nullable.toOption {
    | Some(ref) => scrollIntoView(ref, index)
    | _ => ()
    }
  )
  let registerContainerRef = useNonReactiveCallback((index, ref, registered) => {
    if registered {
      containerRefsRef.current->Map.set(index, ref)
    } else if containerRefsRef.current->Map.get(index) === Some(ref) {
      containerRefsRef.current->Map.delete(index)->ignore
    }
  })
  let setThumbDims = useNonReactiveCallback((index, dims) =>
    switch dims {
    | Null.Value(dims) if JsValue.isTruthy(dims) => thumbDimsRef.current->Map.set(index, dims)
    | _ => thumbDimsRef.current->Map.delete(index)->ignore
    }
  )
  React.useEffect1(() => {
    let refs = containerRefsRef.current
    let dims = thumbDimsRef.current
    pruneMap(refs, images)
    pruneMap(dims, images)
    None
  }, [images->Array.length])

  if screenReaderEnabled {
    <Bindings.NativeView.Styled style={Style.Array([RescriptUi.relative, RescriptUi.gapSm])}>
      {React.array(
        images->Bindings.JsArray.mapWithIndex((image, index) =>
          <AutoSizedImage
            key={image.thumb ++ JsValue.toString(index)}
            crop={viewContext === Some(#ThreadHighlighted)
              ? #none
              : JsValue.isTruthy(isWithinQuote)
              ? #square
              : #constrained}
            image
            onPress={(containerRef, dims) =>
              onPress->Option.forEach(
                callback =>
                  LightboxTypes.withoutScroll(callback)(
                    index,
                    [Nullable.make(containerRef)],
                    [dims],
                  ),
              )}
            onPressIn={() => onPressIn->Option.forEach(callback => callback(index))}
          />
        ),
      )}
    </Bindings.NativeView.Styled>
  } else {
    React.jsx(
      Root.make,
      {
        ref: galleryRef,
        label: l(
          Lingui.msgTag`Image gallery, ${Lingui.Number(Int.toFloat(images->Array.length))} images`,
        ),
        onIndexChange: (index, previousIndex) => debouncedSwipeMetric(previousIndex, index),
        children: images->Bindings.JsArray.mapWithIndex((image, index) => {
          let openLightboxAtIndex = switch onPress {
          | Some(callback) if JsValue.isTruthy(callback) =>
            Some(
              () => {
                let refs = []
                let dims = []
                let i = ref(0)
                while i.contents < images->Array.length {
                  refs->Array.push(
                    containerRefsRef.current->Map.get(i.contents)->Nullable.fromOption,
                  )
                  dims->Array.push(
                    switch thumbDimsRef.current->Map.get(i.contents) {
                    | Some(dims) => Null.make(dims)
                    | None => Null.null
                    },
                  )
                  i := i.contents + 1
                }
                callback(index, refs, dims, Some(scrollIntoView))
              },
            )
          | _ => None
          }
          React.jsxKeyed(
            Item.make,
            {
              label: JsValue.isTruthy(image.alt)
                ? image.alt
                : l(
                    Lingui.msgTag`Image ${Lingui.Number(
                      Int.toFloat(index) + 1.,
                    )} of ${Lingui.Number(Int.toFloat(images->Array.length))}`,
                  ),
              children: ({focusRef, tabIndex, onFocus}) =>
                <ImageGalleryCell
                  largeAltBadge
                  image
                  contentHeight
                  index
                  imageCount={images->Array.length}
                  focusRef
                  tabIndex
                  onFocus
                  onContainerRef=registerContainerRef
                  onThumbDims=setThumbDims
                  onPress=openLightboxAtIndex
                  onPressIn={switch onPressIn {
                  | Some(callback) if JsValue.isTruthy(callback) => Some(() => callback(index))
                  | _ => None
                  }}
                  onPreviewPress=openLightboxAtIndex
                />,
            },
            ~key={image.thumb ++ JsValue.toString(index)},
            (),
          )
        }),
      },
    )
  }
})

let make = \"Gallery"
