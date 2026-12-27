// app.bsky.unspecced.defs.TrendView, keeping the complete open SDK record.
type t = {
  link: string,
  displayName: string,
  description: Nullable.t<string>,
  postCount: float,
  actors: array<ProfileModeration.view>,
}

@get external topic: t => string = "topic"
@get external category: t => Nullable.t<string> = "category"

@get external displayNameNullable: t => Nullable.t<string> = "displayName"
