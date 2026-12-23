module T = ComposerDraftTypes
module Video = ComposerVideoTypes
module VideoState = ComposerVideoState
module Abort = Bindings.Abort
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module Ui = RescriptUi
module View = Bindings.NativeView
module Animated = Bindings.Reanimated
module ScrollView = Bindings.NativeControls.ScrollView

module GalleryPart = {
  let make = Gallery.\"Gallery"
}

module GifEmbed = {
  let make = ExternalEmbed.\"ExternalEmbedGif"
}

module LinkEmbed = {
  let make = ExternalEmbed.\"ExternalEmbedLink"
}

module GifAlt = {
  let make = GifAltText.\"GifAltTextDialog"
}

module VideoProgressPart = {
  let make = VideoTranscodeProgress.\"VideoTranscodeProgress"
}

module VideoPreviewPart = {
  let make = VideoPreview.\"VideoPreview"
}

module Subtitle = {
  let make = SubtitleDialog.\"SubtitleDialogBtn"
}

module Remove = {
  let make = ExternalEmbedRemoveBtn.\"ExternalEmbedRemoveBtn"
}

module Threadgate = {
  let make = ThreadgateBtn.\"ThreadgateBtn"
}

module Labels = {
  let make = LabelsBtn.\"LabelsBtn"
}

module LazyQuote = {
  type props = {uri: string, linkDisabled: bool}

  @module("#/components/Post/Embed/LazyQuoteEmbed")
  external make: React.component<props> = "LazyQuoteEmbed"
}

type atoms = {
  relative: Style.t,
  mt_lg: Style.t,
  mb_0: Style.t,
  w_full: Style.t,
  pb_sm: Style.t,
  pt_md: Style.t,
  pt_xl: Style.t,
  pb_md: Style.t,
  flex_row: Style.t,
  p_sm: Style.t,
  gap_sm: Style.t,
}

@module("#/alf") external atoms: atoms = "atoms"
@module("#/alf") external nativeAnimation: Animated.builder => option<Animated.builder> = "native"
@module("#/env") external isWeb: bool = "IS_WEB"
let styles = values => Style.Array(values)

type embedProps = {
  embed: T.embed,
  dispatch: T.postAction => unit,
  clearVideo: unit => unit,
  canRemoveQuote: bool,
  isActivePost: bool,
  hasPoll?: bool,
}

