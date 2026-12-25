type reason

type props = {
  reason: reason,
  moderation?: Bindings.ProfileModeration.decision,
  onOpenReposter?: unit => unit,
}

let \"PostFeedReason": React.component<props>
let make: React.component<props>
