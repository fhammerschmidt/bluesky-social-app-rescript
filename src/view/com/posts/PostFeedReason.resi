type reason = FeedApiTypes.reason

type props = {
  reason: reason,
  moderation?: ProfileModeration.decision,
  onOpenReposter?: unit => unit,
}

let \"PostFeedReason": React.component<props>
let make: React.component<props>
