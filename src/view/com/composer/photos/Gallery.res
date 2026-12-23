module View = Bindings.NativeView
module V = Bindings.JsValue
module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Lingui = Bindings.Lingui
module A = AltTextUi

type image = ImageAltTextDialog.image
type imageSource = {id: string, path: string}
@get external source: image => imageSource = "source"
@get external transformed: image => Nullable.t<imageSource> = "transformed"
@get external alt: image => string = "alt"

@tag("type")
type action =
  | @as("embed_update_image") UpdateImage({image: image})
  | @as("embed_remove_image") RemoveImage({image: image})

type props = {images: array<image>, dispatch: action => unit}
type dimensions = {width: float, height: float}
type layoutEvent = {nativeEvent: {"layout": dimensions}}

@module("react")
external useLayoutState: unit => (option<dimensions>, dimensions => unit) = "useState"

@module("react") external useTagState: unit => (option<float>, float => unit) = "useState"
type mobile = {isMobile: bool}

@module("#/lib/hooks/useWebMediaQueries")
external useWebMediaQueries: unit => mobile = "useWebMediaQueries"

@module("#/env") external isIos: bool = "IS_IOS"
@module("#/env") external isNative: bool = "IS_NATIVE"
@module("react-native") @scope("Platform") external platform: string = "OS"
@module("react-native") @scope("Keyboard") external dismiss: unit => unit = "dismiss"
type viewNode
@module("react-native") external findNodeHandle: viewNode => Nullable.t<float> = "findNodeHandle"
@module("#/state/gallery") external cropImage: image => promise<image> = "cropImage"
@send external thenSync: (promise<image>, image => unit) => promise<unit> = "then"
@get external white: Ui.palette => string = "white"
@module("#/lib/styles") @scope("colors") external whiteColor: string = "white"
@module("#/alf") @scope(("tokens", "borderRadius")) external radiusMd: float = "md"
@module("#/alf") @scope("atoms") external mtSm: Style.t = "mt_sm"
let imageGap = 8.
let styleObject = props => Style.Object(props)

type styles = {
  gallery: Style.t,
  image: Style.t,
  imageControl: Style.t,
  altTextControl: Style.t,
  altTextControlLabel: Style.t,
  altTextHiddenRegion: Style.t,
}

@module("react-native") @scope("StyleSheet") external createStyles: styles => styles = "create"

let styles = createStyles({
  gallery: styleObject(
    dict{
      "flex": V.toUnknown(1.),
      "flexDirection": V.toUnknown("row"),
      "flexWrap": V.toUnknown("wrap"),
      "gap": V.toUnknown(imageGap),
      "marginTop": V.toUnknown(16.),
    },
  ),
  image: styleObject(dict{"borderRadius": V.toUnknown(radiusMd)}),
  imageControl: styleObject(
    dict{
      "width": V.toUnknown(24.),
      "height": V.toUnknown(24.),
      "borderRadius": V.toUnknown(radiusMd),
      "backgroundColor": V.toUnknown("rgba(0, 0, 0, 0.75)"),
      "alignItems": V.toUnknown("center"),
      "justifyContent": V.toUnknown("center"),
    },
  ),
  altTextControl: styleObject(
    dict{
      "position": V.toUnknown("absolute"),
      "zIndex": V.toUnknown(1.),
      "borderRadius": V.toUnknown(6.),
      "backgroundColor": V.toUnknown("rgba(0, 0, 0, 0.75)"),
      "paddingHorizontal": V.toUnknown(8.),
      "paddingVertical": V.toUnknown(3.),
      "flexDirection": V.toUnknown("row"),
      "alignItems": V.toUnknown("center"),
      "gap": V.toUnknown(4.),
    },
  ),
  altTextControlLabel: styleObject(
    dict{
      "color": V.toUnknown("white"),
      "fontSize": V.toUnknown(12.),
      "fontWeight": V.toUnknown("600"),
      "letterSpacing": V.toUnknown(1.),
    },
  ),
  altTextHiddenRegion: styleObject(
    dict{
      "position": V.toUnknown("absolute"),
      "left": V.toUnknown(4.),
      "right": V.toUnknown(4.),
      "bottom": V.toUnknown(4.),
      "top": V.toUnknown(30.),
      "zIndex": V.toUnknown(1.),
    },
  ),
})

