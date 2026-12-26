open ThreadQueryModel

type view = [#tree | #linear]

type options = {
  threadgateHiddenReplies: Set.t<string>,
  moderationOpts: ProfileModeration.options,
  view: view,
  skipModerationHandling: Nullable.t<bool>,
}

type result = {
  threadItems: array<ThreadQueryViews.row>,
  otherThreadItems: array<ThreadQueryViews.row>,
}

let sortAndAnnotateThreadItems: (array<apiItem>, options) => result
let getBranch: (array<apiItem>, float, float) => ThreadQueryAssembly.branch
let buildThread: ThreadQueryAssembly.buildInput => array<ThreadQueryViews.row>