let \"ComposerEmbeds" = (
  {embed, dispatch, clearVideo, canRemoveQuote, isActivePost, ?hasPoll}: embedProps,
) => {
  let a = atoms
  let hasPoll = hasPoll->Option.getOr(false)
  let video = switch embed.media {
  | Nullable.Value(T.Video({video})) if V.isTruthy(video) => Some(video)
  | _ => None
  }
  <>
    {switch embed.media {
    | Nullable.Value(T.Images({images})) | Value(Gallery({images})) =>
      <GalleryPart images dispatch />
    | _ => React.null
    }}
    {switch embed.media {
    | Nullable.Value(T.Gif({gif, alt})) =>
      <View style={styles([a.relative, a.mt_lg])} key={gif.url}>
        <GifEmbed gif onRemove={() => dispatch(T.EmbedRemoveGif({}))} />
        <GifAlt
          gif
          altText={Nullable.make(alt)->Nullable.toOption->Option.getOr("")}
          onSubmit={alt => dispatch(T.EmbedUpdateGif({alt: alt}))}
        />
      </View>
    | _ => React.null
    }}
    {if V.isTruthy(embed.media) {
      React.null
    } else {
      switch embed.link {
      | Nullable.Value(link) if V.isTruthy(link) =>
        <View style={styles([a.relative, a.mt_lg])} key={link.uri}>
          <LinkEmbed
            uri={link.uri}
            hasQuote={V.isTruthy(embed.quote)}
            onRemove={() => dispatch(T.EmbedRemoveLink({}))}
            style={hasPoll ? a.mb_0 : Style.False}
          />
        </View>
      | _ => React.null
      }
    }}
    <Animated.LayoutConfig skipExiting=true>
      {switch video {
      | Some(video) =>
        <Animated.OptionalTransitionView
          style={styles([a.w_full, a.mt_lg])}
          entering={nativeAnimation(Animated.zoomIn)}
          exiting={nativeAnimation(Animated.zoomOut)}
        >
          {switch video->VideoState.asset {
          | Nullable.Value(asset) if V.isTruthy(asset) =>
            if video->VideoState.status == "compressing" {
              <VideoProgressPart
                asset
                progress={VideoProgress.videoProgressWithinPhase(
                  #compressing,
                  video->VideoState.progress,
                )}
                clear=clearVideo
              />
            } else {
              switch video->VideoState.video {
              | Nullable.Value(compressed) if V.isTruthy(compressed) =>
                <VideoPreviewPart asset video=compressed isActivePost clear=clearVideo />
              | _ => React.null
              }
            }
          | _ => React.null
          }}
          <Subtitle
            defaultAltText={video->VideoState.altText}
            saveAltText={altText =>
              dispatch(
                T.EmbedUpdateVideo({
                  videoAction: Video.UpdateAltText({
                    altText,
                    signal: video->VideoState.abortController->Abort.signal,
                  }),
                }),
              )}
            captions={video->VideoState.captions}
            setCaptions={updater =>
              dispatch(
                T.EmbedUpdateVideo({
                  videoAction: Video.UpdateCaptions({
                    updater,
                    signal: video->VideoState.abortController->Abort.signal,
                  }),
                }),
              )}
          />
        </Animated.OptionalTransitionView>
      | None => React.null
      }}
    </Animated.LayoutConfig>
    {switch embed.quote {
    | Nullable.Value(quote) if V.isTruthy(quote.uri) =>
      <View
        style={styles([
          a.pb_sm,
          Option.isSome(video) ? styles([a.pt_md]) : styles([a.pt_xl]),
          isWeb ? styles([a.pb_md]) : Style.False,
        ])}
      >
        <View style={styles([a.relative])}>
          <LazyQuote uri={quote.uri} linkDisabled=true />
          {canRemoveQuote
            ? <Remove
                onRemove={() => dispatch(T.EmbedRemoveQuote({}))}
                style={Style.Object(dict{"top": V.toUnknown(16.)})}
              />
            : React.null}
        </View>
      </View>
    | _ => React.null
    }}
  </>
}

let \"ComposerEmbeds" = React.component(\"ComposerEmbeds")

@get external mediaKind: T.media => string = "type"

type pillsProps = {
  isReply: bool,
  thread: T.thread,
  post: T.post,
  dispatch: T.action => unit,
  bottomBarAnimatedStyle: Style.t,
}

let \"ComposerPills" = ({isReply, thread, post, dispatch, bottomBarAnimatedStyle}: pillsProps) => {
  let t = Ui.useTheme()
  let a = atoms
  let hasMedia = switch post.embed.media {
  | Nullable.Value(media) =>
    switch media->mediaKind {
    | "images" | "gallery" | "gif" | "video" => true
    | _ => false
    }
  | _ => false
  }
  let hasLink = V.isTruthy(post.embed.link)
  if isReply && !hasMedia && !hasLink {
    React.null
  } else {
    <Animated.View
      style={styles([a.flex_row, a.p_sm, Style.Object(t.atoms.bg), bottomBarAnimatedStyle])}
    >
      <ScrollView
        contentContainerStyle={styles([a.gap_sm])}
        horizontal=true
        bounces=false
        keyboardShouldPersistTaps=#always
        showsHorizontalScrollIndicator=false
      >
        {isReply
          ? React.null
          : <Threadgate
              postgate={thread.postgate}
              onChangePostgate={postgate => dispatch(T.UpdatePostgate({postgate: postgate}))}
              threadgateAllowUISettings={thread.threadgate}
              onChangeThreadgateAllowUISettings={threadgate =>
                dispatch(T.UpdateThreadgate({threadgate: threadgate}))}
              hasPoll={V.isTruthy((thread.posts->Array.getUnsafe(0)).poll)}
              style=bottomBarAnimatedStyle
            />}
        {hasMedia || hasLink
          ? <Labels
              labels={post.labels}
              onChange={labels =>
                dispatch(
                  T.UpdatePost({postId: post.id, postAction: T.UpdateLabels({labels: labels})}),
                )}
            />
          : React.null}
      </ScrollView>
    </Animated.View>
  }
}

let \"ComposerPills" = React.component(\"ComposerPills")
