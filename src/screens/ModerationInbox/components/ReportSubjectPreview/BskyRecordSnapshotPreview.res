module AtUri = RescriptAtproto.AtUri
module Snapshot = BskyRecordSnapshot
module Profile = Bindings.ProfileModeration
module Moderation = Bindings.SdkModeration
module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle

type props = {
  report: Snapshot.report,
  uri: AtUri.t,
  subjectLabel: string,
  liveLabels: Nullable.t<array<Moderation.label>>,
  liveCid?: string,
}

let createdAt = snapshot =>
  switch snapshot {
  | Snapshot.Post({createdAt})
  | Feed({createdAt})
  | List({createdAt})
  | StarterPack({createdAt})
  | LiveStatus({createdAt}) => createdAt
  }

let getLabels = snapshot =>
  switch snapshot {
  | Snapshot.Post({labels})
  | Feed({labels})
  | List({labels})
  | StarterPack({labels})
  | LiveStatus({labels}) => labels
  }

let \"BskyRecordSnapshotPreview" = React.component((
  {report, uri, subjectLabel, liveLabels, ?liveCid}: props,
) => {
  let {i18n, translate: l} = Lingui.useLingui()
  let {query, profile, opts} = UseSubjectPreviewProfile.useSubjectPreviewProfile(
    Some(AtUri.host(uri)),
  )
  let snapshot = Snapshot.getBskyRecordSnapshot(AtUri.collection(uri), report.record)
  let reference = LexiconBindings.asMatch(InboxRecordSchemas.strongRef, report.subject)
  let did = RescriptAtproto.Identifiers.isValidDid(AtUri.host(uri)) ? Some(AtUri.host(uri)) : None
  switch (snapshot, reference, did) {
  | (Some(snapshot), Nullable.Value(reference), Some(did)) =>
    let isLoading = query.isPending || !Bindings.JsValue.isTruthy(opts)
    let title = switch snapshot {
    | Snapshot.Feed({name}) =>
      l(
        Lingui.msgTag`Feed “${Lingui.Text(
          DisplayNames.sanitizeDisplayName(name, Nullable.undefined),
        )}”`,
      )
    | List({name}) =>
      l(
        Lingui.msgTag`List “${Lingui.Text(
          DisplayNames.sanitizeDisplayName(name, Nullable.undefined),
        )}”`,
      )
    | StarterPack({name}) =>
      l(
        Lingui.msgTag`Starter Pack “${Lingui.Text(
          DisplayNames.sanitizeDisplayName(name, Nullable.undefined),
        )}”`,
      )
    | LiveStatus(_) => l(Lingui.msgTag`Live status`)
    | _ => subjectLabel
    }
    let text = switch snapshot {
    | Snapshot.Post({text}) => text
    | _ => ""
    }
    let description = switch snapshot {
    | Snapshot.Feed({description}) | List({description}) | StarterPack({description}) => description
    | _ => Nullable.make("")
    }
    let author = profile->Nullable.toOption->Option.map(Moderation.BasicProfile.fromView)
    let moderation = switch opts {
    | Nullable.Value(opts) =>
      let view: Moderation.externalView = {
        uri: reference.uri,
        title: switch snapshot {
        | Snapshot.Post({text}) => text
        | Feed({name}) | List({name}) | StarterPack({name}) =>
          DisplayNames.sanitizeDisplayName(name, Nullable.undefined)
        | LiveStatus(_) => ""
        },
        description: description->Nullable.toOption->Option.getOr(""),
        associatedRefs: Some([reference]),
        associatedProfiles: Some(author->Option.map(author => [author])->Option.getOr([])),
        labels: Some({
          let labels =
            liveLabels
            ->Nullable.toOption
            ->Option.map(labels =>
              labels->Array.filter(
                label =>
                  label.uri == reference.uri &&
                  (!Bindings.JsValue.isTruthy(label.cid) ||
                  label.cid === Some(reference.cid) ||
                  label.cid === liveCid) &&
                  !Bindings.JsValue.isTruthy(label.neg),
              )
            )
            ->Option.getOr([])
          let rawLabels =
            getLabels(snapshot)
            ->Nullable.toOption
            ->Option.map(labels =>
              labels->Array.map(
                (label): Moderation.label => {
                  src: did,
                  uri: reference.uri,
                  val: label.val,
                  cts: RescriptAtproto.Syntax.normalizeDatetimeAlways(createdAt(snapshot)),
                },
              )
            )
            ->Option.getOr([])
          Array.concat(labels, rawLabels)
        }),
      }
      let moderation = switch snapshot {
      | Snapshot.Post({text, facets, tags, langs}) =>
        let moderation = Moderation.moderateExternalView(view, opts)
        if Some(did) !== Moderation.userDid(opts) {
          Moderation.addMutedWord(
            moderation,
            Moderation.matchMuteWords({
              mutedWords: Moderation.prefs(opts).mutedWords,
              text,
              facets,
              outlineTags: tags,
              languages: langs,
              actor: author,
            }),
          )
        }
        if (
          Moderation.prefs(opts).hiddenPosts
          ->Nullable.toOption
          ->Option.map(posts => posts->Array.includes(reference.uri))
          ->Option.getOr(false)
        ) {
          Moderation.addHidden(moderation, true)
        }
        moderation
      | _ => ModerateExternalView.moderateExternalView(view, opts)
      }
      Nullable.make(moderation)
    | _ => Nullable.undefined
    }
    let date = Lingui.dateWithOptions(
      i18n,
      Date.fromString(createdAt(snapshot)),
      {dateStyle: #medium},
    )
    let dateLabel = switch snapshot {
    | Snapshot.Post(_) => l(Lingui.msgTag`Posted ${Lingui.Text(date)}`)
    | LiveStatus(_) => l(Lingui.msgTag`Set ${Lingui.Text(date)}`)
    | _ => l(Lingui.msgTag`Created ${Lingui.Text(date)}`)
    }
    <PreviewContent
      testID="moderationInboxRecordSnapshotPreview"
      title={isLoading ? subjectLabel : title}
      loading=isLoading
      moderation={moderation
      ->Nullable.toOption
      ->Option.map(value => Profile.ui(value, "contentView"))
      ->Nullable.fromOption}
      metadataText={[dateLabel]}
    >
      {if Bindings.JsValue.isTruthy(text) {
        <RescriptUi.Text emoji=true numberOfLines=3.0 style={Style.Array([RescriptUi.textMd])}>
          {Lingui.trans(Lingui.msgTag`“${Lingui.Text(text)}”`)}
        </RescriptUi.Text>
      } else if Bindings.JsValue.isTruthy(description) {
        <RescriptUi.Text emoji=true numberOfLines=3.0 style={Style.Array([RescriptUi.textMd])}>
          {Lingui.trans(Lingui.nullableTextMsgTag`Description: “${description}”`)}
        </RescriptUi.Text>
      } else {
        React.null
      }}
    </PreviewContent>
  | _ => React.null
  }
})

let make = \"BskyRecordSnapshotPreview"
