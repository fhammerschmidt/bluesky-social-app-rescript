type props = {
  report: BskyRecordSnapshot.report,
  enforcement: Nullable.t<InboxModerationTypes.enforcement>,
  uri: RescriptAtproto.AtUri.t,
  subjectLabel: string,
  allowOwnRecordSnapshot?: bool,
  allowReportRecordSnapshot?: bool,
}

let \"PostSubjectPreview": React.component<props>
let make: React.component<props>
