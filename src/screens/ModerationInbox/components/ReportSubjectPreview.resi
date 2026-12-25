type props = {
  report: BskyRecordSnapshot.report,
  enforcement: Nullable.t<InboxModerationTypes.enforcement>,
  allowOwnRecordSnapshot?: bool,
  allowReportRecordSnapshot?: bool,
}

let \"ReportSubjectPreview": React.component<props>
let make: React.component<props>
