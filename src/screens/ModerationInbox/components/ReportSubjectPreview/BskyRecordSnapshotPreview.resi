type props = {
  report: BskyRecordSnapshot.report,
  uri: RescriptAtproto.AtUri.t,
  subjectLabel: string,
  liveLabels: Nullable.t<array<SdkModeration.label>>,
  liveCid?: string,
}

let \"BskyRecordSnapshotPreview": React.component<props>
let make: React.component<props>
