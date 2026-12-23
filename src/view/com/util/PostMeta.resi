type props = {
  author: Bindings.ProfileModeration.view,
  moderation: Nullable.t<Bindings.ProfileModeration.decision>,
  postHref: string,
  postUri: string,
  timestamp: string,
  editedAt?: string,
  topic?: string,
  linkDisabled?: bool,
  showAvatar?: bool,
  avatarSize?: float,
  onOpenAuthor?: unit => unit,
  style?: Bindings.NativeStyle.t,
}

let \"PostMeta": React.component<props>
let make: React.component<props>
