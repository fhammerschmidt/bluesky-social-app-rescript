module PostView = RescriptAtproto.PostView
module Lexicon = LexiconBindings
module Style = Bindings.NativeStyle

type postRecord = {embed: unknown, text: string}

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external postSchema: Lexicon.schema<postRecord> = "post"

@get external validatedRecord: PostView.t => postRecord = "record"

// Narrow media projections are used only after the actual SDK discriminator check.
@get external imageItems: Nullable.t<Lexicon.recordEmbed> => array<Lexicon.mediaItem> = "images"
@get external galleryItems: Nullable.t<Lexicon.recordEmbed> => array<Lexicon.mediaItem> = "items"

type props = {
  post: PostView.t,
  modui: Bindings.ProfileModeration.ui,
  additionalCauses?: array<UseModerationCauseDescription.cause>,
}

let \"POST_META_NO_CONTENT_OFFSET" = Style.Object(
  dict{"paddingTop": Bindings.JsValue.toUnknown(10)},
)

let \"POST_EMBED_NO_CONTENT_OFFSET" = Style.Object(
  dict{"paddingTop": Bindings.JsValue.toUnknown(6)},
)

let galleryOffsetRequired = (post, enabled) => {
  let embed = validatedRecord(post).embed
  let (images, gallery, recordWithMedia) = if Bindings.JsValue.isTruthy(embed) {
    (
      Lexicon.asType(Lexicon.images, embed),
      Lexicon.asType(Lexicon.gallery, embed),
      Lexicon.asType(Lexicon.recordWithMedia, embed),
    )
  } else {
    (Nullable.undefined, Nullable.undefined, Nullable.undefined)
  }
  let? Some(hasImages) = switch images {
  | Nullable.Value(images) => enabled && images.images->Array.length !== 1 ? Some(true) : None
  | _ => Some(false)
  }
  let? Some(hasImages) = switch gallery {
  | Nullable.Value(gallery) => gallery.items->Bindings.JsArray.rawLength <= 1. ? None : Some(true)
  | _ => Some(hasImages)
  }
  switch recordWithMedia {
  | Nullable.Value(embed) =>
    let? Some(hasImages) = if Lexicon.isType(Lexicon.images, embed.media) {
      enabled && imageItems(embed.media)->Array.length !== 1 ? Some(true) : None
    } else {
      Some(hasImages)
    }
    if Lexicon.isType(Lexicon.gallery, embed.media) {
      galleryItems(embed.media)->Bindings.JsArray.rawLength <= 1. ? None : Some(true)
    } else {
      Some(hasImages)
    }
  | _ => Some(hasImages)
  }
}

@get external postRaw: props => PostView.t = "post"
@get external moduiRaw: props => Bindings.ProfileModeration.ui = "modui"

@get
external additionalCausesRaw: props => Nullable.t<array<UseModerationCauseDescription.cause>> =
  "additionalCauses"

let maybeApplyGalleryOffsetStyles = (placement, props: props) => {
  let post = postRaw(props)
  let modui = moduiRaw(props)
  let additionalCauses = additionalCausesRaw(props)
  if !Lexicon.isType(postSchema, PostView.record(post)) {
    Style.Undefined
  } else {
    // Legacy images require the gate; multi-item galleries always expand.
    let enabled =
      FeatureBindings.features->FeatureBindings.isOn(FeatureBindings.postGalleryEmbedEnable)
    switch galleryOffsetRequired(post, enabled) {
    | None | Some(false) => Style.Undefined
    | Some(true) =>
      let hasLabels =
        Bindings.JsValue.isTruthy(Bindings.ProfileModeration.alert(modui)) &&
        Moderation.alerts(modui)
        ->Bindings.JsArray.filterWithSource(Moderation.unique)
        ->Bindings.JsArray.rawLength > 0.
      let hasLabels = if Moderation.inform(modui) {
        hasLabels ||
        Moderation.informs(modui)
        ->Bindings.JsArray.filterWithSource(Moderation.unique)
        ->Bindings.JsArray.rawLength > 0.
      } else {
        hasLabels
      }
      let hasLabels = switch additionalCauses {
      | Nullable.Value(causes) => Bindings.JsValue.isTruthy(causes->Array.length) || hasLabels
      | _ => hasLabels
      }
      if !Bindings.JsValue.isTruthy(validatedRecord(post).text) && !hasLabels {
        if placement === #meta {
          \"POST_META_NO_CONTENT_OFFSET"
        } else {
          \"POST_EMBED_NO_CONTENT_OFFSET"
        }
      } else {
        Style.Object(dict{})
      }
    }
  }
}
