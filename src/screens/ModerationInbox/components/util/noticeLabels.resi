type result = {
  header: Lingui.descriptor,
  blockHeader: Lingui.descriptor,
  date: Nullable.t<string>,
  appealResolved: bool,
  appealSummary: Lingui.descriptor,
}

let getNoticeLabels: InboxModerationTypes.detail => result
