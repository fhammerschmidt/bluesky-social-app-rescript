type interaction = {
  item: Nullable.t<RescriptAtproto.Identifiers.uriString>,
  event: Nullable.t<string>,
  feedContext: Nullable.t<string>,
  reqId: Nullable.t<string>,
  payload?: unknown,
}

type queue = {
  isAllowed: interaction => bool,
  enqueue: (interaction, bool) => unit,
  flush: unit => unit,
  attach: unit => unit,
  detach: unit => unit,
}

type stats = {
  mutable clickthroughCount: float,
  mutable engagedCount: float,
  mutable seenCount: float,
}

let \"FEEDBACK_FEEDS": array<string>
let \"THIRD_PARTY_ALLOWED_INTERACTIONS": Set.t<Nullable.t<string>>
let isDiscoverFeed: Nullable.t<string> => bool
let isTrendingFeed: Nullable.t<string> => bool
let isInteractionAllowed: (string, interaction, unit => bool) => bool
let create: (~isAllowed: interaction => bool, ~send: array<interaction> => unit) => queue
let createStats: unit => stats
let aggregate: (stats, array<interaction>) => unit
