module AtUri = RescriptAtproto.AtUri
module Profile = Bindings.ProfileModeration
module Moderation = Bindings.SdkModeration
module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle

type props = {report: BskyRecordSnapshot.report, uri: AtUri.t, subjectLabel: string}

let \"AtmosphereSubjectPreview" = React.component(({report, uri, subjectLabel}: props) => {
  let {query, profile, opts} = UseSubjectPreviewProfile.useSubjectPreviewProfile(
    Some(AtUri.host(uri)),
  )
  let record = AtmosphereRecord.getAtmosphereRecord(AtUri.collection(uri), report.record)
  let did = RescriptAtproto.Identifiers.isValidDid(AtUri.host(uri)) ? Some(AtUri.host(uri)) : None
  let reference = LexiconBindings.asMatch(InboxRecordSchemas.strongRef, report.subject)
  let moderation = switch (record, reference, did, opts) {
  | (Some(record), Nullable.Value(reference), Some(did), Nullable.Value(opts)) =>
    Nullable.make(
      ModerateExternalView.moderateExternalView(
        {
          uri: reference.uri,
          title: record.title,
          description: record.description->Nullable.toOption->Option.getOr(""),
          associatedRefs: Some([reference]),
          associatedProfiles: Some(
            switch profile {
            | Nullable.Value(profile) => [Moderation.BasicProfile.fromView(profile)]
            | _ => []
            },
          ),
          labels: record.labels
          ->Nullable.toOption
          ->Option.map(labels =>
            labels->Array.map(
              (label): Moderation.label => {
                src: did,
                uri: reference.uri,
                val: label.val,
                cts: "1970-01-01T00:00:00.000Z",
              },
            )
          ),
        },
        opts,
      ),
    )
  | _ => Nullable.undefined
  }
  let content = switch (record, reference, did, opts) {
  | (Some(record), Nullable.Value(_), Some(_), Nullable.Value(_)) =>
    <>
      <RescriptUi.Text
        emoji=true
        numberOfLines=3.0
        style={Style.Array([RescriptUi.textMd, RescriptUi.fontSemiBold])}
      >
        {React.string(record.title)}
      </RescriptUi.Text>
      {if Bindings.JsValue.isTruthy(record.description) {
        <RescriptUi.Text emoji=true numberOfLines=3.0 style={Style.Array([RescriptUi.textMd])}>
          {Lingui.trans(Lingui.nullableTextMsgTag`Description: “${record.description}”`)}
        </RescriptUi.Text>
      } else {
        React.null
      }}
    </>
  | _ =>
    <RescriptUi.Text style={Style.Array([RescriptUi.textMd])}>
      {Lingui.trans(Lingui.msgTag`Content unavailable`)}
    </RescriptUi.Text>
  }
  <PreviewContent
    testID="moderationInboxAtmospherePreview"
    title=subjectLabel
    loading={Option.isSome(record) && (query.isPending || !Bindings.JsValue.isTruthy(opts))}
    moderation={moderation
    ->Nullable.toOption
    ->Option.map(value => Profile.ui(value, "contentView"))
    ->Nullable.fromOption}
  >
    {content}
  </PreviewContent>
})

let make = \"AtmosphereSubjectPreview"
