let editWindowMs: float
let minAccountAgeMs: float
type indexedPost = {indexedAt: string}

@tag("eligible")
type eligibility =
  | @as(true) Eligible({})
  | @as(false) TooNew({daysLeft: float})

type postRecord = {
  text: string,
  facets: option<array<SdkRichText.facet>>,
  embed: Nullable.t<LexiconBindings.recordEmbed>,
  labels: Nullable.t<LexiconBindings.labelSet>,
}

type postView = {embed: Nullable.t<LexiconBindings.viewEmbed>}
type editableImage = {alt: string, thumb: string, width: float, height: float}
type selfLabel = [#sexual | #nudity | #porn | #"graphic-media"]
let getEditTimeRemaining: (indexedPost, option<float>) => float
let getEditTimeRemainingForPost: (RescriptAtproto.PostView.t, option<float>) => float
let formatTimeRemaining: float => string
let getAccountEditEligibility: (option<string>, option<float>) => eligibility
let getEditableText: postRecord => string
let getEditableImages: (postView, postRecord) => array<editableImage>

let withImageAltText: (
  Nullable.t<LexiconBindings.recordEmbed>,
  array<string>,
) => Nullable.t<LexiconBindings.recordEmbed>

let withViewImageAltText: (
  Nullable.t<LexiconBindings.viewEmbed>,
  array<string>,
) => Nullable.t<LexiconBindings.viewEmbed>

let canAddSelfLabels: postRecord => bool
let getSelfLabels: postRecord => array<selfLabel>
let withAddedSelfLabels: (postRecord, array<selfLabel>) => Nullable.t<LexiconBindings.labelSet>
