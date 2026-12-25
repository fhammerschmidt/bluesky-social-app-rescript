module Schema = LexiconBindings
module Post = RescriptAtproto.PostView
module Blob = RescriptAtproto.BlobRef
@get external imageBlob: Schema.mediaItem => Nullable.t<Blob.t> = "image"
@get external videoBlob: Schema.recordEmbed => Nullable.t<Blob.t> = "video"
type caption = {file: Nullable.t<Blob.t>}
@get external captions: Schema.recordEmbed => Nullable.t<array<caption>> = "captions"
type externalData = {thumb: Nullable.t<Blob.t>}
@get external externalData: Schema.recordEmbed => externalData = "external"

@module("#/lexicons") @scope(("app", "bsky", "embed", "gallery"))
external galleryImage: Schema.schema<Schema.mediaItem> = "image"

@get external editedAt: Post.t => Nullable.t<string> = "editedAt"
type matchKind = [#record | #embed]
let matchesBlob = (blob, subjectCid) => Blob.cidStringOptional(blob) === Some(subjectCid)

let matchesEmbed = (embed, subjectCid) =>
  switch Schema.asType(Schema.images, embed) {
  | Nullable.Value(images) =>
    images.images->Array.some(item => matchesBlob(imageBlob(item), subjectCid))
  | _ =>
    switch Schema.asType(Schema.video, embed) {
    | Nullable.Value(video) =>
      matchesBlob(videoBlob(video), subjectCid) ||
      captions(video)
      ->Nullable.toOption
      ->Option.map(captions =>
        captions->Array.some(caption => matchesBlob(caption.file, subjectCid))
      )
      ->Option.getOr(false)
    | _ =>
      switch Schema.asType(Schema.gallery, embed) {
      | Nullable.Value(gallery) =>
        gallery.items->Array.some(item =>
          switch Schema.asType(galleryImage, item) {
          | Nullable.Value(image) => matchesBlob(imageBlob(image), subjectCid)
          | _ => false
          }
        )
      | _ =>
        switch Schema.asType(Schema.externalEmbed, embed) {
        | Nullable.Value(value) => matchesBlob(externalData(value).thumb, subjectCid)
        | _ => false
        }
      }
    }
  }

let postCidMatch = (post, subjectCid) =>
  if Post.cid(post) == subjectCid {
    Some(#record)
  } else {
    let? Some(record) =
      Schema.asMatchWithOptions(
        InboxRecordSchemas.post,
        Post.record(post),
        {strict: false},
      )->Nullable.toOption
    let embed = switch Schema.asType(Schema.recordWithMedia, record.embed) {
    | Nullable.Value(embed) => Bindings.JsValue.toUnknown(embed.media)
    | _ => record.embed
    }
    matchesEmbed(embed, subjectCid) ? Some(#embed) : None
  }

let isEditedSinceReport = (post, subjectCid, reportRecord) =>
  Bindings.JsValue.isTruthy(editedAt(post)) &&
  Post.cid(post) != subjectCid &&
  Schema.matches(InboxRecordSchemas.post, reportRecord)
