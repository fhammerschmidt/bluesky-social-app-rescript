module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module View = Bindings.NativeView.Styled

@tag("type")
type imageEmbed =
  | @as("gallery") Gallery({view: Post.galleryView})
  | @as("images") Images({view: Post.imagesView})

type post = {uri: string, author: Bindings.ProfileModeration.view}
type viewContext = [#ThreadHighlighted | #Feed | #ChatMessage]

type props = {
  embed: imageEmbed,
  moderation?: Bindings.ProfileModeration.decision,
  onOpen?: unit => unit,
  style?: Style.t,
  viewContext?: viewContext,
  isWithinQuote?: bool,
  allowNestedQuotes?: bool,
  post?: post,
  feedDescriptor?: string,
}

type imagePress = (
  int,
  array<Bindings.Reanimated.animatedRef>,
  array<Null.t<MediaUtil.dimensions>>,
  option<int => unit>,
) => unit

// Grid calls the same JS callback without its optional fourth argument.
// The pinned typechecker does not permit a function-arity coercion.
external gridPress: imagePress => ImageLayoutGridItem.press = "%identity"

module Carousel = {
  type props = {
    images: array<Post.viewImage>,
    onPress: imagePress,
    onPressIn: int => unit,
    viewContext: option<viewContext>,
    isWithinQuote: option<bool>,
    metricsPostContext: option<LightboxTypes.postContext>,
  }

  @module("#/components/images/Gallery") external make: React.component<props> = "Gallery"
}

@module("#/env") external isAndroid: bool = "IS_ANDROID"
@get external postValue: dict<unknown> => Nullable.t<post> = "post"
@get external styleValue: dict<unknown> => Style.t = "style"
@get external contextValue: dict<unknown> => option<viewContext> = "viewContext"
@get external quoteValue: dict<unknown> => option<bool> = "isWithinQuote"
@get external descriptorValue: dict<unknown> => option<string> = "feedDescriptor"

type item = {
  uri: string,
  thumbUri: string,
  alt: string,
  dimensions: Null.t<MediaUtil.dimensions>,
}

let \"ImageEmbed" = React.component((props: props) => {
  let embed = props.embed
  let rest = Bindings.JsObject.omitOwnEnumerable(props, ["embed"])
  let ax = PostUi.useAnalytics()
  let {openLightbox} = LightboxState.useLightboxControls()
  let images = switch embed {
  | Gallery({view}) =>
    view.items
    ->Post.galleryImages
    ->Bindings.JsArray.map(image => {
      Post.thumb: image.thumbnail,
      fullsize: image.fullsize,
      alt: image.alt,
      aspectRatio: image.aspectRatio,
    })
  | Images({view}) => view.images
  }
  let useExpandedLayout = switch embed {
  | Gallery(_) => images->Array.length > 4
  | Images(_) =>
    let features = ax->PostUi.features
    features->PostUi.enabled(ax->PostUi.features->PostUi.postGalleryEmbedEnable)
  }
  let layout = images->Array.length == 1 ? #single : useExpandedLayout ? #carousel : #grid
  let postContext = switch postValue(rest) {
  | Nullable.Value(post) if JsValue.isTruthy(post) =>
    Some({
      LightboxTypes.postUri: post.uri,
      postAuthorDid: post.author->Bindings.ProfileModeration.did,
      feedDescriptor: descriptorValue(rest),
    })
  | _ => None
  }
  let metricsContext = postContext->Option.map(context => {
    LightboxTypes.layout,
    postUri: context.postUri,
    postAuthorDid: context.postAuthorDid,
    feedDescriptor: context.feedDescriptor,
  })

  let singleContainerRef = React.useRef(Null.null)
  let singleDimsRef = React.useRef(Null.null)

  if images->Array.length > 0 {
    let items = images->Bindings.JsArray.map(image => {
      uri: image.fullsize,
      thumbUri: image.thumb,
      alt: image.alt,
      dimensions: switch image.aspectRatio {
      | Nullable.Value(ratio) => Null.make(ratio :> MediaUtil.dimensions)
      | _ => Null.null
      },
    })
    let onPress: imagePress = (index, refs, fetchedDims, onIndexChange) => {
      switch postContext {
      | Some(context) =>
        ax->PostUi.metric(
          "post:photoEmbed:open",
          dict{
            "layout": JsValue.toUnknown(layout),
            "fromImage": JsValue.toUnknown(Int.toFloat(index) + 1.),
            "totalImages": JsValue.toUnknown(images->Array.length),
            "postUri": JsValue.toUnknown(context.postUri),
            "postAuthorDid": JsValue.toUnknown(context.postAuthorDid),
            "feedDescriptor": JsValue.toUnknown(context.feedDescriptor),
          },
        )
      | None => ()
      }
      let selectedOnly = refs->Array.length == 1 && images->Array.length > 1
      openLightbox({
        images: items->Bindings.JsArray.mapWithIndex((item, i) => {
          LightboxTypes.uri: item.uri,
          thumbUri: item.thumbUri,
          alt: Some(item.alt),
          dimensions: item.dimensions,
          thumbRect: Null.null,
          thumbRef: if selectedOnly {
            i == index ? Nullable.make(refs->Array.getUnsafe(0)) : Nullable.null
          } else {
            switch Bindings.JsArray.getOptional(refs, i) {
            | Some(ref) => Nullable.make(ref)
            | None => Nullable.null
            }
          },
          thumbDimensions: if selectedOnly {
            i == index
              ? Bindings.JsArray.getOptional(fetchedDims, 0)->Option.getOr(Null.null)
              : Null.null
          } else {
            Bindings.JsArray.getOptional(fetchedDims, i)->Option.getOr(Null.null)
          },
          thumbBorderRadius: Some(RescriptUi.borderRadiusMd),
          type_: #image,
        }),
        index,
        metricsContext,
        onIndexChange,
      })
    }
    let onPressIn = (_: int) => {
      if !isAndroid {
        Bindings.Timer.setImmediate(() =>
          Bindings.ExpoImage.prefetchWithPolicy(
            items->Bindings.JsArray.map(item => item.uri),
            #memory,
          )->ignore
        )->ignore
      }
    }

    if images->Array.length == 1 {
      let image = images->Array.getUnsafe(0)
      let aspect = Post.aspectRatioIfPositiveHeight(image)
      let openFromSingle = () =>
        switch singleContainerRef.current {
        | Null.Value(ref) if JsValue.isTruthy(ref) =>
          onPress(0, [ref], [singleDimsRef.current], None)
        | _ => ()
        }

      <View style={Style.Array([RescriptUi.mtSm, styleValue(rest)])}>
        <ImageContextMenu
          fullsizeUri={image.fullsize}
          thumbUri={image.thumb}
          aspectRatio=aspect
          borderRadius={RescriptUi.borderRadiusMd}
          onPreviewPress={Some(openFromSingle)}
        >
          <AutoSizedImage
            crop={contextValue(rest) === Some(#ThreadHighlighted) ? #none : #constrained}
            image
            onContainerRef={ref => singleContainerRef.current = Null.make(ref)}
            onDimsChange={dims => singleDimsRef.current = Null.make(dims)}
            onPress={(containerRef, dims) => onPress(0, [containerRef], [dims], None)}
            onPressIn={() => onPressIn(0)}
          />
        </ImageContextMenu>
      </View>
    } else if useExpandedLayout {
      <View style={Style.Array([RescriptUi.mtSm, styleValue(rest)])}>
        <Carousel
          images
          onPress
          onPressIn
          viewContext={contextValue(rest)}
          isWithinQuote={quoteValue(rest)}
          metricsPostContext=postContext
        />
      </View>
    } else {
      <View style={Style.Array([RescriptUi.mtSm, styleValue(rest)])}>
        <ImageLayoutGrid
          images
          onPress={gridPress(onPress)}
          onPressIn
          viewContext={contextValue(rest)}
          isWithinQuote={quoteValue(rest)}
        />
      </View>
    }
  } else {
    Bindings.ReactElements.undefined
  }
})

let make = \"ImageEmbed"
