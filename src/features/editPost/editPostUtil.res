module Lex = LexiconBindings
let editWindowMs = 5.0 *. 60000.0
let minAccountAgeMs = 7.0 *. 24.0 *. 60.0 *. 60000.0
let dayMs = 24.0 *. 60.0 *. 60000.0

let currentTime = now =>
  switch now {
  | Some(now) => now
  | None => Date.now()
  }

type indexedPost = {indexedAt: string}

let editTimeRemaining = (now, indexedAt) => {
  let postedAt = Date.fromString(indexedAt)->Date.getTime
  if Float.isNaN(postedAt) {
    0.0
  } else {
    Math.max(0.0, postedAt +. editWindowMs -. now)
  }
}

let getEditTimeRemaining = (post: indexedPost, now) => {
  let now = currentTime(now)
  editTimeRemaining(now, post.indexedAt)
}

let getEditTimeRemainingForPost = (post, now) => {
  let now = currentTime(now)
  editTimeRemaining(now, RescriptAtproto.PostView.indexedAt(post))
}

let formatTimeRemaining = ms => {
  let totalSeconds = Math.max(0.0, Math.ceil(ms /. 1000.0))
  let minutes = Math.floor(totalSeconds /. 60.0)
  let seconds = Float.mod(totalSeconds, 60.0)
  `${minutes->Float.toString}:${seconds->Float.toString->String.padStart(2, "0")}`
}

@tag("eligible")
type eligibility =
  | @as(true) Eligible({})
  | @as(false) TooNew({daysLeft: float})

let getAccountEditEligibility = (accountCreatedAt, now): eligibility => {
  let now = currentTime(now)
  switch accountCreatedAt {
  | Some(createdAt) if JsValue.isTruthy(createdAt) =>
    let createdAt = Date.fromString(createdAt)->Date.getTime
    if Float.isNaN(createdAt) {
      Eligible({})
    } else {
      let remaining = createdAt +. minAccountAgeMs -. now
      if remaining <= 0.0 {
        Eligible({})
      } else {
        TooNew({daysLeft: Math.ceil(remaining /. dayMs)})
      }
    }
  | _ => Eligible({})
  }
}

type postRecord = {
  text: string,
  facets: option<array<SdkRichText.facet>>,
  embed: Nullable.t<Lex.recordEmbed>,
  labels: Nullable.t<Lex.labelSet>,
}

type postView = {embed: Nullable.t<Lex.viewEmbed>}
type editableImage = {alt: string, thumb: string, width: float, height: float}

let getEditableText = (record: postRecord) =>
  RichTextHelpers.richTextToString(
    SdkRichText.make({text: record.text, facets: record.facets}),
    false,
  )

let hasAlt = (item: Lex.mediaItem) => typeof(item.alt) == #string
// The original lexicon image type requires alt; this native field read also
// preserves the original behavior for structurally incomplete records.
@get external textAlt: Lex.mediaItem => string = "alt"
// Lexicon records are open JavaScript objects. Native dict spread copies
// all enumerable string/symbol fields, unlike a closed ReScript record copy.
// The only casts are representation-preserving views at this boundary, and
// each typed helper below updates a field of the correct schema type.
external objectView: 'a => dict<unknown> = "%identity"
external valueView: 'a => unknown = "%identity"
external closeObject: dict<unknown> => 'a = "%identity"

let setAlt = (item: Lex.mediaItem, alt: string): Lex.mediaItem =>
  closeObject(dict{...objectView(item), "alt": valueView(alt)})

let setAlts = (items: array<Lex.mediaItem>, alts) => {
  let i = ref(0)
  items->Array.map(item => {
    if !hasAlt(item) {
      item
    } else {
      let alt = alts[i.contents]
      i := i.contents + 1
      switch alt {
      | None => item
      | Some(alt) => setAlt(item, alt)
      }
    }
  })
}

let getRecordMedia = embed =>
  switch Lex.asType(Lex.recordWithMedia, embed) {
  | Nullable.Value(record) => record.media
  | _ => embed
  }

let getViewMedia = embed =>
  switch Lex.asType(Lex.recordWithMediaView, embed) {
  | Nullable.Value(record) => record.media
  | _ => embed
  }

let getRecordImages = embed => {
  let media = getRecordMedia(embed)
  switch Lex.asType(Lex.images, media) {
  | Nullable.Value(media) => media.images
  | _ =>
    switch Lex.asType(Lex.gallery, media) {
    | Nullable.Value(media) => media.items->Array.filter(hasAlt)
    | _ => []
    }
  }
}

let getViewImages = embed => {
  let media = getViewMedia(embed)
  switch Lex.asType(Lex.imagesView, media) {
  | Nullable.Value(media) => media.images
  | _ =>
    switch Lex.asType(Lex.galleryView, media) {
    | Nullable.Value(media) =>
      media.items->Array.flatMap(item =>
        switch Lex.asType(Lex.galleryViewImage, item) {
        | Nullable.Value(item) => [
            {
              Lex.thumb: item.thumbnail,
              aspectRatio: item.aspectRatio,
              alt: None,
              thumbnail: Nullable.undefined,
            },
          ]
        | _ => []
        }
      )
    | _ => []
    }
  }
}

@get_index external viewAt: (array<Lex.mediaItem>, int) => Nullable.t<Lex.mediaItem> = ""

