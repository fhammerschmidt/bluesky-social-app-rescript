let editWindowMs: float
let minAccountAgeMs: float
type indexedPost = {indexedAt: string}
type eligibility = {eligible: bool, daysLeft?: float}

type postRecord = {
  text: string,
  facets: option<array<Bindings.RichText.facet>>,
  embed: Nullable.t<LexiconBindings.recordEmbed>,
  labels: Nullable.t<LexiconBindings.labelSet>,
}

type postView = {embed: Nullable.t<LexiconBindings.viewEmbed>}
type editableImage = {alt: string, thumb: string, width: float, height: float}
type selfLabel = [#sexual | #nudity | #porn | #"graphic-media"]
let getEditTimeRemaining: (indexedPost, option<float>) => float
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
