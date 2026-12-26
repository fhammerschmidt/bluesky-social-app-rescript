open ThreadQueryModel

type options = {
  threadgateHiddenReplies: Set.t<string>,
  moderationOpts: ProfileModeration.options,
  skipModerationHandling: Nullable.t<bool>,
}

type collected = {
  threadItems: array<ThreadQueryViews.row>,
  otherThreadItems: array<ThreadQueryViews.row>,
  metadatas: Map.t<string, metadata>,
}

let collectThreadRows: (array<apiItem>, options) => collected
