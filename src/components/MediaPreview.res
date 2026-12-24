module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module PeekMenu = Bindings.PeekMenu
module Lingui = Bindings.Lingui

type outerProps = {children: React.element, style: Style.t}

// Keep React Compiler's automatic memoization for lowered JSX-only components.
let \"Outer" = React.component(@directive("'use memo'") (props: outerProps) => {
  let children = props.children
  let style = props.style
  <Bindings.NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.gapXs, style])}>
    {children}
  </Bindings.NativeView>
})

module PreviewOuter = {
  let make = \"Outer"
}

type imageProps = {
  thumbnail: option<string>,
  alt: option<string>,
  children?: React.element,
  maxWidth?: float,
}

let \"ImageItem" = React.component((props: imageProps) => {
  let thumbnail = props.thumbnail
  let alt = props.alt
  let children = props.children->Option.getOr(Bindings.ReactElements.undefined)
  let maxWidth = props.maxWidth->Option.getOr(100.)
  let theme = RescriptUi.useTheme()
  switch thumbnail {
  | Some(uri) if JsValue.isTruthy(uri) =>
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.flexGrow,
        RescriptUi.relative,
        RescriptUi.aspectSquare,
        Style.Object(dict{"maxWidth": JsValue.toUnknown(maxWidth)}),
      ])}
    >
      <Bindings.ExpoImage.MediaThumbnail
        key=uri
        source={{uri: uri}}
        alt
        style={Style.Array([
          RescriptUi.flex1,
          RescriptUi.roundedXs,
          Style.Object(theme.atoms.bg_contrast_25),
        ])}
        contentFit=#cover
        accessible=true
        accessibilityIgnoresInvertColors=true
        useAppleWebpCodec=true
      />
      <MediaInsetBorder style={Style.Array([RescriptUi.roundedXs])} />
      {children}
    </Bindings.NativeView>
  | _ =>
    <Bindings.NativeView.Labeled
      style={Style.Array([
        Style.Object(dict{"backgroundColor": JsValue.toUnknown("black")}),
        RescriptUi.flex1,
        RescriptUi.aspectSquare,
        Style.Object(dict{"maxWidth": JsValue.toUnknown(maxWidth)}),
        RescriptUi.roundedXs,
      ])}
      accessibilityLabel=alt
      accessibilityHint=""
    >
      {children}
    </Bindings.NativeView.Labeled>
  }
})

module PreviewImage = {
  let make = \"ImageItem"
}

type styles = {altContainer: Style.t, alt: Style.t}

let styles: styles = Bindings.NativeApi.StyleSheet.create({
  altContainer: Style.Object(
    dict{
      "backgroundColor": JsValue.toUnknown("rgba(0, 0, 0, 0.75)"),
      "borderRadius": JsValue.toUnknown(6),
      "paddingHorizontal": JsValue.toUnknown(6),
      "paddingVertical": JsValue.toUnknown(3),
      "position": JsValue.toUnknown("absolute"),
      "left": JsValue.toUnknown(5),
      "bottom": JsValue.toUnknown(5),
      "zIndex": JsValue.toUnknown(2),
    },
  ),
  alt: Style.Object(
    dict{
      "color": JsValue.toUnknown("white"),
      "fontSize": JsValue.toUnknown(7),
      "fontWeight": JsValue.toUnknown("600"),
    },
  ),
})

type videoProps = {thumbnail: option<string>, alt: option<string>}

let \"GifItem" = React.component(@directive("'use memo'") (props: videoProps) =>
  <PreviewImage thumbnail={props.thumbnail} alt={props.alt}>
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.absolute,
        RescriptUi.inset0,
        RescriptUi.justifyCenter,
        RescriptUi.alignCenter,
      ])}
    >
      <PlayButtonIcon size=24. />
    </Bindings.NativeView>
    <Bindings.NativeView.Styled style={styles.altContainer}>
      <RescriptUi.Text style={styles.alt}>
        {Lingui.trans(Lingui.msg({message: "GIF"}))}
      </RescriptUi.Text>
    </Bindings.NativeView.Styled>
  </PreviewImage>
)

module PreviewGif = {
  let make = \"GifItem"
}

let \"VideoItem" = React.component(@directive("'use memo'") (props: videoProps) =>
  <PreviewImage thumbnail={props.thumbnail} alt={props.alt}>
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.absolute,
        RescriptUi.inset0,
        RescriptUi.justifyCenter,
        RescriptUi.alignCenter,
      ])}
    >
      <PlayButtonIcon size=24. />
    </Bindings.NativeView>
  </PreviewImage>
)

module PreviewVideo = {
  let make = \"VideoItem"
}

@get external aspectRatioValue: Post.viewImage => Post.aspectRatio = "aspectRatio"

