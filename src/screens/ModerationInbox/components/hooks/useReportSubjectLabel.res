module AtUri = RescriptAtproto.AtUri
module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui
@get external subjectDid: InboxModerationTypes.subject => string = "did"
@get external subjectCid: InboxModerationTypes.subject => string = "cid"

let useReportSubjectLabel = subject => {
  let {i18n} = Lingui.useLingui()
  let moderationOpts = PostUi.useModerationOpts()
  let uri = if (
    InboxModerationTypes.hasUri(subject) &&
    typeof(Bindings.JsObject.get(Bindings.JsValue.toUnknown(subject), "uri")) == #string &&
    AtUri.isUriString(InboxModerationTypes.uri(subject), {strict: false})
  ) {
    Some(AtUri.make(InboxModerationTypes.uri(subject)))
  } else {
    None
  }
  let subjectDid =
    InboxModerationTypes.hasDid(subject) &&
    typeof(Bindings.JsObject.get(Bindings.JsValue.toUnknown(subject), "did")) == #string
      ? Some(subjectDid(subject))
      : None
  let collection = uri->Option.map(AtUri.collection)
  let isStarterPack = collection === Some("app.bsky.graph.starterpack")
  let starterPack = StarterPackQueries.useStarterPackQuery({
    uri: isStarterPack
      ? uri->Option.map(value => AtUri.toString(value)->AtUri.uriStringToString)
      : None,
    did: None,
    rkey: None,
  }).Bindings.ReactQuery.data
  let fetchedStarterPackName = switch (starterPack, moderationOpts) {
  | (Nullable.Value(pack), Nullable.Value(_))
    if Bindings.JsObject.hasProperty(subject, "cid") &&
    subjectCid(subject) == RescriptAtproto.StarterPackView.cid(pack) =>
    switch LexiconBindings.asMatch(
      LexiconBindings.starterPack,
      RescriptAtproto.StarterPackView.record(pack),
    ) {
    | Nullable.Value(record) =>
      Some(DisplayNames.sanitizeDisplayName(record.name, Nullable.undefined))
    | _ => None
    }
  | _ => None
  }
  let profileDid = switch subjectDid {
  | Some(_) => subjectDid
  | None if !isStarterPack => uri->Option.map(AtUri.host)
  | None => None
  }
  let {data: profile} = UseSubjectPreviewProfile.useProfileQuery({did: profileDid})
  let moderation = switch (profile, moderationOpts) {
  | (Nullable.Value(profile), Nullable.Value(opts)) =>
    Nullable.make(Profile.moderate(profile, opts))
  | _ => Nullable.undefined
  }
  let authorName = switch (profile, moderation) {
  | (Nullable.Value(profile), Nullable.Value(moderation)) =>
    Some(
      CreateSanitizedDisplayName.createSanitizedDisplayName(
        profile,
        Some(false),
        Nullable.make(PostUi.displayNameUi(moderation, #displayName)),
      ),
    )
  | _ => None
  }
  Lingui.translate(
    i18n,
    ReportSubjectLabel.getReportSubjectLabel(
      subject,
      Some({?authorName, starterPackName: ?fetchedStarterPackName}),
    ),
  )
}
