module Style = NativeStyle
module Lex = LexiconBindings

type thumbnail = {uri: option<string>, alt: string, isPlayable: bool}

let blurRadius = AppEnv.isWeb ? 10.0 : 100.0

let usePostMediaBlurred = post =>
  switch ListQueryContext.useModerationOptsOption() {
  | Some(opts) =>
    ProfileModeration.blur(
      ProfileModeration.ui(PostModeration.moderatePost(post, opts), "contentMedia"),
    )
  | None => false
  }

let getPostThumbnails = embed => {
  let media = switch Lex.asType(Post.recordWithMediaSchema, embed) {
  | Nullable.Value(view) => JsValue.toUnknown(view.media)
  | _ => embed
  }

  // A record-with-media contributes only its immediate media, not its quote.
  if Lex.isType(Post.recordWithMediaSchema, media) {
    []
  } else {
    switch Post.parseEmbed(media) {
    | Images({view: {images}}) =>
      images->Array.map(image => {uri: Some(image.thumb), alt: image.alt, isPlayable: false})
    | Gallery({view: {items}}) =>
      items->Array.filterMap(item =>
        switch Post.asGalleryImage(item) {
        | Nullable.Value(image) =>
          Some({uri: Some(image.thumbnail), alt: image.alt, isPlayable: false})
        | _ => None
        }
      )
    | Video({view}) => [
        {uri: view.thumbnail, alt: Post.videoAlt(view)->Option.getOr(""), isPlayable: true},
      ]
    | Link({view: {external_}}) =>
      switch EmbedPlayer.parseEmbedPlayerFromUrl(external_.uri) {
      | Some({isGif: ?Some(true)}) => [
          {
            uri: external_.thumb,
            alt: GifDescription.parseAltFromGIFDescription(external_.description).alt,
            isPlayable: true,
          },
        ]
      | _ => []
      }
    | _ => []
    }
  }
}

let cornerRadius = isOuter => isOuter ? RescriptUi.borderRadiusMd : RescriptUi.borderRadius2xs

module InlineImagesView = {
  @react.component
  let make = (~embed: unknown, ~size: float, ~blurred=false, ~style=?) => {
    let theme = RescriptUi.useTheme()
    let thumbnails = getPostThumbnails(embed)->Array.slice(~start=0, ~end=4)
    let columns = switch thumbnails {
    | [a] => [[a]]
    | [a, b] => [[a], [b]]
    | [a, b, c] => [[a, c], [b]]
    | [a, b, c, d] => [[a, c], [b, d]]
    | _ => []
    }
    if Array.length(thumbnails) === 0 {
      React.null
    } else {
      <NativeView
        accessible=false
        style={Style.Array([
          RescriptUi.flexRow,
          Style.Object(
            dict{
              "width": JsValue.toUnknown(size),
              "height": JsValue.toUnknown(size),
              "gap": JsValue.toUnknown(1.0),
            },
          ),
          style->Option.getOr(Style.Undefined),
        ])}
      >
        {columns
        ->Array.mapWithIndex((column, columnIndex) =>
          <NativeView
            key={Int.toString(columnIndex)}
            style={Style.Array([
              RescriptUi.flex1,
              Style.Object(dict{"gap": JsValue.toUnknown(1.0)}),
            ])}
          >
            {column
            ->Array.mapWithIndex((thumbnail, rowIndex) => {
              let isLeft = columnIndex === 0
              let isRight = columnIndex === Array.length(columns) - 1
              let isTop = rowIndex === 0
              let isBottom = rowIndex === Array.length(column) - 1
              let source = switch thumbnail.uri {
              | Some(uri) if JsValue.isTruthy(uri) => Some({ExpoImage.OptionalThumbnail.uri: uri})
              | _ => None
              }
              <NativeView
                key={`${Int.toString(columnIndex)}-${Int.toString(rowIndex)}`}
                style={Style.Array([
                  RescriptUi.flex1,
                  RescriptUi.overflowHidden,
                  RescriptUi.curveContinuous,
                  RescriptUi.border,
                  Style.Object(theme.atoms.border_contrast_low),
                  Style.Object(
                    dict{
                      "borderTopLeftRadius": JsValue.toUnknown(cornerRadius(isTop && isLeft)),
                      "borderTopRightRadius": JsValue.toUnknown(cornerRadius(isTop && isRight)),
                      "borderBottomLeftRadius": JsValue.toUnknown(cornerRadius(isBottom && isLeft)),
                      "borderBottomRightRadius": JsValue.toUnknown(
                        cornerRadius(isBottom && isRight),
                      ),
                    },
                  ),
                ])}
              >
                <ExpoImage.OptionalThumbnail
                  source=?source
                  accessibilityIgnoresInvertColors=true
                  accessibilityLabel=?{blurred ? None : Some(thumbnail.alt)}
                  accessibilityHint=""
                  blurRadius={blurred ? blurRadius : 0.0}
                  style={Style.Array([RescriptUi.flex1, Style.Object(theme.atoms.bg_contrast_25)])}
                  contentFit=#cover
                />
                {thumbnail.isPlayable
                  ? <NativeView
                      style={Style.Array([
                        RescriptUi.absolute,
                        RescriptUi.inset0,
                        RescriptUi.alignCenter,
                        RescriptUi.justifyCenter,
                      ])}
                    >
                      <PlayButtonIcon size={size / 4.0} />
                    </NativeView>
                  : ReactElements.falseNode}
              </NativeView>
            })
            ->React.array}
          </NativeView>
        )
        ->React.array}
      </NativeView>
    }
  }
}

