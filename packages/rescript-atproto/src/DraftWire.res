// app.bsky.draft.defs wire records. Defs may omit their $type when embedded;
// gallery elements and policy rules are open lexicon unions.
type topic = {value: string}
type label = {@as("val") value: string}
type labelObject = {@as("$type") tag?: string, values?: array<label>}
@get external labelValues: labelObject => array<label> = "values"
type localRef = {@as("$type") tag?: string, path: string}
type image = {@as("$type") tag?: string, localRef: localRef, alt?: string}
type caption = {@as("$type") tag?: string, lang: string, content: string}

type video = {
  @as("$type") tag?: string,
  localRef: localRef,
  alt?: string,
  captions?: array<caption>,
}

type strongRef = {uri: string, cid: string}
type quote = {@as("$type") tag?: string, record: strongRef}
type externalEmbed = {@as("$type") tag?: string, uri: string}
type galleryItem = {@as("$type") tag?: string}
type gallery = {@as("$type") tag?: string, items: array<Nullable.t<galleryItem>>}
type rule = dict<unknown>

type post = {
  @as("$type") tag?: string,
  text: string,
  topic?: topic,
  labels?: labelObject,
  embedImages?: array<image>,
  embedVideos?: array<video>,
  embedGallery?: gallery,
  embedRecords?: array<quote>,
  embedExternals?: array<externalEmbed>,
}

type t = {
  @as("$type") tag?: string,
  deviceId: Nullable.t<string>,
  deviceName?: string,
  posts: array<post>,
  threadgateAllow?: array<rule>,
  postgateEmbeddingRules?: array<rule>,
  langs?: array<string>,
}

type view = {@as("$type") tag?: string, id: string, draft: t, createdAt: string, updatedAt: string}

@get external galleryLocalRef: galleryItem => localRef = "localRef"
@get external galleryAlt: galleryItem => option<string> = "alt"

let isGalleryImage = (item: galleryItem) =>
  typeof(item) == #object && item.tag === Some("app.bsky.draft.defs#draftEmbedImage")

let galleryImage = (item: Nullable.t<galleryItem>) =>
  switch item {
  | Nullable.Value(item) if isGalleryImage(item) =>
    Some(({tag: ?item.tag, localRef: galleryLocalRef(item), alt: ?galleryAlt(item)}: image))
  | _ => None
  }

@get external ruleTag: rule => string = "$type"
@get external ruleList: rule => string = "list"
