module RichText = Bindings.SdkRichText
module Video = ComposerVideoState

// Keep the full original image/SDK object shape; the reducer only reads the ID.
type image = MediaImageTypes.composerImage
type imageSource = {id: string}
type topic = RescriptAtproto.DraftWire.topic

type postRef = {
  uri: string,
  cid: string,
  text: string,
  langs?: array<string>,
  author: ProfileModeration.view,
  embed?: LexiconBindings.viewEmbed,
  moderation?: ProfileModeration.decision,
}

type link = {@as("type") kind: [#link], uri: string}
type postgate = dict<unknown>
type rules = array<dict<unknown>>
@get external postgateEmbeddingRules: postgate => Nullable.t<rules> = "embeddingRules"

type allowSetting = ThreadgateTypes.setting

@tag("type")
type media =
  | @as("images") Images({images: array<image>})
  | @as("gallery") Gallery({images: array<image>})
  | @as("video") Video({video: Video.state})
  | @as("gif") Gif({gif: GifPickerTypes.gif, alt: string})

@get external mediaKind: media => string = "type"
@get external mediaImages: media => array<image> = "images"
@get external mediaVideo: media => Nullable.t<Video.state> = "video"

// These fields are kept explicitly present even when undefined. Their raw
// values are also forwarded when the corresponding embed isn't changed.
type embed = {quote: Nullable.t<link>, media: Nullable.t<media>, link: Nullable.t<link>}

type post = {
  id: string,
  richtext: RichText.t,
  topic?: topic,
  shortenedGraphemeLength: int,
  labels: array<string>,
  embed: embed,
  poll?: PollState.pollDraft,
}

type thread = {
  posts: array<post>,
  postgate: postgate,
  threadgate: array<allowSetting>,
}

type state = {
  activePostIndex: int,
  mutable mutableNeedsFocusActive: bool,
  draftId?: string,
  isDirty: bool,
  loadedMediaMap?: Map.t<string, string>,
  originalLocalRefs?: Set.t<string>,
  thread: thread,
}

type initialVideo = {uri: string, width: float, height: float}
type initialImage = {uri: string, width: float, height: float, altText?: string}

type interactionSettings = BskyPreferences.postInteractionSettings

type initialOptions = {
  initText: Nullable.t<string>,
  initTopic?: topic,
  initMention: Nullable.t<string>,
  initImageUris: Nullable.t<array<initialImage>>,
  initQuoteUri: Nullable.t<string>,
  initInteractionSettings: Nullable.t<interactionSettings>,
}

@tag("type")
type postAction =
  | @as("update_richtext") UpdateRichtext({richtext: RichText.t})
  | @as("update_topic") UpdateTopic({topic: option<topic>})
  | @as("update_labels") UpdateLabels({labels: array<string>})
  | @as("embed_add_images") EmbedAddImages({images: array<image>})
  | @as("embed_update_image") EmbedUpdateImage({image: image})
  | @as("embed_remove_image") EmbedRemoveImage({image: image})
  | @as("embed_add_video")
  EmbedAddVideo({
      asset: Video.asset,
      abortController: Abort.controller,
      telemetry: VideoTelemetry.telemetry,
    })
  | @as("embed_remove_video") EmbedRemoveVideo({})
  | @as("embed_update_video") EmbedUpdateVideo({videoAction: Video.action})
  | @as("embed_add_uri") EmbedAddUri({uri: string})
  | @as("embed_remove_quote") EmbedRemoveQuote({})
  | @as("embed_remove_link") EmbedRemoveLink({})
  | @as("embed_add_gif") EmbedAddGif({gif: GifPickerTypes.gif})
  | @as("embed_update_gif") EmbedUpdateGif({alt: string})
  | @as("embed_remove_gif") EmbedRemoveGif({})
  | @as("poll_add") PollAdd({})
  | @as("poll_remove") PollRemove({})
  | @as("poll_add_option") PollAddOption({})
  | @as("poll_remove_option") PollRemoveOption({optionId: string})
  | @as("poll_update_option") PollUpdateOption({optionId: string, text: string})
  | @as("poll_reorder_options") PollReorderOptions({optionIds: array<string>})
  | @as("poll_set_end") PollSetEnd({end: PollState.pollEnd})
  | @as("poll_set_theme") PollSetTheme({theme: PollThemes.theme})

@tag("type")
type action =
  | @as("update_postgate") UpdatePostgate({postgate: postgate})
  | @as("update_threadgate") UpdateThreadgate({threadgate: array<allowSetting>})
  | @as("update_post") UpdatePost({postId: string, postAction: postAction})
  | @as("add_post") AddPost({})
  | @as("remove_post") RemovePost({postId: string})
  | @as("focus_post") FocusPost({postId: string})
  | @as("restore_from_draft")
  RestoreFromDraft({
      draftId: string,
      posts: array<post>,
      threadgateAllow: option<rules>,
      postgateEmbeddingRules: option<rules>,
      loadedMedia: Map.t<string, string>,
      originalLocalRefs: Set.t<string>,
    })
  | @as("clear") Clear({initInteractionSettings: Nullable.t<interactionSettings>})
  | @as("mark_saved") MarkSaved({draftId: string})
