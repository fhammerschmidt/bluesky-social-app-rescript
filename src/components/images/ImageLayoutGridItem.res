module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Lingui = Bindings.Lingui
module Animated = Bindings.Reanimated
module View = Bindings.NativeView

type dimensions = MediaUtil.dimensions
type animatedRef = Animated.animatedRef
type press = (int, array<animatedRef>, array<Null.t<dimensions>>) => unit

type props = {
  images: array<Post.viewImage>,
  index: int,
  onPress?: press,
  onLongPress?: int => unit,
  onPressIn?: int => unit,
  imageStyle?: Style.t,
  insetBorderStyle?: Style.t,
  containerRefs: array<animatedRef>,
  thumbDimsRef: React.ref<array<Null.t<dimensions>>>,
}

@get external imageStyleValue: props => Style.t = "imageStyle"
@get external insetStyleValue: props => Style.t = "insetBorderStyle"

@module("#/state/preferences/large-alt-badge")
external useLargeAltBadgeEnabled: unit => bool = "useLargeAltBadgeEnabled"

// The original always supplies the raw style property, including undefined.
module InsetBorder = {
  type props = {style: Style.t}

  @module("#/components/MediaInsetBorder")
  external make: React.component<props> = "MediaInsetBorder"
}

let \"GalleryItem" = React.component((props: props) => {
  let images = props.images
  let index = props.index
  let imageStyle = imageStyleValue(props)
  let onPress = props.onPress
  let onPressIn = props.onPressIn
  let onLongPress = props.onLongPress
  let insetBorderStyle = insetStyleValue(props)
  let containerRefs = props.containerRefs
  let thumbDimsRef = props.thumbDimsRef
  let theme = RescriptUi.useTheme()
  let translate = Lingui.useLingui().translate
  let largeAltBadge = useLargeAltBadgeEnabled()
  let image = images->Array.getUnsafe(index)
  let hasAlt = JsValue.isTruthy(image.alt)
  let aspect = Post.aspectRatioIfPositiveHeight(image)
  // The press and peek-commit handlers open the same image, using a fresh
  // native slice of the current thumbnail dimensions.
  let openLightboxAtIndex = switch onPress {
  | Some(callback) if JsValue.isTruthy(callback) =>
    Some(() => callback(index, containerRefs, Bindings.JsArray.sliceAll(thumbDimsRef.current)))
  | _ => None
  }
  <Animated.StyledRefView
    style={RescriptUi.flex1} ref={containerRefs->Array.getUnsafe(index)} collapsable=false
  >
    <ImageContextMenu
      fullsizeUri={image.fullsize}
      thumbUri={image.thumb}
      aspectRatio=aspect
      borderRadius={RescriptUi.borderRadiusMd}
      onPreviewPress=openLightboxAtIndex
      style={RescriptUi.flex1}
    >
      <Bindings.NativePressable.StaticImage
        onPress=openLightboxAtIndex
        onPressIn={switch onPressIn {
        | Some(callback) if JsValue.isTruthy(callback) => Some(() => callback(index))
        | _ => None
        }}
        onLongPress={switch onLongPress {
        | Some(callback) if JsValue.isTruthy(callback) => Some(() => callback(index))
        | _ => None
        }}
        android_ripple={{
          color: RescriptUi.alpha(RescriptUi.backgroundColor(theme.atoms.bg), 0.2),
          foreground: true,
        }}
        style={Style.Array([
          RescriptUi.flex1,
          RescriptUi.overflowHidden,
          Style.Object(theme.atoms.bg_contrast_25),
          imageStyle,
        ])}
        accessibilityRole=#button
        accessibilityLabel={JsValue.isTruthy(image.alt)
          ? image.alt
          : translate(Lingui.msg({message: "Image"}))}
        accessibilityHint=""
      >
        <Bindings.ExpoImage.GridImage
          source={{uri: image.thumb}}
          style={Style.Array([RescriptUi.flex1])}
          accessible=true
          accessibilityLabel={image.alt}
          accessibilityHint=""
          accessibilityIgnoresInvertColors=true
          onLoad={event => {
            let dims: dimensions = {width: event.source.width, height: event.source.height}
            thumbDimsRef.current->Array.setUnsafe(index, Null.make(dims))
          }}
          loading=#lazy
          useAppleWebpCodec=true
        />
        <InsetBorder style=insetBorderStyle />
      </Bindings.NativePressable.StaticImage>
    </ImageContextMenu>
    {hasAlt
      ? <View.AccessibilityView
          accessible=false
          style={Style.Array([
            RescriptUi.absolute,
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
            RescriptUi.roundedSm,
            RescriptUi.pXs,
            Style.Object(theme.atoms.bg_contrast_25),
            Style.Object(
              dict{
                "bottom": JsValue.toUnknown(RescriptUi.padding(RescriptUi.pXs)),
                "right": JsValue.toUnknown(RescriptUi.padding(RescriptUi.pXs)),
                "opacity": JsValue.toUnknown(0.8),
              },
            ),
            largeAltBadge
              ? Style.Array([Style.Object(dict{"padding": JsValue.toUnknown(6)})])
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
        </View.AccessibilityView>
      : React.null}
  </Animated.StyledRefView>
})

let make = \"GalleryItem"