let \"InlineImages" = InlineImagesView.make

module CardView = {
  @react.component
  let make = (~style=?, ~children) => {
    let theme = RescriptUi.useTheme()
    let {isRead} = Root.useItemContext()
    <NativeView
      style={Style.Array([
        RescriptUi.pMd,
        RescriptUi.roundedMd,
        RescriptUi.curveContinuous,
        RescriptUi.border,
        Style.Object(theme.atoms.border_contrast_low),
        isRead ? Style.Object(theme.atoms.bg) : Style.False,
        style->Option.getOr(Style.Undefined),
      ])}
    >
      {children}
    </NativeView>
  }
}

let \"Card" = CardView.make

module UserAvatar = {
  type props = {
    @as("type") kind: [#algo],
    size: float,
    avatar: Nullable.t<string>,
    extraAviStyle: Style.t,
  }

  @module("#/view/com/util/UserAvatar") external make: React.component<props> = "UserAvatar"
}

module FeedCardView = {
  @react.component
  let make = (~generator: RescriptAtproto.FeedView.t) => {
    let theme = RescriptUi.useTheme()
    let handle = Handles.sanitizeHandle(
      generator->RescriptAtproto.FeedView.creator->RescriptAtproto.FeedView.creatorHandle,
      Some("@"),
      None,
    )
    <CardView>
      <NativeView
        style={Style.Array([RescriptUi.flexRow, RescriptUi.alignStart, RescriptUi.gapSm])}
      >
        <UserAvatar
          kind=#algo
          size=32.0
          avatar={RescriptAtproto.FeedView.avatar(generator)}
          extraAviStyle={Style.Object(
            dict{"borderRadius": JsValue.toUnknown(RescriptUi.borderRadiusSm)},
          )}
        />
        <NativeView style={Style.Array([RescriptUi.flex1])}>
          <RescriptUi.Text
            emoji=true
            numberOfLines=1.0
            style={Style.Array([
              RescriptUi.textMd,
              RescriptUi.leadingSnug,
              RescriptUi.fontSemiBold,
            ])}
          >
            {React.string(RescriptAtproto.FeedView.displayName(generator))}
          </RescriptUi.Text>
          <RescriptUi.Text
            emoji=true
            numberOfLines=1.0
            style={Style.Array([
              RescriptUi.textSm,
              RescriptUi.leadingSnug,
              Style.Object(theme.atoms.text_contrast_high),
            ])}
          >
            {Lingui.trans(Lingui.msgTag`Feed by ${Lingui.Text(handle)}`)}
          </RescriptUi.Text>
        </NativeView>
      </NativeView>
    </CardView>
  }
}

let \"FeedCard" = FeedCardView.make
