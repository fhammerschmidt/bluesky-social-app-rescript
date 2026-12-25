type result = {
  header: Bindings.Lingui.descriptor,
  blockHeader: Bindings.Lingui.descriptor,
  date: Nullable.t<string>,
  appealResolved: bool,
  appealSummary: Bindings.Lingui.descriptor,
}

let getNoticeLabels: InboxModerationTypes.detail => result
