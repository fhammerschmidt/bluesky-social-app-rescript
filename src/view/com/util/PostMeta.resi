type props = {
  author: ProfileModeration.view,
  moderation: Nullable.t<ProfileModeration.decision>,
  postHref: string,
  postUri: string,
  timestamp: string,
  editedAt?: string,
  topic?: string,
  linkDisabled?: bool,
  showAvatar?: bool,
  avatarSize?: float,
  onOpenAuthor?: unit => unit,
  style?: NativeStyle.t,
}

let \"PostMeta": React.component<props>
let make: React.component<props>
