module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Lingui = Bindings.Lingui
module View = Bindings.NativeView.AccessibilityView
module Animated = Bindings.Reanimated

type props = {
  contentHeight: float,
  image: Post.viewImage,
  index: int,
  imageCount: int,
  focusRef: Bindings.ReactRef.callback<unknown>,
  tabIndex: option<int>,
  onFocus: unit => unit,
  largeAltBadge: bool,
  onContainerRef: (int, Animated.animatedRef, bool) => unit,
  onThumbDims: (int, Null.t<MediaUtil.dimensions>) => unit,
  onPress: option<unit => unit>,
  onPressIn: option<unit => unit>,
  onPreviewPress: option<unit => unit>,
}

module InsetBorder = {
  type props = {style: Style.t}

  @module("#/components/MediaInsetBorder")
  external make: React.component<props> = "MediaInsetBorder"
}

// Retain the original component name so the production React Compiler
// recognizes the lowered render function without a forced memo directive.
let \"GalleryImage" = React.component((
  {
    contentHeight: height,
    image,
    index,
    imageCount,
    focusRef,
    tabIndex,
    onFocus,
    largeAltBadge,
    onContainerRef,
    onThumbDims,
    onPress,
    onPressIn,
    onPreviewPress,
  }: props,
) => {
  let theme = RescriptUi.useTheme()
  let l = Lingui.useLingui().translate
  let (focused, setFocused) = Bindings.ReactState.useBoolState(false)
  let containerRef = Animated.useViewAnimatedRef()
  let (aspectRatio, setAspectRatio) = Bindings.ReactState.useLazyOptionalFloatState(() =>
    GallerySizing.getAspectRatio(image.aspectRatio)
  )
  let dims = GallerySizing.computeDims({height, aspectRatio: Nullable.fromOption(aspectRatio)})
  let hasAlt = JsValue.isTruthy(image.alt)
  React.useEffect4(() => {
    onContainerRef(index, containerRef, true)
    Some(
      () => {
        onContainerRef(index, containerRef, false)
        onThumbDims(index, Null.null)
      },
    )
  }, (index, containerRef, onContainerRef, onThumbDims))
  <Animated.UnstyledRefView ref=containerRef collapsable=false>
    <ImageContextMenu
      fullsizeUri={image.fullsize}
      thumbUri={image.thumb}
      aspectRatio
      borderRadius={RescriptUi.borderRadiusMd}
      onPreviewPress
    >
      <Bindings.NativePressable.FocusableImage
        ref=focusRef
        tabIndex
        onPress
        onPressIn
        onFocus={() => {
          onFocus()
          setFocused(true)
        }}
        onBlur={() => setFocused(false)}
        accessibilityRole=#button
        accessibilityLabel={JsValue.isTruthy(image.alt)
          ? image.alt
          : l(Lingui.msgTag`Image ${Lingui.Number(Int.toFloat(index) + 1.)}`)}
        accessibilityHint={l(Lingui.msg({message: "Opens full image"}))}
        android_ripple={{
          color: RescriptUi.alpha(RescriptUi.backgroundColor(theme.atoms.bg), 0.2),
          foreground: true,
        }}
        style={({pressed}) => Style.Array([
          RescriptUi.roundedMd,
          RescriptUi.overflowHidden,
          Style.Object(theme.atoms.bg_contrast_25),
          RescriptUi.web(
            Style.Array([
              Style.Object(
                dict{
                  "cursor": JsValue.toUnknown("inherit"),
                  "outline": JsValue.toUnknown(0),
                  "border": JsValue.toUnknown(0),
                },
              ),
              RescriptUi.transitionTransform,
              Style.Object(dict{"transitionDuration": JsValue.toUnknown("200ms")}),
              pressed
                ? Style.Object(dict{"transform": JsValue.toUnknown([dict{"scale": 0.99}])})
                : Style.False,
            ]),
          ),
        ])}
      >
        <Bindings.ExpoImage.CarouselImage
          source={{uri: image.thumb}}
          contentFit=#cover
          accessible=true
          accessibilityLabel={image.alt}
          accessibilityHint=""
          accessibilityIgnoresInvertColors=true
          loading={index == 0 ? #eager : #lazy}
          style={Style.Array([
            Style.Object(
              dict{
                "width": JsValue.toUnknown(dims.width),
                "height": JsValue.toUnknown(dims.height),
                "aspectRatio": JsValue.toUnknown(dims.aspectRatio),
              },
            ),
          ])}
          onLoad={event => {
            if aspectRatio == None {
              let ar = GallerySizing.getAspectRatio(Nullable.make(event.source :> Post.aspectRatio))
              switch ar {
              | Some(_) => setAspectRatio(ar)
              | None => ()
              }
            }
            onThumbDims(
              index,
              Null.make({MediaUtil.width: event.source.width, height: event.source.height}),
            )
          }}
          useAppleWebpCodec=true
        />
        {imageCount > 1
          ? <View
              accessible=false
              pointerEvents=#none
              style={Style.Array([
                RescriptUi.absolute,
                RescriptUi.justifyCenter,
                RescriptUi.roundedSm,
                RescriptUi.pXs,
                Style.Object(theme.atoms.bg_contrast_25),
                Style.Object(
                  dict{
                    "top": JsValue.toUnknown(RescriptUi.padding(RescriptUi.pXs)),
                    "right": JsValue.toUnknown(RescriptUi.padding(RescriptUi.pXs)),
                    "opacity": JsValue.toUnknown(0.8),
                  },
                ),
                largeAltBadge ? Style.Object(dict{"padding": JsValue.toUnknown(6)}) : Style.False,
              ])}
            >
              <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.fontBold,
                  largeAltBadge
                    ? RescriptUi.textXs
                    : Style.Object(dict{"fontSize": JsValue.toUnknown(8)}),
                ])}
              >
                {Lingui.trans(
                  Lingui.msg({
                    message: Lingui.macroTemplate`${Lingui.Number(
                      Int.toFloat(index) + 1.,
                    )}/${Lingui.Number(Int.toFloat(imageCount))}`,
                    context: "gallery-badge-image-position-numbers",
                    comment: "Badge showing the current image position out of the total number of images in a gallery.",
                  }),
                )}
              </RescriptUi.Text>
            </View>
          : React.null}
        {hasAlt || dims.isCropped
          ? <View
              accessible=false
              style={Style.Array([
                RescriptUi.absolute,
                RescriptUi.flexRow,
                Style.Object(
                  dict{
                    "bottom": JsValue.toUnknown(RescriptUi.padding(RescriptUi.pXs)),
                    "right": JsValue.toUnknown(RescriptUi.padding(RescriptUi.pXs)),
                    "gap": JsValue.toUnknown(3),
                  },
                ),
                largeAltBadge ? Style.Object(dict{"gap": JsValue.toUnknown(4)}) : Style.False,
              ])}
            >
              {dims.isCropped
                ? <View
                    accessible=false
                    style={Style.Array([
                      RescriptUi.roundedSm,
                      RescriptUi.pXs,
                      Style.Object(theme.atoms.bg_contrast_25),
                      Style.Object(dict{"opacity": JsValue.toUnknown(0.8)}),
                      largeAltBadge
                        ? Style.Object(dict{"padding": JsValue.toUnknown(6)})
                        : Style.False,
                    ])}
                  >
                    {React.jsx(
                      SvgIconArrowsDiagonal.\"ArrowsDiagonalOut_Stroke2_Corner0_Rounded",
                      dict{
                        "fill": JsValue.toUnknown(RescriptUi.color(theme.atoms.text_contrast_high)),
                        "width": JsValue.toUnknown(largeAltBadge ? 18 : 12),
                      },
                    )}
                  </View>
                : Bindings.ReactElements.falseNode}
              {hasAlt
                ? <View
                    accessible=false
                    style={Style.Array([
                      RescriptUi.justifyCenter,
                      RescriptUi.roundedSm,
                      RescriptUi.pXs,
                      Style.Object(theme.atoms.bg_contrast_25),
                      Style.Object(dict{"opacity": JsValue.toUnknown(0.8)}),
                      largeAltBadge
                        ? Style.Object(dict{"padding": JsValue.toUnknown(6)})
                        : Style.False,
                    ])}
                  >
                    <RescriptUi.Text
                      style={Style.Array([
                        RescriptUi.fontBold,
                        largeAltBadge
                          ? RescriptUi.textXs
                          : Style.Object(dict{"fontSize": JsValue.toUnknown(8)}),
                      ])}
                    >
                      {Lingui.trans(Lingui.msg({message: "ALT"}))}
                    </RescriptUi.Text>
                  </View>
                : Bindings.ReactElements.falseNode}
            </View>
          : React.null}
        <InsetBorder
          style={focused ? Style.Object(dict{"borderWidth": JsValue.toUnknown(2)}) : Style.False}
        />
      </Bindings.NativePressable.FocusableImage>
    </ImageContextMenu>
  </Animated.UnstyledRefView>
})

let make = \"GalleryImage"
