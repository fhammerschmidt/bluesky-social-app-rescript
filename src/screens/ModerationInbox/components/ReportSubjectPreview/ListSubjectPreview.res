module AtUri = RescriptAtproto.AtUri
module Graph = RescriptAtproto.Graph
module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui
module Preview = RecordSubjectPreviewUi
type props = Preview.props

let \"ListSubjectPreview" = React.component((props: props) => {
  let {report, uri} = props
  let {i18n, translate: l} = Lingui.useLingui()
  let query = ListQueries.useListQuery(Some(AtUri.toString(uri)->AtUri.uriStringToString))
  let {
    opts,
    name,
    moderation: creatorModeration,
    query: creatorQuery,
  } = UseSubjectPreviewProfile.useSubjectPreviewProfile(Some(AtUri.host(uri)))
  let view = query.data
  let matches = switch view {
  | Nullable.Value(view) => InboxModerationTypes.matchesCid(report.subject, Graph.listCid(view))
  | _ => false
  }
  let record = LexiconBindings.asMatch(InboxRecordSchemas.listRecord, report.record)
  let moderation = switch (view, opts) {
  | (Nullable.Value(view), Nullable.Value(opts)) =>
    Nullable.make(Profile.moderateUserList(view, opts))
  | _ => creatorModeration
  }
  let available = matches && Bindings.JsValue.isTruthy(moderation)
  let isLoading =
    query.isPending || creatorQuery.isPending || (matches && !Bindings.JsValue.isTruthy(opts))
  let listName = if available {
    switch record {
    | Nullable.Value(record) => Some(record.name)
    | _ => view->Nullable.toOption->Option.map(Graph.listName)
    }
  } else {
    None
  }
  let title = switch listName {
  | Some(listName) if Bindings.JsValue.isTruthy(listName) =>
    l(
      Lingui.msgTag`List “${Lingui.Text(
        DisplayNames.sanitizeDisplayName(listName, Nullable.undefined),
      )}”`,
    )
  | _ => l(Lingui.msgTag`List`)
  }
  let description = switch record {
  | Nullable.Value({description: Nullable.Value(description)}) => Nullable.make(description)
  | _ =>
    switch view {
    | Nullable.Value(view) if matches => Graph.listDescription(view)
    | _ => Nullable.undefined
    }
  }
  let count = switch view {
  | Nullable.Value(view) if matches => Graph.listItemCountOptional(view)
  | _ => None
  }
  let metadataText = []
  switch count {
  | Some(value) =>
    metadataText
    ->Array.push(
      l(
        Lingui.msgTag`${Lingui.Text(
          Lingui.pluralText(value, {one: "# account", other: "# accounts"}),
        )}`,
      ),
    )
    ->ignore
  | _ => ()
  }
  metadataText->Array.push(l(Lingui.msgTag`By ${Lingui.Text(name)}`))->ignore
  switch record {
  | Nullable.Value(record) if Bindings.JsValue.isTruthy(record.createdAt) =>
    let date = Lingui.dateWithOptions(i18n, Date.fromString(record.createdAt), {dateStyle: #medium})
    metadataText->Array.push(l(Lingui.msgTag`Created ${Lingui.Text(date)}`))->ignore
  | _ => ()
  }
  let content = Preview.descriptionContent(available, Lingui.msgTag`List unavailable`, description)
  if Preview.shouldSnapshot(props, isLoading, available) {
    let liveLabels = switch view {
    | Nullable.Value(view) => Bindings.SdkModeration.listLabels(view)
    | _ => Nullable.undefined
    }
    let liveCid = switch view {
    | Nullable.Value(view) if Graph.listUri(view) == AtUri.uriStringToString(AtUri.toString(uri)) =>
      Some(Graph.listCid(view))
    | _ => None
    }
    <BskyRecordSnapshotPreview
      report uri subjectLabel={l(Lingui.msgTag`List`)} liveLabels liveCid=?liveCid
    />
  } else {
    <PreviewContent
      testID="moderationInboxListPreview"
      title
      loading=isLoading
      moderation={Preview.moderationUi(moderation)}
      metadataText
      to=?{Preview.link("ProfileList", uri, available)}
      openLabel={l(Lingui.msgTag`Open list`)}
    >
      {content}
    </PreviewContent>
  }
})

let make = \"ListSubjectPreview"
