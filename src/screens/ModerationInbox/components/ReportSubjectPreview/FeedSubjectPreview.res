module AtUri = RescriptAtproto.AtUri
module Feed = RescriptAtproto.FeedView
module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui
module Preview = RecordSubjectPreviewUi
type props = Preview.props

let \"FeedSubjectPreview" = React.component((props: props) => {
  let {report, uri} = props
  let {i18n, translate: l} = Lingui.useLingui()
  let query = FeedQueries.useFeedSourceInfoQuery({
    uri: AtUri.toString(uri)->AtUri.uriStringToString,
  })
  let {
    opts,
    name,
    moderation: creatorModeration,
    query: creatorQuery,
  } = UseSubjectPreviewProfile.useSubjectPreviewProfile(Some(AtUri.host(uri)))
  let view = switch query.data {
  | Nullable.Value(FeedSourceInfo.Feed({view})) => Nullable.make(view)
  | _ => Nullable.undefined
  }
  let matches = switch view {
  | Nullable.Value(view) => InboxModerationTypes.matchesCid(report.subject, Feed.cid(view))
  | _ => false
  }
  let record = LexiconBindings.asMatch(InboxRecordSchemas.feed, report.record)
  let moderation = switch (view, opts) {
  | (Nullable.Value(view), Nullable.Value(_)) =>
    Nullable.make(Profile.moderateFeedGenerator(view, opts))
  | _ => creatorModeration
  }
  let available = matches && Bindings.JsValue.isTruthy(moderation)
  let isLoading =
    query.isPending || creatorQuery.isPending || (matches && !Bindings.JsValue.isTruthy(opts))
  let feedName = if available {
    switch record {
    | Nullable.Value(record) => Some(record.displayName)
    | _ => view->Nullable.toOption->Option.map(Feed.displayName)
    }
  } else {
    None
  }
  let title = switch feedName {
  | Some(feedName) if Bindings.JsValue.isTruthy(feedName) =>
    l(
      Lingui.msgTag`Feed “${Lingui.Text(
        DisplayNames.sanitizeDisplayName(feedName, Nullable.undefined),
      )}”`,
    )
  | _ => l(Lingui.msgTag`Feed`)
  }
  let description = switch record {
  | Nullable.Value({description: Nullable.Value(description)}) => Nullable.make(description)
  | _ =>
    switch view {
    | Nullable.Value(view) if matches => Feed.description(view)
    | _ => Nullable.undefined
    }
  }
  let metadataText = [l(Lingui.msgTag`By ${Lingui.Text(name)}`)]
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
  let content = Preview.descriptionContent(available, Lingui.msgTag`Feed unavailable`, description)
  if Preview.shouldSnapshot(props, isLoading, available) {
    let liveLabels = switch view {
    | Nullable.Value(view) => Bindings.SdkModeration.feedLabels(view)
    | _ => Nullable.undefined
    }
    let liveCid = switch view {
    | Nullable.Value(view) if Feed.uri(view) == AtUri.uriStringToString(AtUri.toString(uri)) =>
      Some(Feed.cid(view))
    | _ => None
    }
    <BskyRecordSnapshotPreview
      report uri subjectLabel={l(Lingui.msgTag`Feed`)} liveLabels liveCid=?liveCid
    />
  } else {
    <PreviewContent
      testID="moderationInboxFeedPreview"
      title
      loading=isLoading
      moderation={Preview.moderationUi(moderation)}
      metadataText
      to=?{Preview.link("CustomFeed", uri, available)}
      openLabel={l(Lingui.msgTag`Open feed`)}
    >
      {content}
    </PreviewContent>
  }
})

let make = \"FeedSubjectPreview"
