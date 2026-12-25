module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module View = Bindings.NativeView.Styled

type corner = [#topLeft | #topRight | #bottomLeft | #bottomRight]

let noCorners = (corners: array<corner>) => {
  let styles = []
  if corners->Array.includes(#topLeft) {
    styles->Array.push(Style.Object(dict{"borderTopLeftRadius": JsValue.toUnknown(0)}))
  }
  if corners->Array.includes(#topRight) {
    styles->Array.push(Style.Object(dict{"borderTopRightRadius": JsValue.toUnknown(0)}))
  }
  if corners->Array.includes(#bottomLeft) {
    styles->Array.push(Style.Object(dict{"borderBottomLeftRadius": JsValue.toUnknown(0)}))
  }
  if corners->Array.includes(#bottomRight) {
    styles->Array.push(Style.Object(dict{"borderBottomRightRadius": JsValue.toUnknown(0)}))
  }
  Style.Array(styles)
}

// The layout passes open props through to the image cell. Retain the native
// own-enumerable spread (including symbols), rather than narrowing the object.
type props = dict<unknown>
@get external imagesValue: props => array<Post.viewImage> = "images"
@get external gapValue: props => Style.t = "gap"

@module("./ImageLayoutGridItem.res.js")
external rawGalleryItem: React.component<props> = "GalleryItem"

let galleryItem = (props, index, corners, containerRefs, thumbDimsRef) =>
  React.jsx(
    rawGalleryItem,
    dict{
      ...props,
      "index": JsValue.toUnknown(index),
      "insetBorderStyle": JsValue.toUnknown(noCorners(corners)),
      "containerRefs": JsValue.toUnknown(containerRefs),
      "thumbDimsRef": JsValue.toUnknown(thumbDimsRef),
    },
  )

let \"ImageLayoutGridInner" = React.component((props: props) => {
  let gap = gapValue(props)
  let count = imagesValue(props)->Array.length
  let containerRef1 = Bindings.Reanimated.useViewAnimatedRef()
  let containerRef2 = Bindings.Reanimated.useViewAnimatedRef()
  let containerRef3 = Bindings.Reanimated.useViewAnimatedRef()
  let containerRef4 = Bindings.Reanimated.useViewAnimatedRef()
  let thumbDimsRef: React.ref<array<Null.t<MediaUtil.dimensions>>> = React.useRef([])

  switch count {
  | 2 =>
    let containerRefs = [containerRef1, containerRef2]
    <View style={Style.Array([RescriptUi.flex1, RescriptUi.flexRow, gap])}>
      <View style={Style.Array([RescriptUi.flex1, RescriptUi.aspectSquare])}>
        {galleryItem(props, 0, [#topRight, #bottomRight], containerRefs, thumbDimsRef)}
      </View>
      <View style={Style.Array([RescriptUi.flex1, RescriptUi.aspectSquare])}>
        {galleryItem(props, 1, [#topLeft, #bottomLeft], containerRefs, thumbDimsRef)}
      </View>
    </View>
  | 3 =>
    let containerRefs = [containerRef1, containerRef2, containerRef3]
    <View style={Style.Array([RescriptUi.flex1, RescriptUi.flexRow, gap])}>
      <View style={Style.Array([RescriptUi.flex1, RescriptUi.aspectSquare])}>
        {galleryItem(props, 0, [#topRight, #bottomRight], containerRefs, thumbDimsRef)}
      </View>
      <View style={Style.Array([RescriptUi.flex1, RescriptUi.aspectSquare, gap])}>
        <View style={Style.Array([RescriptUi.flex1])}>
          {galleryItem(
            props,
            1,
            [#topLeft, #bottomLeft, #bottomRight],
            containerRefs,
            thumbDimsRef,
          )}
        </View>
        <View style={Style.Array([RescriptUi.flex1])}>
          {galleryItem(props, 2, [#topLeft, #bottomLeft, #topRight], containerRefs, thumbDimsRef)}
        </View>
      </View>
    </View>
  | 4 =>
    let containerRefs = [containerRef1, containerRef2, containerRef3, containerRef4]
    <>
      <View style={Style.Array([RescriptUi.flexRow, gap])}>
        <View
          style={Style.Array([
            RescriptUi.flex1,
            Style.Object(dict{"aspectRatio": JsValue.toUnknown(1.5)}),
          ])}
        >
          {galleryItem(
            props,
            0,
            [#bottomLeft, #topRight, #bottomRight],
            containerRefs,
            thumbDimsRef,
          )}
        </View>
        <View
          style={Style.Array([
            RescriptUi.flex1,
            Style.Object(dict{"aspectRatio": JsValue.toUnknown(1.5)}),
          ])}
        >
          {galleryItem(
            props,
            1,
            [#topLeft, #bottomLeft, #bottomRight],
            containerRefs,
            thumbDimsRef,
          )}
        </View>
      </View>
      <View style={Style.Array([RescriptUi.flexRow, gap])}>
        <View
          style={Style.Array([
            RescriptUi.flex1,
            Style.Object(dict{"aspectRatio": JsValue.toUnknown(1.5)}),
          ])}
        >
          {galleryItem(props, 2, [#topLeft, #topRight, #bottomRight], containerRefs, thumbDimsRef)}
        </View>
        <View
          style={Style.Array([
            RescriptUi.flex1,
            Style.Object(dict{"aspectRatio": JsValue.toUnknown(1.5)}),
          ])}
        >
          {galleryItem(props, 3, [#topLeft, #bottomLeft, #topRight], containerRefs, thumbDimsRef)}
        </View>
      </View>
    </>
  | _ => React.null
  }
})

type outerProps = {
  images: array<Post.viewImage>,
  onPress?: ImageLayoutGridItem.press,
  onLongPress?: int => unit,
  onPressIn?: int => unit,
  style?: Style.t,
  viewContext: option<[#ThreadHighlighted | #Feed | #ChatMessage]>,
  isWithinQuote: option<bool>,
}

@get external styleValue: outerProps => Style.t = "style"

let \"ImageLayoutGrid" = React.component((props: outerProps) => {
  let style = styleValue(props)
  let isWithinQuote = props.isWithinQuote
  let rest = Bindings.JsObject.omitOwnEnumerable(props, ["style", "isWithinQuote"])
  let {gtMobile} = RescriptUi.useBreakpoints()
  let gap =
    isWithinQuote->Option.getOr(false)
      ? (gtMobile ? RescriptUi.gapXs : RescriptUi.gap2xs)
      : RescriptUi.gapXs
  <View style>
    <View style={Style.Array([gap, RescriptUi.roundedMd, RescriptUi.overflowHidden])}>
      {React.jsx(
        \"ImageLayoutGridInner",
        dict{
          ...rest,
          "gap": JsValue.toUnknown(gap),
          "isWithinQuote": JsValue.toUnknown(isWithinQuote),
        },
      )}
    </View>
  </View>
})

let make = \"ImageLayoutGrid"
