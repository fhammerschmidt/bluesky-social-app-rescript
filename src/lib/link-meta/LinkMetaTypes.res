type likelyType = int

// Preserve the public TypeScript numeric enum's bidirectional object.
type likelyTypes = {
  @as("HTML") html: likelyType,
  @as("0") htmlName: string,
  @as("Text") text: likelyType,
  @as("1") textName: string,
  @as("Image") image: likelyType,
  @as("2") imageName: string,
  @as("Video") video: likelyType,
  @as("3") videoName: string,
  @as("Audio") audio: likelyType,
  @as("4") audioName: string,
  @as("AtpData") atpData: likelyType,
  @as("5") atpDataName: string,
  @as("Other") other: likelyType,
  @as("6") otherName: string,
}

type meta = {
  error?: string,
  likelyType: likelyType,
  mutable url: string,
  title?: string,
  description?: string,
  image?: string,
  author?: string,
  associatedRefs?: unknown,
  view?: unknown,
  data?: unknown,
}

type proxyBody = {
  error: string,
  url: string,
  title: Nullable.t<string>,
  description: Nullable.t<string>,
  image: Nullable.t<string>,
  author: Nullable.t<string>,
  associated_refs: unknown,
  view: unknown,
  external_view: unknown,
  data: unknown,
}

@get external rawImage: meta => Nullable.t<string> = "image"
@get external rawTitle: meta => Nullable.t<string> = "title"
@get external rawDescription: meta => Nullable.t<string> = "description"

// Proxy results are open native records. Assignment always creates each key,
// including explicitly undefined and null values just as in the original.
@set external setError: (meta, string) => unit = "error"
@set external setTitle: (meta, Nullable.t<string>) => unit = "title"
@set external setDescription: (meta, Nullable.t<string>) => unit = "description"
@set external setImage: (meta, Nullable.t<string>) => unit = "image"
@set external setAuthor: (meta, Nullable.t<string>) => unit = "author"
@set external setAssociatedRefs: (meta, unknown) => unit = "associatedRefs"
@set external setView: (meta, unknown) => unit = "view"
@set external setData: (meta, unknown) => unit = "data"
@module("#/lib/constants") external proxy: string => string = "LINK_META_PROXY"
