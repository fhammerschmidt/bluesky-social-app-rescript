// SDK instances keep their native identity and methods.
type t
type unicodeString
type feature
type segment
type index = {mutable byteStart: float, mutable byteEnd: float}
type facet = {index: index, features: array<feature>}
type props = {text: string, facets: option<array<facet>>}
@module("@bsky/sdk/richtext") @new external make: props => t = "RichText"
@get external text: t => string = "text"
@get @return(nullable) external facets: t => option<array<facet>> = "facets"
@set external setFacets: (t, array<facet>) => unit = "facets"
@get external unicodeText: t => unicodeString = "unicodeText"
@send external clone: t => t = "clone"
@send external segments: t => Iterable.t<segment> = "segments"
@get external segmentText: segment => string = "text"
@get @return(nullable) external segmentLink: segment => option<feature> = "link"
@send external insert: (t, float, string) => t = "insert"
@send external delete: (t, float, float) => t = "delete"
@module("@bsky/sdk/richtext") @new external unicode: string => unicodeString = "UnicodeString"
@get external utf16: unicodeString => string = "utf16"
@get external length: unicodeString => float = "length"
@send external slice: (unicodeString, float, float) => string = "slice"
type textProps = {text: string}
@module("@bsky/sdk/richtext") @new external makeText: textProps => t = "RichText"
@send external detectFacetsWithoutResolution: t => unit = "detectFacetsWithoutResolution"
@send external sliceFrom: (unicodeString, float) => string = "slice"
type mention = {did: string}
@get @return(nullable) external segmentMention: segment => option<mention> = "mention"
@send external segmentsIterator: t => Iterator.t<segment, unit, unknown> = "segments"

@get external textLength: t => int = "length"
@get external segmentFacet: segment => Nullable.t<facet> = "facet"

// Use the SDK's actual regex objects; URL and tag scans share their native
// lastIndex state, while callers can construct an isolated cashtag regexp.
@module("@bsky/sdk/richtext") external urlRegex: RegExp.t = "URL_REGEX"
@module("@bsky/sdk/richtext") external tagRegex: RegExp.t = "TAG_REGEX"
@module("@bsky/sdk/richtext") external cashtagRegex: RegExp.t = "CASHTAG_REGEX"

@module("@bsky/sdk/richtext")
external trailingPunctuationRegex: RegExp.t = "TRAILING_PUNCTUATION_REGEX"

@get external graphemeLength: t => int = "graphemeLength"

// A concrete SDK instance cannot be mistaken for a function-valued updater.
@module("react")
external useLazyState: (unit => t) => (t, t => unit) = "useState"

@get
external feedDescriptionFacets: RescriptAtproto.FeedView.t => Nullable.t<array<facet>> =
  "descriptionFacets"

@get
external listDescriptionFacets: RescriptAtproto.Graph.listView => Nullable.t<array<facet>> =
  "descriptionFacets"

@send external detectFacets: (t, RescriptAtproto.Client.t) => promise<unknown> = "detectFacets"

type link = {uri: string}
type tag = {tag: string}
@get external segmentLinkRaw: segment => Nullable.t<link> = "link"
@get external segmentMentionRaw: segment => Nullable.t<mention> = "mention"
@get external segmentTagRaw: segment => Nullable.t<tag> = "tag"
@get external facetsRaw: t => Nullable.t<array<facet>> = "facets"

// The public renderer accepts strings and SDK instances. Its runtime check
// must distinguish an actual SDK instance from a foreign object as well.
@module("@bsky/sdk/richtext") @instanceOf("RichText")
type instance = private t

type richText = t

@unboxed type value = Rich(instance) | Text(string)
// Native SDK values already have the instance representation of this union.
external valueOfRichText: t => value = "%identity"

module TextInput = {
  @unboxed type t = Instance(instance) | TextValue(string) | Other(dict<unknown>)
  type props = {text: t}
  @module("@bsky/sdk/richtext") @new external make: props => richText = "RichText"
}

type constructionOptions = {cleanNewlines: bool}

@module("@bsky/sdk/richtext") @new
external makeTextWithOptions: (textProps, constructionOptions) => t = "RichText"

@get external unicodeGraphemeLength: unicodeString => float = "graphemeLength"
@send external segmentIsLink: segment => bool = "isLink"
@send external segmentIsMention: segment => bool = "isMention"
@send external segmentIsTag: segment => bool = "isTag"

@get external featureDid: feature => option<string> = "did"

@val @scope("Object")
external copyFeatureWithDid: (@as(json`{}`) _, feature, {did: string}) => feature = "assign"

@val @scope("Object")
external copyFacetWithFeatures: (@as(json`{}`) _, facet, {features: array<feature>}) => facet =
  "assign"
