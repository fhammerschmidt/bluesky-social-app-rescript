// App-generated Lexicon validators retain the original schema-checked objects;
// only their typed projections needed by the inbox previews are declared here.
module Schema = LexiconBindings

type strongRef = Bindings.SdkModeration.strongRef
type reply = {parent: strongRef}

type post = {
  reply: Nullable.t<reply>,
  text: string,
  facets: Nullable.t<array<Bindings.RichText.facet>>,
  tags: Nullable.t<array<string>>,
  langs: Nullable.t<array<string>>,
  createdAt: string,
  labels: unknown,
  embed: unknown,
}

type feed = {
  displayName: string,
  description: Nullable.t<string>,
  createdAt: string,
  labels: unknown,
}

type listRecord = {
  name: string,
  description: Nullable.t<string>,
  createdAt: string,
  labels: unknown,
}

@module("#/lexicons") @scope(("app", "bsky", "feed")) external post: Schema.schema<post> = "post"

@module("#/lexicons") @scope(("app", "bsky", "feed"))
external feed: Schema.schema<feed> = "generator"

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external listRecord: Schema.schema<listRecord> = "list"

@module("#/lexicons") @scope(("com", "atproto", "repo"))
external strongRef: Schema.schema<strongRef> = "strongRef"

@module("#/lexicons") @scope(("app", "bsky", "actor", "status", "live"))
external liveValue: string = "value"

type titledRecord = {title: string, description: Nullable.t<string>, labels: unknown}
type namedRecord = {name: string, description: Nullable.t<string>, labels: unknown}
type liveRecord = {title: string}

@module("#/lexicons") @scope(("site", "standard"))
external document: Schema.schema<titledRecord> = "document"

@module("#/lexicons") @scope(("site", "standard"))
external publication: Schema.schema<namedRecord> = "publication"

@module("#/lexicons") @scope(("social", "grain"))
external gallery: Schema.schema<titledRecord> = "gallery"

@module("#/lexicons") @scope(("place", "stream"))
external livestream: Schema.schema<liveRecord> = "livestream"

let selfLabels = labels =>
  switch Schema.asMatch(Schema.selfLabels, labels) {
  | Nullable.Value(labels) => Nullable.make(labels.values)
  | _ => Nullable.undefined
  }
