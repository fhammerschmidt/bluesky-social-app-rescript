module Style = NativeStyle
module Lex = LexiconBindings
@get external quoteRecord: Lex.viewWithMedia => Lex.viewEmbed = "record"

let hasImagesEmbed = embed => {
  let media = switch Lex.asType(Lex.recordWithMediaView, embed) {
  | Nullable.Value(embed) => embed.media
  | _ => embed
  }
  Lex.isType(Lex.imagesView, media) || Lex.isType(Lex.galleryView, media)
}

let getQuoteEmbed = embed =>
  switch Lex.asType(Lex.recordWithMediaView, embed) {
  | Nullable.Value(embed) =>
    Nullable.make(
      JsObject.copyWithOverrides(quoteRecord(embed), {"$type": "app.bsky.embed.record#view"}),
    )
  | _ => Nullable.undefined
  }

let imageGap = 8.0

let styles = NativeApi.StyleSheet.create({
  "image": Style.Object(dict{"borderRadius": JsValue.toUnknown(RescriptUi.borderRadiusMd)}),
  "altTextControl": Style.Object(
    dict{
      "position": JsValue.toUnknown("absolute"),
      "zIndex": JsValue.toUnknown(2.0),
      "left": JsValue.toUnknown(4.0),
      "top": JsValue.toUnknown(4.0),
      "borderRadius": JsValue.toUnknown(6.0),
      "backgroundColor": JsValue.toUnknown("rgba(0, 0, 0, 0.75)"),
      "paddingHorizontal": JsValue.toUnknown(8.0),
      "paddingVertical": JsValue.toUnknown(3.0),
      "flexDirection": JsValue.toUnknown("row"),
      "alignItems": JsValue.toUnknown("center"),
      "gap": JsValue.toUnknown(4.0),
    },
  ),
  "altTextControlLabel": Style.Object(
    dict{
      "color": JsValue.toUnknown("white"),
      "fontSize": JsValue.toUnknown(12.0),
      "fontWeight": JsValue.toUnknown("600"),
      "letterSpacing": JsValue.toUnknown(1.0),
    },
  ),
})

let dimensions = side => Style.Object(
  dict{"width": JsValue.toUnknown(side), "height": JsValue.toUnknown(side)},
)

module EditableImageItem = {
  type props = {
    image: EditPostUtil.editableImage,
    alt: string,
    side: float,
    onChangeAlt: string => unit,
  }

  @get external rawImage: props => EditPostUtil.editableImage = "image"
  @get external rawAlt: props => string = "alt"
  @get external rawSide: props => float = "side"
  @get external rawChangeAlt: props => string => unit = "onChangeAlt"

  let make = React.component(@directive("'use memo'") (props: props) => {
    let image = rawImage(props)
    let alt = rawAlt(props)
    let side = rawSide(props)
    let onChangeAlt = rawChangeAlt(props)
    let theme = RescriptUi.useTheme()
    let {translate} = Lingui.useLingui()
    let control = BadgeUi.useDialogControl()
    let onPress = () => {
      NativeApi.Keyboard.dismiss()
      BadgeUi.openDialog(control)
    }
    let hasAlt = JsValue.isTruthy(alt)
    <NativeView.Styled style={dimensions(side)}>
      <NativeControls.TouchableOpacity
        testID="editPostAltTextButton"
        accessibilityRole=#button
        accessibilityLabel={hasAlt
          ? translate(Lingui.msg({message: "Edit alt text"}))
          : translate(Lingui.msg({message: "Add alt text"}))}
        accessibilityHint=""
        onPress
        style={styles["altTextControl"]}
      >
        {React.jsx(
          hasAlt
            ? SvgIconCheck.\"Check_Stroke2_Corner0_Rounded"
            : SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded",
          dict{
            "width": JsValue.toUnknown(10.0),
            "style": JsValue.toUnknown(dict{"color": RescriptUi.white(theme.palette)}),
          },
        )}
        <RescriptUi.Text style={styles["altTextControlLabel"]} accessible=false>
          {Lingui.trans(Lingui.msg({message: "ALT"}))}
        </RescriptUi.Text>
      </NativeControls.TouchableOpacity>
      <NativeControls.TouchableOpacity
        accessible=false onPress style={Style.Array([RescriptUi.absolute, RescriptUi.inset0])}
      >
        <ExpoImage.Uri
          style={Style.Array([styles["image"], dimensions(side)])}
          source={{uri: image.thumb}}
          accessibilityIgnoresInvertColors=true
          contentFit=#cover
        />
        <MediaInsetBorder />
      </NativeControls.TouchableOpacity>
      <ImageAltTextDialog
        control
        image={dict{
          "alt": JsValue.toUnknown(alt),
          "source": JsValue.toUnknown({
            "id": image.thumb,
            "path": image.thumb,
            "width": image.width,
            "height": image.height,
            "mime": "image/jpeg",
          }),
        }}
        onChange={next => onChangeAlt(ImageAltTextDialog.alt(next))}
      />
    </NativeView.Styled>
  })
}

type props = {
  images: array<EditPostUtil.editableImage>,
  alts: array<string>,
  onChangeAlt: (int, string) => unit,
}

@get external rawImages: props => array<EditPostUtil.editableImage> = "images"
@get external rawAlts: props => array<string> = "alts"
@get external rawChangeAlt: props => (int, string) => unit = "onChangeAlt"

let \"EditPostImages" = React.component(@directive("'use memo'") (props: props) => {
  let images = rawImages(props)
  let alts = rawAlts(props)
  let onChangeAlt = rawChangeAlt(props)
  let (width, setWidth) = ReactState.useEmptyFloatState()
  let columns = Math.min(JsArray.rawLength(images), 4.0)
  let side = switch width {
  | None => 0.0
  | Some(width) =>
    JsArray.rawLength(images) == 1.0 ? 250.0 : (width - imageGap * (columns - 1.0)) / columns
  }
  <NativeView
    testID="editPostImages"
    onLayout={evt => setWidth(evt.NativeEvents.nativeEvent["layout"].width)}
    style={Style.Array([
      RescriptUi.flexRow,
      RescriptUi.flexWrap,
      RescriptUi.mtLg,
      Style.Object(dict{"gap": JsValue.toUnknown(imageGap)}),
    ])}
  >
    {switch width {
    | None => ReactElements.falseNode
    | Some(_) =>
      images
      ->JsArray.mapWithIndex((image, index) =>
        ReactElements.jsxNumericKey(
          EditableImageItem.make,
          {
            image,
            alt: JsArray.getNullable(alts, index)->Nullable.toOption->Option.getOr(""),
            side,
            onChangeAlt: alt => onChangeAlt(index, alt),
          },
          Int.toFloat(index),
        )
      )
      ->React.array
    }}
  </NativeView>
})

let make = \"EditPostImages"
