module U = ComposerReplyToUi
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module Lex = LexiconBindings
module Lingui = Bindings.Lingui
module View = Bindings.NativeView
module Pressable = Bindings.NativePressable.StyledAction
module Thumbnail = Bindings.ExpoImage.Thumbnail

let a = U.atoms
let styles = values => Style.Array(values)
let colorStyle = color => Style.Object(dict{"color": V.toUnknown(color)})

let postRecord = record =>
  switch Lex.asType(U.recordViewRecord, record) {
  | Nullable.Value(record) => Lex.isType(U.post, record.value)
  | _ => false
  }

let chooseQuote = embed =>
  switch Lex.asType(U.recordView, embed) {
  | Nullable.Value(quote) if postRecord(quote->U.record) => Some(quote)
  | _ =>
    switch Lex.asType(Lex.recordWithMediaView, embed) {
    | Nullable.Value(combined) =>
      let record = combined->U.combinedRecord
      postRecord(record->U.record) ? Some(record) : None
    | _ => None
    }
  }

type media = {images: array<U.viewImage>, totalNumber: int}

let galleryItemsToImages = (items: array<Lex.mediaItem>) =>
  items
  ->Array.filter(item => Lex.isType(Lex.galleryViewImage, item))
  ->Array.slice(~start=0, ~end=4)
  ->Array.map(item => {
    U.thumb: item.thumbnail,
    fullsize: item->U.fullsize,
    alt: item.alt,
    aspectRatio: item.aspectRatio,
  })

let gallery = media => {
  images: galleryItemsToImages(media.Lex.items),
  totalNumber: Array.length(media.items),
}

let imgs = media => {images: media.U.images, totalNumber: Array.length(media.images)}
let emptyMedia = () => {images: [], totalNumber: 0}

let chooseMedia = embed =>
  switch Lex.asType(U.imagesView, embed) {
  | Nullable.Value(media) => imgs(media)
  | _ =>
    switch Lex.asType(Lex.galleryView, embed) {
    | Nullable.Value(media) => gallery(media)
    | _ =>
      switch Lex.asType(Lex.recordWithMediaView, embed) {
      | Nullable.Value(combined) =>
        switch Lex.asType(U.imagesView, combined.media) {
        | Nullable.Value(media) => imgs(media)
        | _ =>
          switch Lex.asType(Lex.galleryView, combined.media) {
          | Nullable.Value(media) => gallery(media)
          | _ => emptyMedia()
          }
        }
      | _ => emptyMedia()
      }
    }
  }

module Images = {
  @react.component
  let make = (~images: array<U.viewImage>, ~totalNumber: int) => {
    let t = Ui.useTheme()
    let tile = index =>
      <Thumbnail
        source={{uri: (images->Array.getUnsafe(index)).thumb}}
        style={styles([a.flex_1])}
        accessibilityIgnoresInvertColors=true
        useAppleWebpCodec=true
      />
    let row = styles([a.flex_1, a.flex_row, a.gap_2xs])
    let column = styles([a.flex_1, a.gap_2xs])
    <View
      style={styles([
        a.rounded_xs,
        a.overflow_hidden,
        a.mt_2xs,
        a.mx_xs,
        Style.Object(dict{"height": V.toUnknown(64.), "width": V.toUnknown(64.)}),
      ])}
    >
      {switch Array.length(images) {
      | 1 => tile(0)
      | 2 =>
        <View style=row>
          {tile(0)}
          {tile(1)}
        </View>
      | 3 =>
        <View style=row>
          {tile(0)}
          <View style=column>
            {tile(1)}
            {tile(2)}
          </View>
        </View>
      | 4 =>
        <View style=column>
          <View style=row>
            {tile(0)}
            {tile(1)}
          </View>
          <View style=row>
            {tile(2)}
            <View style={styles([a.relative, a.flex_1])}>
              {tile(3)}
              {if totalNumber > 4 {
                <View
                  style={styles([
                    a.absolute,
                    a.inset_0,
                    a.align_center,
                    a.justify_center,
                    Style.Object(
                      dict{"backgroundColor": V.toUnknown(U.alpha(t.palette->U.black, 0.6))},
                    ),
                  ])}
                >
                  <Ui.Text
                    style={styles([
                      a.text_xs,
                      a.text_center,
                      t.atoms->U.shadowSm,
                      colorStyle(t.palette->U.white),
                    ])}
                  >
                    {Lingui.trans(
                      Lingui.msg({
                        message: Lingui.macroTemplate`+${Lingui.Number(
                          Int.toFloat(totalNumber) -. 3.,
                        )}`,
                        comment: "Number of images beyond the first 3",
                      }),
                    )}
                  </Ui.Text>
                </View>
              } else {
                React.null
              }}
            </View>
          </View>
        </View>
      | _ => React.null
      }}
    </View>
  }
}

