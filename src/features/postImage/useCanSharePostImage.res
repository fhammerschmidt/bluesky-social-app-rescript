@get external postImageEnable: PostUi.features => string = "PostImageEnable"
@module("#/env") external isNative: bool = "IS_NATIVE"

let getQuotedRecord = post => {
  let embed = post->RescriptAtproto.PostView.embed
  let record = switch LexiconBindings.asType(LexiconBindings.quoteEnvelope, embed) {
  | Nullable.Value(embed) => embed.record
  | _ =>
    switch LexiconBindings.asType(LexiconBindings.quoteWithMedia, embed) {
    | Nullable.Value(embed) => embed.record.record
    | _ => Bindings.JsValue.toUnknown(Nullable.undefined)
    }
  }
  LexiconBindings.asType(LexiconBindings.quotedRecord, record)
}

// The SDK record is an open native object. The original copies all own fields,
// including unknown fields, then overrides $type, record and embed.
external quoteObject: LexiconBindings.quotedRecord => dict<unknown> = "%identity"
external postView: dict<unknown> => RescriptAtproto.PostView.t = "%identity"

let getQuotedPostView = post =>
  switch getQuotedRecord(post) {
  | Nullable.Value(record) =>
    Nullable.make(
      postView(
        dict{
          ...quoteObject(record),
          "$type": Bindings.JsValue.toUnknown("app.bsky.feed.defs#postView"),
          "record": record->LexiconBindings.quoteValue,
          "embed": Bindings.JsValue.toUnknown(
            record->LexiconBindings.quoteEmbeds->Option.flatMap(embeds => embeds[0]),
          ),
        },
      ),
    )
  | _ => Nullable.undefined
  }

let getExternalView = post => {
  let embed = post->RescriptAtproto.PostView.embed
  let media = switch LexiconBindings.asType(LexiconBindings.quoteWithMedia, embed) {
  | Nullable.Value(embed) => embed.media
  | _ => embed
  }
  switch LexiconBindings.asType(LexiconBindings.shareExternalView, media) {
  | Nullable.Value(view) => Nullable.make(view.externalData)
  | _ => Nullable.undefined
  }
}

let isBlurred = (moderation, context) =>
  moderation->Bindings.ProfileModeration.ui(context)->Bindings.PostModeration.blur

// A captured image outlives moderation and logged-out visibility settings.
let isShareable = (post, moderationOpts) => {
  let isLoggedInOnly = switch post
  ->Bindings.PostModeration.author
  ->Bindings.ProfileModeration.labels {
  | Nullable.Value(labels) => labels->Array.some(label => label.value === "!no-unauthenticated")
  | _ => false
  }
  if isLoggedInOnly {
    false
  } else {
    let moderation = Bindings.PostModeration.moderatePost(post, moderationOpts)
    if (
      isBlurred(moderation, "contentList") ||
      isBlurred(moderation, "contentView") ||
      isBlurred(moderation, "contentMedia")
    ) {
      false
    } else {
      // Link cards can have labels not covered by moderatePost.
      switch getExternalView(post) {
      | Nullable.Value(externalView)
        if externalView
        ->Bindings.PostModeration.externalLabels
        ->Option.map(labels => labels->Array.length > 0)
        ->Option.getOr(false) =>
        let decision = Bindings.PostModeration.moderateExternal(externalView, moderationOpts)
        !(isBlurred(decision, "contentView") || isBlurred(decision, "contentMedia"))
      | _ => true
      }
    }
  }
}

// The quoted post itself needs its own moderation check: the quoting post only downgrades quote labels.
let canSharePostImage = (post, moderationOpts) => {
  let quoted = getQuotedPostView(post)
  isShareable(post, moderationOpts) &&
  switch quoted {
  | Nullable.Value(quoted) => isShareable(quoted, moderationOpts)
  | _ => true
  }
}

let useCanSharePostImage = post => {
  let ax = PostUi.useAnalytics()
  let moderationOpts = PostUi.useModerationOpts()
  switch moderationOpts {
  | Nullable.Value(moderationOpts) if isNative =>
    let features = ax->PostUi.features
    features->PostUi.enabled(features->postImageEnable) && canSharePostImage(post, moderationOpts)
  | _ => false
  }
}
