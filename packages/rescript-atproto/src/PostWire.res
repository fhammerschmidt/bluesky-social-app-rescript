// Outbound ATProto records. Keep the actual $type tags and native blob refs.
type strongRef = DraftWire.strongRef
type reply = {root: strongRef, parent: strongRef}
type aspectRatio = {width: float, height: float}
type image = {image: BlobRef.t, alt: Nullable.t<string>, aspectRatio: aspectRatio}

type galleryImage = {
  @as("$type") tag: [#"app.bsky.embed.gallery#image"],
  image: BlobRef.t,
  alt: Nullable.t<string>,
  aspectRatio: aspectRatio,
}

type caption = {lang: string, file: BlobRef.t}

type externalData = {
  uri: string,
  title: string,
  description: string,
  thumb?: BlobRef.t,
  associatedRefs?: unknown,
  creator?: string,
}

@tag("$type")
type media =
  | @as("app.bsky.embed.images") Images({images: array<image>})
  | @as("app.bsky.embed.gallery") Gallery({items: array<galleryImage>})
  | @as("app.bsky.embed.video")
  Video({
      video: BlobRef.t,
      alt: option<string>,
      captions: option<array<caption>>,
      aspectRatio: option<aspectRatio>,
      presentation: [#gif | #default],
    })
  | @as("app.bsky.embed.external") External({@as("external") data: externalData})

type recordEmbed = {@as("$type") tag: [#"app.bsky.embed.record"], record: strongRef}

@tag("$type")
type embed =
  | ...media
  | @as("app.bsky.embed.record") Record({record: strongRef})
  | @as("app.bsky.embed.recordWithMedia") RecordWithMedia({record: recordEmbed, media: media})

type label = {val: string}
type selfLabels = {@as("$type") tag: [#"com.atproto.label.defs#selfLabels"], values: array<label>}

type post<'facet> = {
  @as("$type") tag: [#"app.bsky.feed.post"],
  createdAt: string,
  text: string,
  facets: Nullable.t<array<'facet>>,
  topic: option<DraftWire.topic>,
  reply: option<reply>,
  embed: option<embed>,
  langs: option<array<string>>,
  labels: option<selfLabels>,
}

@tag("collection")
type write<'facet, 'threadgate> =
  | @as("app.bsky.feed.post")
  Post({
      @as("$type") tag: [#"com.atproto.repo.applyWrites#create"],
      rkey: string,
      value: post<'facet>,
    })
  | @as("app.bsky.feed.threadgate")
  Threadgate({
      @as("$type") tag: [#"com.atproto.repo.applyWrites#create"],
      rkey: string,
      value: 'threadgate,
    })
  | @as("app.bsky.feed.postgate")
  Postgate({
      @as("$type") tag: [#"com.atproto.repo.applyWrites#create"],
      rkey: string,
      value: dict<unknown>,
    })
