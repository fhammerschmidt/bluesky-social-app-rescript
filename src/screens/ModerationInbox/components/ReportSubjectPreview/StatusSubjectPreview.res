module AtUri = RescriptAtproto.AtUri
module Profile = Bindings.ProfileModeration
module Moderation = Bindings.SdkModeration
module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle
module Preview = RecordSubjectPreviewUi
type props = Preview.props

let \"StatusSubjectPreview" = React.component((props: props) => {
  let {report, uri} = props
  let {i18n, translate: l} = Lingui.useLingui()
  let {
    query,
    profile,
    name,
    opts,
    moderation: creatorModeration,
  } = UseSubjectPreviewProfile.useSubjectPreviewProfile(Some(AtUri.host(uri)))
  let status =
    profile
    ->Nullable.toOption
    ->Option.flatMap(profile => Moderation.profileStatus(profile)->Nullable.toOption)
  let matches = switch status {
  | Some(status) =>
    status.uri === Some(AtUri.uriStringToString(AtUri.toString(uri))) &&
    InboxModerationTypes.hasCid(report.subject) &&
    status.cid === InboxModerationTypes.optionalCid(report.subject) &&
    !Bindings.JsValue.isTruthy(status.isDisabled)
  | _ => false
  }
  let moderation = switch (profile, opts) {
  | (Nullable.Value(profile), Nullable.Value(opts)) if matches =>
    Nullable.make(Profile.moderateStatus(profile, opts))
  | _ => creatorModeration
  }
  let available = matches && Bindings.JsValue.isTruthy(moderation)
  let isLoading = query.isPending || (matches && !Bindings.JsValue.isTruthy(opts))
  let record = LexiconBindings.asMatch(LexiconBindings.liveStatusRecord, report.record)
  let metadataText = [l(Lingui.msgTag`Status by ${Lingui.Text(name)}`)]
  switch record {
  | Nullable.Value(record) =>
    let createdAt = Lingui.dateWithOptions(
      i18n,
      Date.fromString(record.createdAt),
      {dateStyle: #medium},
    )
    metadataText->Array.push(l(Lingui.msgTag`Set ${Lingui.Text(createdAt)}`))->ignore
  | _ => ()
  }
  let defaultTitle = l(Lingui.msgTag`Account status`)
  let title = switch record {
  | Nullable.Value(record) if available && record.status == InboxRecordSchemas.liveValue =>
    let liveTitle = l(Lingui.msgTag`Live status`)
    switch record.embed {
    | Some(embed) if Bindings.JsValue.isTruthy(embed) =>
      switch LexiconBindings.asMatch(LexiconBindings.externalStatusEmbed, embed) {
      | Nullable.Value(embed) =>
        // Invalid embed URLs do not become navigation destinations.
        try {
          let url = Bindings.Url.make(embed.externalData.uri)
          if Bindings.Url.protocol(url) == "https:" || Bindings.Url.protocol(url) == "http:" {
            l(Lingui.msgTag`Live link: “${Lingui.Text(Bindings.Url.hostname(url))}”`)
          } else {
            liveTitle
          }
        } catch {
        | _ => liveTitle
        }
      | _ => liveTitle
      }
    | _ => liveTitle
    }
  | _ => defaultTitle
  }
  if Preview.shouldSnapshot(props, isLoading, available) {
    let liveLabels = switch status {
    | Some(status) => status.labels
    | _ => Nullable.undefined
    }
    let liveCid = switch status {
    | Some(status) if status.uri === Some(AtUri.uriStringToString(AtUri.toString(uri))) =>
      status.cid
    | _ => None
    }
    <BskyRecordSnapshotPreview
      report uri subjectLabel={l(Lingui.msgTag`Account status`)} liveLabels liveCid=?liveCid
    />
  } else {
    <PreviewContent
      testID="moderationInboxStatusPreview"
      title
      loading=isLoading
      moderation={Preview.moderationUi(moderation)}
      metadataText
    >
      {!available || !Bindings.JsValue.isTruthy(record)
        ? <RescriptUi.Text style={Style.Array([RescriptUi.textMd])}>
            {Lingui.trans(Lingui.msgTag`Status unavailable`)}
          </RescriptUi.Text>
        : React.null}
    </PreviewContent>
  }
})

let make = \"StatusSubjectPreview"
