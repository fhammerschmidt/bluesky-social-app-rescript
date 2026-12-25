type options = {authorName?: string, starterPackName?: string}

let getReportSubjectLabel: (
  InboxModerationTypes.subject,
  option<options>,
) => Bindings.Lingui.descriptor