module LayoutView = {
  type props = {onLayout: layoutEvent => unit, children: React.element}
  @module("react-native") external make: React.component<props> = "View"
}

module GalleryView = {
  type props = {testID: string, style: Style.t, children: React.element}
  @module("react-native") external make: React.component<props> = "View"
}

module ItemView = {
  type props = {
    ref: Nullable.t<viewNode> => unit,
    collapsable: bool,
    style: Style.t,
    renderToHardwareTextureAndroid: bool,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

module Touchable = {
  type props = {
    testID?: string,
    accessibilityRole: [#button],
    accessibilityLabel: string,
    accessibilityHint: string,
    onPress: unit => unit,
    style: Style.t,
    children?: React.element,
  }

  @module("react-native") external make: React.component<props> = "TouchableOpacity"
}

module AccessibleText = {
  type props = {style: Style.t, accessible: bool, children: React.element}
  @module("#/components/Typography") external make: React.component<props> = "Text"
}

module Image = {
  type source = {uri: string}

  type props = {
    testID: string,
    style: Style.t,
    source: source,
    accessible: bool,
    accessibilityIgnoresInvertColors: bool,
    enforceEarlyResizing: bool,
    cachePolicy: [#none],
    autoplay: bool,
    contentFit: [#cover],
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

module MediaInsetBorder = {
  @module("#/components/MediaInsetBorder")
  external make: React.component<dict<unknown>> = "MediaInsetBorder"
}

let smallIcon = (icon, width, color) =>
  React.jsx(
    icon,
    dict{"width": V.toUnknown(width), "style": V.toUnknown(dict{"color": V.toUnknown(color)})},
  )

module Item = {
  @react.component
  let make = (
    ~image,
    ~altTextControlStyle,
    ~imageControlsStyle,
    ~imageStyle,
    ~onChange,
    ~onRemove,
  ) => {
    let l = Lingui.useLingui().translate
    let t = Ui.useTheme()
    let ax = PostUi.useAnalytics()
    let altTextControl = BadgeUi.useDialogControl()
    let editControl = BadgeUi.useDialogControl()
    let (altBtnViewTag, setAltBtnViewTag) = useTagState()
    let altBtnRef = node => {
      // iOS fluid transition needs the actual native source view's tag.
      switch node {
      | Nullable.Value(node) if isIos && V.isTruthy(node) =>
        switch findNodeHandle(node) {
        | Nullable.Value(tag) => setAltBtnViewTag(tag)
        | _ => ()
        }
      | _ => ()
      }
    }
    let onImageEdit = () => {
      ax->PostUi.metric("composer:image:edit", dict{"platform": V.toUnknown(platform)})
      if isNative {
        cropImage(image)->thenSync(next => onChange(next))->ignore
      } else {
        editControl->BadgeUi.openDialog
      }
    }
    let onAltTextEdit = () => {
      dismiss()
      altTextControl->BadgeUi.openDialog
    }
    <ItemView ref=altBtnRef collapsable=false style=imageStyle renderToHardwareTextureAndroid=true>
      <Touchable
        testID="altTextButton"
        accessibilityRole=#button
        accessibilityLabel={l(Lingui.msg({message: "Add alt text"}))}
        accessibilityHint=""
        onPress=onAltTextEdit
        style={Style.Array([styles.altTextControl, altTextControlStyle])}
      >
        {image->alt->String.length != 0
          ? smallIcon(SvgIconCheck.\"Check_Stroke2_Corner0_Rounded", 10., t.palette->white)
          : smallIcon(SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded", 10., t.palette->white)}
        <AccessibleText style={styles.altTextControlLabel} accessible=false>
          {Lingui.trans(Lingui.msg({message: "ALT"}))}
        </AccessibleText>
      </Touchable>
      <View style=imageControlsStyle>
        <Touchable
          testID="editPhotoButton"
          accessibilityRole=#button
          accessibilityLabel={l(Lingui.msg({message: "Edit image"}))}
          accessibilityHint=""
          onPress=onImageEdit
          style={styles.imageControl}
        >
          {smallIcon(SvgIconPencil.\"Pencil_Stroke2_Corner0_Rounded", 12., whiteColor)}
        </Touchable>
        <Touchable
          testID="removePhotoButton"
          accessibilityRole=#button
          accessibilityLabel={l(Lingui.msg({message: "Remove image"}))}
          accessibilityHint=""
          onPress=onRemove
          style={styles.imageControl}
        >
          {smallIcon(SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded", 16., whiteColor)}
        </Touchable>
      </View>
      <Touchable
        accessibilityRole=#button
        accessibilityLabel={l(Lingui.msg({message: "Add alt text"}))}
        accessibilityHint=""
        onPress=onAltTextEdit
        style={styles.altTextHiddenRegion}
      />
      <Image
        testID="selectedPhotoImage"
        style={Style.Array([styles.image, imageStyle])}
        source={{
          uri: (
            switch image->transformed {
            | Nullable.Value(source) => source
            | _ => image->source
            }
          ).path,
        }}
        accessible=true
        accessibilityIgnoresInvertColors=true
        enforceEarlyResizing=true
        cachePolicy=#none
        autoplay=false
        contentFit=#cover
      />
      {React.jsx(MediaInsetBorder.make, dict{})}
      {React.jsx(
        ImageAltTextDialog.\"ImageAltTextDialog",
        {control: altTextControl, image, onChange, sourceViewTag: ?altBtnViewTag},
      )}
      {React.jsx(EditImageDialog.\"EditImageDialog", {control: editControl, image, onChange})}
    </ItemView>
  }
}

type layoutStyles = {altTextControlStyle: Style.t, imageControlsStyle: Style.t, imageStyle: Style.t}

let layoutStyles = (count, containerInfo, isMobile) => {
  let columns = Math.min(Int.toFloat(count), 4.)
  let side = count == 1 ? 250. : (containerInfo.width -. imageGap *. (columns -. 1.)) /. columns
  let overflow = isMobile && count > 2
  let altTextControlStyle = overflow
    ? styleObject(dict{"left": V.toUnknown(4.), "bottom": V.toUnknown(4.)})
    : !isMobile && count < 3
    ? styleObject(dict{"left": V.toUnknown(8.), "top": V.toUnknown(8.)})
    : styleObject(dict{"left": V.toUnknown(4.), "top": V.toUnknown(4.)})
  let offset = overflow ? 4. : !isMobile && count < 3 ? 8. : 4.
  {
    altTextControlStyle,
    imageControlsStyle: styleObject(
      dict{
        "display": V.toUnknown("flex"),
        "flexDirection": V.toUnknown("row"),
        "position": V.toUnknown("absolute"),
        "top": V.toUnknown(offset),
        "right": V.toUnknown(offset),
        "gap": V.toUnknown(offset),
        "zIndex": V.toUnknown(1.),
      },
    ),
    imageStyle: styleObject(dict{"height": V.toUnknown(side), "width": V.toUnknown(side)}),
  }
}

module Inner = {
  @react.component
  let make = (~images: array<image>, ~containerInfo, ~dispatch) => {
    let {isMobile} = useWebMediaQueries()
    let {altTextControlStyle, imageControlsStyle, imageStyle} = React.useMemo3(
      () => layoutStyles(images->Array.length, containerInfo, isMobile),
      (images->Array.length, containerInfo, isMobile),
    )
    images->Array.length != 0
      ? <>
          <GalleryView testID="selectedPhotosView" style={styles.gallery}>
            {images
            ->Array.map(image =>
              <Item
                key={(image->source).id}
                image
                altTextControlStyle
                imageControlsStyle
                imageStyle
                onChange={next => dispatch(UpdateImage({image: next}))}
                onRemove={() => dispatch(RemoveImage({image: image}))}
              />
            )
            ->React.array}
          </GalleryView>
          {images->Array.some(image => !V.isTruthy(image->alt))
            ? <A.Admonition kind=#info style={Style.Array([mtSm])}>
                {Lingui.trans(
                  Lingui.msg({
                    message: "Alt text describes images for blind and low-vision users, and helps give context to everyone.",
                  }),
                )}
              </A.Admonition>
            : React.null}
        </>
      : React.null
  }
}

let \"Gallery" = (props: props) => {
  let (containerInfo, setContainerInfo) = useLayoutState()
  let onLayout = evt => {
    let {width, height} = evt.nativeEvent["layout"]
    setContainerInfo({width, height})
  }
  <LayoutView onLayout>
    {switch containerInfo {
    | Some(containerInfo) => <Inner images={props.images} dispatch={props.dispatch} containerInfo />
    | None => React.null
    }}
  </LayoutView>
}

let \"Gallery" = React.memo(React.component(\"Gallery"))
