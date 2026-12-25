module AtUri = RescriptAtproto.AtUri
module Pack = RescriptAtproto.StarterPackView
module Profile = Bindings.ProfileModeration
module Moderation = Bindings.SdkModeration
module Lingui = Bindings.Lingui
module Preview = RecordSubjectPreviewUi
type props = Preview.props

let \"StarterPackSubjectPreview" = React.component((props: props) => {
  let {report, uri} = props
  let {i18n, translate: l} = Lingui.useLingui()
  let query = StarterPackQueries.useStarterPackQuery({
    uri: Some(AtUri.toString(uri)->AtUri.uriStringToString),
    did: None,
    rkey: None,
  })
  let {
    opts: moderationOpts,
    name: authorName,
    moderation: creatorModeration,
    query: creatorQuery,
  } = UseSubjectPreviewProfile.useSubjectPreviewProfile(Some(AtUri.host(uri)))
  let starterPack = switch query.data {
  | Nullable.Value(pack) if InboxModerationTypes.matchesCid(report.subject, Pack.cid(pack)) =>
    Nullable.make(pack)
  | _ => Nullable.undefined
  }
  let record = switch LexiconBindings.asMatch(LexiconBindings.starterPack, report.record) {
  | Nullable.Value(record) => Nullable.make(record)
  | _ =>
    switch starterPack {
    | Nullable.Value(pack) =>
      LexiconBindings.asMatch(LexiconBindings.starterPack, Pack.record(pack))
    | _ => Nullable.undefined
    }
  }
  let contentModeration = Moderation.makeDecision()
  Moderation.setDid(contentModeration, AtUri.host(uri))
  Moderation.setIsMe(
    contentModeration,
    Some(AtUri.host(uri)) === moderationOpts->Nullable.toOption->Option.flatMap(Moderation.userDid),
  )
  switch (starterPack, moderationOpts) {
  | (Nullable.Value(pack), Nullable.Value(opts)) =>
    let labels = Moderation.starterPackLabels(pack)->Nullable.toOption->Option.getOr([])
    for label of labels {
      Moderation.addLabel(contentModeration, #content, label, opts)
    }
  | _ => ()
  }
  let moderation = Profile.merge([Some(contentModeration), creatorModeration->Nullable.toOption])
  let available =
    Bindings.JsValue.isTruthy(starterPack) &&
    Bindings.JsValue.isTruthy(record) &&
    Bindings.JsValue.isTruthy(moderationOpts)
  let name = switch record {
  | Nullable.Value(record) if available =>
    Some(DisplayNames.sanitizeDisplayName(record.name, Nullable.undefined))
  | _ => None
  }
  let title = Bindings.JsValue.isTruthy(name)
    ? l(Lingui.optionalTextMsgTag`Starter Pack “${name}”`)
    : l(Lingui.msgTag`Starter Pack`)
  let accountCount =
    starterPack
    ->Nullable.toOption
    ->Option.flatMap(pack => Pack.list(pack)->Nullable.toOption)
    ->Option.flatMap(list => list.listItemCount->Nullable.toOption)
    ->Option.getOr(0.0)
  let feedCount =
    record
    ->Nullable.toOption
    ->Option.flatMap(record => record.feeds->Nullable.toOption)
    ->Option.map(feeds => feeds->Array.length->Int.toFloat)
    ->Option.getOr(0.0)
  let isLoading =
    query.isPending ||
    creatorQuery.isPending ||
    (Bindings.JsValue.isTruthy(starterPack) && !Bindings.JsValue.isTruthy(moderationOpts))
  let metadataText = []
  if Bindings.JsValue.isTruthy(record) {
    if accountCount > 0.0 && feedCount > 0.0 {
      metadataText
      ->Array.push(
        l(
          Lingui.msgTag`${Lingui.Text(
            Lingui.pluralText(accountCount, {one: "# account", other: "# accounts"}),
          )}, ${Lingui.Text(Lingui.pluralText(feedCount, {one: "# feed", other: "# feeds"}))}`,
        ),
      )
      ->ignore
    } else if accountCount > 0.0 {
      metadataText
      ->Array.push(
        l(
          Lingui.msgTag`${Lingui.Text(
            Lingui.pluralText(accountCount, {one: "# account", other: "# accounts"}),
          )}`,
        ),
      )
      ->ignore
    } else if feedCount > 0.0 {
      metadataText
      ->Array.push(
        l(
          Lingui.msgTag`${Lingui.Text(
            Lingui.pluralText(feedCount, {one: "# feed", other: "# feeds"}),
          )}`,
        ),
      )
      ->ignore
    }
  }
  if Bindings.JsValue.isTruthy(authorName) {
    metadataText->Array.push(l(Lingui.msgTag`By ${Lingui.Text(authorName)}`))->ignore
  }
  switch record {
  | Nullable.Value(record) =>
    let createdAt = Lingui.dateWithOptions(
      i18n,
      Date.fromString(record.createdAt),
      {dateStyle: #medium},
    )
    metadataText->Array.push(l(Lingui.msgTag`Created ${Lingui.Text(createdAt)}`))->ignore
  | _ => ()
  }
  let description = switch record {
  | Nullable.Value(record) => record.description
  | _ => Nullable.undefined
  }
  let content = Preview.descriptionContent(
    available,
    Lingui.msgTag`Starter pack unavailable`,
    description,
  )
  if Preview.shouldSnapshot(props, isLoading, available) {
    let liveLabels = switch query.data {
    | Nullable.Value(pack) => Moderation.starterPackLabels(pack)
    | _ => Nullable.undefined
    }
    let liveCid = switch query.data {
    | Nullable.Value(pack) if Pack.uri(pack) == AtUri.uriStringToString(AtUri.toString(uri)) =>
      Some(Pack.cid(pack))
    | _ => None
    }
    <BskyRecordSnapshotPreview
      report uri subjectLabel={l(Lingui.msgTag`Starter Pack`)} liveLabels liveCid=?liveCid
    />
  } else {
    <PreviewContent
      testID="moderationInboxStarterPackPreview"
      title
      loading=isLoading
      moderation={Nullable.make(Profile.ui(moderation, "contentView"))}
      metadataText
      to=?{Preview.link("StarterPack", uri, available)}
      openLabel={l(Lingui.msgTag`Open starter pack`)}
      openTestID="moderationInboxOpenStarterPack"
    >
      {content}
    </PreviewContent>
  }
})

let make = \"StarterPackSubjectPreview"