module PeekableImageItem = {
  @react.component
  let make = (~image: Post.viewImage) => {
    let l = Lingui.useLingui().translate
    let saveImage = SaveImage.useSaveImageToMediaLibrary()
    let aspect = if JsValue.isTruthy(image.aspectRatio) && aspectRatioValue(image).height > 0. {
      let aspect = aspectRatioValue(image).width / aspectRatioValue(image).height
      JsValue.isTruthy(aspect) && aspect > 0. ? aspect : 1.
    } else {
      1.
    }
    <PeekMenu.Root
      style={Style.Array([
        RescriptUi.flex1,
        Style.Object(dict{"maxWidth": JsValue.toUnknown(100)}),
      ])}
    >
      <PeekMenu.Trigger
        preview={PeekMenu.Image({
          uri: image.fullsize,
          thumbUri: Some(image.thumb),
          aspectRatio: aspect,
        })}
        borderRadius={RescriptUi.borderRadiusXs}
      >
        <PreviewImage thumbnail={Some(image.thumb)} alt={Some(image.alt)} />
      </PeekMenu.Trigger>
      <PeekMenu.Menu>
        <PeekMenu.MenuItem id="save" onSelect={() => saveImage(image.fullsize)->ignore}>
          <PeekMenu.MenuItemIcon icon={SvgIconDownload.\"Download_Stroke2_Corner0_Rounded"} />
          <PeekMenu.MenuItemText>
            {React.string(l(Lingui.msg({message: "Save image"})))}
          </PeekMenu.MenuItemText>
        </PeekMenu.MenuItem>
        <PeekMenu.MenuItem
          id="share" onSelect={() => Manip.shareImageModal({"uri": image.fullsize})->ignore}
        >
          <PeekMenu.MenuItemIcon
            icon={SvgIconArrowShareRight.\"ArrowShareRight_Stroke2_Corner2_Rounded"}
          />
          <PeekMenu.MenuItemText>
            {React.string(l(Lingui.msg({message: "Share"})))}
          </PeekMenu.MenuItemText>
        </PeekMenu.MenuItem>
      </PeekMenu.Menu>
    </PeekMenu.Root>
  }
}

type embedProps = {
  embed: Nullable.t<LexiconBindings.viewEmbed>,
  style: Style.t,
  peekable?: bool,
}

/** Streamlined media preview: images, GIFs and videos. */
let rec \"Embed" =
  @directive("'use memo'") (props: embedProps) => {
    let embed = props.embed
    let style = props.style
    let peekable = props.peekable->Option.getOr(false)
    switch Post.parseEmbed(embed) {
    | Post.Images({view}) =>
      <PreviewOuter style>
        {view.images
        ->Bindings.JsArray.map(image =>
          peekable
            ? <PeekableImageItem key={image.thumb} image />
            : <PreviewImage key={image.thumb} thumbnail={Some(image.thumb)} alt={Some(image.alt)} />
        )
        ->React.array}
      </PreviewOuter>
    | Gallery({view}) =>
      let tiles = []
      // Stop at four viewable tiles; the native iterator closes on break.
      Bindings.NativeControl.forOfArrayWhile(view.items, item =>
        if Array.length(tiles) >= 4 {
          false
        } else {
          switch Post.asGalleryImage(item) {
          | Nullable.Value(image) =>
            if peekable {
              let item: Post.viewImage = {
                thumb: image.thumbnail,
                fullsize: image.fullsize,
                alt: image.alt,
                aspectRatio: image.aspectRatio,
              }
              tiles->Array.push(<PeekableImageItem key={image.thumbnail} image=item />)
            } else {
              tiles->Array.push(
                <PreviewImage
                  key={image.thumbnail} thumbnail={Some(image.thumbnail)} alt={Some(image.alt)}
                />,
              )
            }
          | _ => ()
          }
          true
        }
      )
      <PreviewOuter style>{React.array(tiles)}</PreviewOuter>
    | Link({view}) =>
      switch view.external_.thumb {
      | Some(thumb)
        if JsValue.isTruthy(thumb) &&
        EmbedPlayer.isGifEmbed(Bindings.Url.String(view.external_.uri)) =>
        <PreviewOuter style>
          <PreviewGif thumbnail={view.external_.thumb} alt={Some(view.external_.title)} />
        </PreviewOuter>
      | _ => React.null
      }
    | Video({view}) =>
      <PreviewOuter style>
        {view.presentation === Some("gif")
          ? <PreviewGif thumbnail={view.thumbnail} alt={view.alt} />
          : <PreviewVideo thumbnail={view.thumbnail} alt={view.alt} />}
      </PreviewOuter>
    | PostWithMedia({media}) =>
      switch Post.nestedView(media) {
      | Nullable.Value(embed) =>
        React.jsx(React.component(\"Embed"), {embed: Nullable.make(embed), style})
      | _ => React.null
      }
    | _ => React.null
    }
  }