type props = {replyTo: U.replyTo}

let \"ComposerReplyTo" = ({replyTo}: props) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let embed = replyTo.embed
  let author = replyTo.author
  let pronouns = if U.isBlurred(replyTo.moderation, "profileView") {
    None
  } else {
    author->U.pronouns->Nullable.toOption->Option.map(String.trim)
  }
  let (showFull, setShowFull) = React.useState(() => false)
  let onPress = React.useCallback0(() => {
    setShowFull(prev => !prev)
    Bindings.NativeApi.LayoutAnimation.configureNextSpring({
      duration: 350.,
      update: {kind: #spring, springDamping: 0.7},
    })
  })
  let quote = React.useMemo1(() => chooseQuote(embed), [embed])
  let parsedQuote =
    quote->Option.map(quote =>
      U.parseEmbed(dict{"$type": V.toUnknown("app.bsky.embed.record#view"), ...quote})
    )
  let {images, totalNumber} = React.useMemo1(() => chooseMedia(embed), [embed])
  <Pressable
    style={styles([
      a.flex_row,
      a.align_start,
      a.pt_xs,
      a.pb_lg,
      a.mb_md,
      a.mx_lg,
      a.border_b,
      t.atoms->U.borderContrastMedium,
      Ui.web(a.user_select_text),
    ])}
    onPress
    accessibilityRole=#button
    accessibilityLabel={l(
      Lingui.msg({message: "Expand or collapse the full post you are replying to"}),
    )}
    accessibilityHint=""
  >
    <U.Avatar
      size=42.
      profile=author
      moderation={U.moderationUi(replyTo.moderation, "avatar")}
      kind={switch author->U.associated {
      | Nullable.Value(associated) if V.isTruthy(associated.labeler) => #labeler
      | _ => #user
      }}
      disableNavigation=true
    />
    <View style={styles([a.flex_1, a.pl_md, a.pr_sm, a.gap_2xs])}>
      <View style={styles([a.flex_row, a.align_center, a.pr_xs])}>
        <Ui.Text
          style={styles([a.font_semi_bold, a.text_md, a.leading_snug, a.flex_shrink])}
          numberOfLines=1.
          emoji=true
        >
          {React.string(
            DisplayNames.sanitizeDisplayName(
              switch author->U.displayName {
              | Nullable.Value(value) if value != "" => value
              | _ => Handles.sanitizeHandle(author->U.handle, None, None)
              },
              Nullable.undefined,
            ),
          )}
        </Ui.Text>
        <ProfileBadges profile=author size=#sm style={styles([a.pl_xs])} />
        {switch pronouns {
        | Some(value) if value != "" =>
          <Ui.Text
            emoji=true
            numberOfLines=1.
            testID="composerReplyToPronouns"
            style={styles([
              Style.Object(dict{"paddingLeft": V.toUnknown(10.)}),
              a.flex_shrink_0,
              a.text_md,
              a.leading_snug,
              colorStyle(t.palette->U.contrast600),
              Ui.web(Style.Object(dict{"unicodeBidi": V.toUnknown("isolate")})),
            ])}
          >
            {React.string(value)}
          </Ui.Text>
        | _ => React.null
        }}
      </View>
      <View style={styles([a.flex_row, a.gap_md])}>
        <View style={styles([a.flex_1, a.flex_grow])}>
          <U.BodyText
            style={styles([a.text_md, a.leading_snug, Style.Object(t.atoms.text_contrast_high)])}
            numberOfLines={showFull ? None : Some(6.)}
            emoji=true
          >
            {React.string(replyTo.text)}
          </U.BodyText>
        </View>
        {U.isBlurred(replyTo.moderation, "contentMedia")
          ? React.null
          : <Images images totalNumber />}
      </View>
      {switch parsedQuote {
      | Some(quote) if showFull && quote->U.kind == "post" =>
        <U.QuoteEmbed embed=quote linkDisabled=true />
      | _ => React.null
      }}
    </View>
  </Pressable>
}

let make = \"ComposerReplyTo"