let getEditableImages = (post: postView, record: postRecord) => {
  let views = getViewImages(post.embed)
  getRecordImages(record.embed)->Array.mapWithIndex((image, i) => {
    let view = views->viewAt(i)
    let alt = image->textAlt
    switch view {
    | Nullable.Value(view) => {
        alt,
        thumb: view.thumb->Nullable.getOr(""),
        width: switch view.aspectRatio {
        | Nullable.Value(aspect) => aspect.width->Nullable.getOr(1.0)
        | _ => 1.0
        },
        height: switch view.aspectRatio {
        | Nullable.Value(aspect) => aspect.height->Nullable.getOr(1.0)
        | _ => 1.0
        },
      }
    | _ => {alt, thumb: "", width: 1.0, height: 1.0}
    }
  })
}

// These conversions widen schema-checked spread copies back to the original
// opaque, open embed union. Native spread keeps every unknown property.
external recordImagesToEmbed: Lex.imagesMedia => Lex.recordEmbed = "%identity"
external recordGalleryToEmbed: Lex.galleryMedia => Lex.recordEmbed = "%identity"
external recordWithMediaToEmbed: Lex.recordWithMedia => Lex.recordEmbed = "%identity"
external viewImagesToEmbed: Lex.imagesMedia => Lex.viewEmbed = "%identity"
external viewGalleryToEmbed: Lex.galleryMedia => Lex.viewEmbed = "%identity"
external viewWithMediaToEmbed: Lex.viewWithMedia => Lex.viewEmbed = "%identity"

let updateImages = (images: Lex.imagesMedia, alts): Lex.imagesMedia =>
  closeObject(dict{...objectView(images), "images": valueView(setAlts(images.images, alts))})

let updateGallery = (gallery: Lex.galleryMedia, alts): Lex.galleryMedia =>
  closeObject(dict{...objectView(gallery), "items": valueView(setAlts(gallery.items, alts))})

let updateRecordMedia = (record: Lex.recordWithMedia, media): Lex.recordWithMedia =>
  closeObject(dict{...objectView(record), "media": valueView(media)})

let updateViewMedia = (record: Lex.viewWithMedia, media): Lex.viewWithMedia =>
  closeObject(dict{...objectView(record), "media": valueView(media)})

let withImageAltText = (embed, alts) => {
  let media = getRecordMedia(embed)
  let next = switch Lex.asType(Lex.images, media) {
  | Nullable.Value(images) => Nullable.make(recordImagesToEmbed(updateImages(images, alts)))
  | _ =>
    switch Lex.asType(Lex.gallery, media) {
    | Nullable.Value(gallery) => Nullable.make(recordGalleryToEmbed(updateGallery(gallery, alts)))
    | _ => media
    }
  }
  if next === media {
    embed
  } else {
    switch Lex.asType(Lex.recordWithMedia, embed) {
    | Nullable.Value(record) =>
      Nullable.make(recordWithMediaToEmbed(updateRecordMedia(record, next)))
    | _ => next
    }
  }
}

let withViewImageAltText = (embed, alts) => {
  let media = getViewMedia(embed)
  let next = switch Lex.asType(Lex.imagesView, media) {
  | Nullable.Value(images) => Nullable.make(viewImagesToEmbed(updateImages(images, alts)))
  | _ =>
    switch Lex.asType(Lex.galleryView, media) {
    | Nullable.Value(gallery) => Nullable.make(viewGalleryToEmbed(updateGallery(gallery, alts)))
    | _ => media
    }
  }
  if next === media {
    embed
  } else {
    switch Lex.asType(Lex.recordWithMediaView, embed) {
    | Nullable.Value(record) => Nullable.make(viewWithMediaToEmbed(updateViewMedia(record, next)))
    | _ => next
    }
  }
}

let canAddSelfLabels = (record: postRecord) => {
  if JsValue.isTruthy(record.labels) && !Lex.matches(Lex.selfLabels, record.labels) {
    false
  } else {
    let media = getRecordMedia(record.embed)
    Lex.isType(Lex.images, media) ||
    Lex.isType(Lex.gallery, media) ||
    Lex.isType(Lex.video, media) ||
    Lex.isType(Lex.externalEmbed, media)
  }
}

type selfLabel = [#sexual | #nudity | #porn | #"graphic-media"]
let selfLabels = Moderation.\"SELF_LABELS"
let selfLabelToString = (label: selfLabel) => (label :> string)

let getSelfLabels = (record: postRecord) =>
  switch Lex.asMatch(Lex.selfLabels, record.labels) {
  | Nullable.Value(labels) =>
    labels.values
    ->Array.map(label => label.val)
    ->Array.filterMap(val => selfLabels->Array.find(label => selfLabelToString(label) === val))
  | _ => []
  }

external labelSetOfSelfLabels: Lex.selfLabels => Lex.labelSet = "%identity"

let withAddedSelfLabels = (record: postRecord, labels: array<selfLabel>) => {
  let existing = switch Lex.asMatch(Lex.selfLabels, record.labels) {
  | Nullable.Value(labels) => labels.values
  | _ => []
  }
  let vals = existing->Array.map(label => label.val)->Set.fromArray
  let added = labels->Array.filter(val => !(vals->Set.has(val->selfLabelToString)))
  if added->Array.length == 0 {
    record.labels
  } else {
    Nullable.make(
      labelSetOfSelfLabels({
        tag: "com.atproto.label.defs#selfLabels",
        values: existing->Array.concat(added->Array.map(val => {Lex.val: val->selfLabelToString})),
      }),
    )
  }
}
