module AtUri = RescriptAtproto.AtUri
module Post = RescriptAtproto.PostView
module Profile = Bindings.ProfileModeration
module Moderation = Bindings.SdkModeration
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type props = {
  report: BskyRecordSnapshot.report,
  enforcement: Nullable.t<InboxModerationTypes.enforcement>,
  uri: AtUri.t,
  subjectLabel: string,
  allowOwnRecordSnapshot?: bool,
  allowReportRecordSnapshot?: bool,
}

type query = {data: Nullable.t<Post.t>, isPending: bool, isSuccess: bool}
@module("#/state/queries/post") external usePostQuery: string => query = "usePostQuery"
@get external subjectCid: InboxModerationTypes.subject => string = "cid"

let liveRecord = post =>
  LexiconBindings.asMatchWithOptions(InboxRecordSchemas.post, Post.record(post), {strict: false})

let recordFrom = (post, report, cidMatch) => {
  let embedded = switch post {
  | Nullable.Value(post) if cidMatch === Some(#embed) => liveRecord(post)
  | _ => Nullable.undefined
  }
  switch embedded {
  | Nullable.Value(_) => embedded
  | _ =>
    switch LexiconBindings.asMatch(InboxRecordSchemas.post, report.BskyRecordSnapshot.record) {
    | Nullable.Value(record) => Nullable.make(record)
    | _ =>
      switch post {
      | Nullable.Value(post) => liveRecord(post)
      | _ => Nullable.undefined
      }
    }
  }
}

let posted = (i18n, record: InboxRecordSchemas.post) =>
  Lingui.trans(
    Lingui.msgTag`Posted ${Lingui.Text(
      Lingui.dateWithOptions(i18n, Date.fromString(record.createdAt), {dateStyle: #medium}),
    )}`,
  )

let \"PostSubjectPreview" = React.component((
  {
    report,
    enforcement,
    uri,
    subjectLabel,
    ?allowOwnRecordSnapshot,
    ?allowReportRecordSnapshot,
  }: props,
) => {
  let t = RescriptUi.useTheme()
  let {i18n, translate: l} = Lingui.useLingui()
  let moderationOpts = PostUi.useModerationOpts()
  let session = BadgeUi.useSession()
  let currentAccount = BadgeUi.currentAccount(session)
  let hasSession = session.hasSession
  let postQuery = usePostQuery(AtUri.toString(uri)->AtUri.uriStringToString)
  let cidMatch = switch postQuery.data {
  | Nullable.Value(post) if Bindings.JsObject.hasProperty(report.subject, "cid") =>
    PostCidMatch.postCidMatch(post, subjectCid(report.subject))
  | _ => None
  }
  let isEdited =
    Option.isNone(cidMatch) &&
    switch postQuery.data {
    | Nullable.Value(post) if Bindings.JsObject.hasProperty(report.subject, "cid") =>
      PostCidMatch.isEditedSinceReport(post, subjectCid(report.subject), report.record)
    | _ => false
    }
  let post = Option.isSome(cidMatch) || isEdited ? postQuery.data : Nullable.undefined
  let isOwnPost =
    hasSession && Some(AtUri.host(uri)) === currentAccount->Option.map(account => account.did)
  let record = recordFrom(post, report, cidMatch)
  let canUseSnapshot =
    allowOwnRecordSnapshot->Option.getOr(false) &&
    isOwnPost &&
    LexiconBindings.matches(InboxRecordSchemas.post, report.record)
  let parentUri = switch record {
  | Nullable.Value(record) =>
    switch record.reply {
    | Nullable.Value(reply) if AtUri.isUriString(reply.parent.uri, {strict: false}) =>
      Some(AtUri.make(reply.parent.uri))
    | _ => None
    }
  | _ => None
  }
  let {data: parentProfile} = UseSubjectPreviewProfile.useProfileQuery({
    did: parentUri->Option.map(AtUri.host),
  })
  let parentName = switch (parentProfile, moderationOpts) {
  | (Nullable.Value(profile), Nullable.Value(opts)) =>
    Some(
      CreateSanitizedDisplayName.createSanitizedDisplayName(
        profile,
        Some(false),
        Nullable.make(PostUi.displayNameUi(Profile.moderate(profile, opts), #displayName)),
      ),
    )
  | _ => None
  }
  let moderation = switch (post, moderationOpts) {
  | (Nullable.Value(post), Nullable.Value(opts)) =>
    Nullable.make(Bindings.PostModeration.moderatePost(post, opts))
  | _ => Nullable.undefined
  }
  if isEdited && !isOwnPost {
    switch (moderation, moderationOpts, record) {
    | (Nullable.Value(moderation), Nullable.Value(opts), Nullable.Value(record)) =>
      Moderation.addMutedWord(
        moderation,
        Moderation.matchMuteWords({
          mutedWords: Moderation.prefs(opts).mutedWords,
          text: record.text,
          facets: record.facets,
          outlineTags: record.tags,
          languages: record.langs,
          actor: post->Nullable.toOption->Option.map(Bindings.PostModeration.author),
        }),
      )
    | _ => ()
    }
  }
  let hasPost = Bindings.JsValue.isTruthy(post)
  let hasModeration = Bindings.JsValue.isTruthy(moderation)
  let canOpenPost =
    currentAccount->Option.flatMap(BadgeUi.accountStatus) !== Some("takendown") &&
    hasPost &&
    hasModeration &&
    postQuery.isSuccess &&
    switch enforcement {
    | Nullable.Value(enforcement) =>
      enforcement.state != "removed" && enforcement.state != "takendown"
    | _ => true
    }
  let title = if (
    hasPost &&
    hasModeration &&
    record
    ->Nullable.toOption
    ->Option.map(record => Bindings.JsValue.isTruthy(record.reply))
    ->Option.getOr(false)
  ) {
    Bindings.JsValue.isTruthy(parentName)
      ? l(Lingui.optionalTextMsgTag`Reply to ${parentName}`)
      : l(Lingui.msgTag`Reply`)
  } else {
    subjectLabel
  }
  let isLoading = postQuery.isPending || (hasPost && !Bindings.JsValue.isTruthy(moderationOpts))
  let text = switch record {
  | Nullable.Value(record) if Bindings.JsValue.isTruthy(record.text) =>
    <RescriptUi.Text emoji=true numberOfLines=2.0 style={Style.Array([RescriptUi.textMd])}>
      {Lingui.trans(Lingui.msgTag`“${Lingui.Text(record.text)}”`)}
    </RescriptUi.Text>
  | _ => React.null
  }
  if (
    allowReportRecordSnapshot->Option.getOr(false) &&
    !isLoading &&
    !hasPost &&
    BskyRecordSnapshot.canShowBskyRecordSnapshot(uri, report)
  ) {
    let liveLabels = switch postQuery.data {
    | Nullable.Value(post) => Moderation.postLabels(post)
    | _ => Nullable.undefined
    }
    let liveCid = switch postQuery.data {
    | Nullable.Value(post) if Post.uri(post) == AtUri.uriStringToString(AtUri.toString(uri)) =>
      Some(Post.cid(post))
    | _ => None
    }
    <BskyRecordSnapshotPreview report uri subjectLabel liveLabels liveCid=?liveCid />
  } else {
    <Bindings.NativeView
      testID="moderationInboxPostPreview" style={Style.Array([RescriptUi.gapSm])}
    >
      <RescriptUi.Text emoji=true style={Style.Array([RescriptUi.textMd, RescriptUi.fontSemiBold])}>
        {React.string(title)}
      </RescriptUi.Text>
      {if isLoading {
        <PreviewContent.Loading size=#md />
      } else {
        switch record {
        | Nullable.Value(record) if (hasPost && hasModeration) || canUseSnapshot =>
          <>
            {switch (post, moderation) {
            | (Nullable.Value(post), Nullable.Value(moderation)) =>
              let modui = Profile.ui(moderation, "contentView")
              React.jsxs(
                ContentHider.make,
                {
                  modui: Nullable.make(modui),
                  children: Bindings.ReactElements.RenderChild.node(
                    React.array([
                      <PostAlerts
                        post
                        modui={Profile.ui(moderation, "contentView")}
                        style={Style.Array([RescriptUi.pbXs])}
                      />,
                      text,
                    ]),
                  ),
                },
              )
            | _ => text
            }}
            {if cidMatch === Some(#embed) {
              <RescriptUi.Text
                style={Style.Array([RescriptUi.textSm, Style.Object(t.atoms.text_contrast_medium)])}
              >
                {Lingui.trans(Lingui.msgTag`Current version of post`)}
              </RescriptUi.Text>
            } else if isEdited {
              <RescriptUi.Text
                style={Style.Array([RescriptUi.textSm, Style.Object(t.atoms.text_contrast_medium)])}
              >
                {isOwnPost
                  ? Lingui.trans(Lingui.msgTag`You edited this post after it was reported`)
                  : Lingui.trans(Lingui.msgTag`Post was edited after you reported it`)}
              </RescriptUi.Text>
            } else {
              React.null
            }}
            <RescriptUi.Text
              style={Style.Array([RescriptUi.textSm, Style.Object(t.atoms.text_contrast_medium)])}
            >
              {posted(i18n, record)}
            </RescriptUi.Text>
            {canOpenPost
              ? <Bindings.NativeView style={Style.Array([RescriptUi.alignStart])}>
                  <PreviewContent.OpenLink
                    testID="moderationInboxOpenPost"
                    to={PreviewContent.Route({
                      screen: "PostThread",
                      params: dict{
                        "name": Bindings.JsValue.toUnknown(AtUri.host(uri)),
                        "rkey": Bindings.JsValue.toUnknown(AtUri.rkey(uri)),
                      },
                    })}
                    label={l(Lingui.msgTag`Open post`)}
                    size=#tiny
                    color=#secondary
                  >
                    <ModerationDialogUi.ButtonText>
                      {Lingui.trans(Lingui.msgTag`Open post`)}
                    </ModerationDialogUi.ButtonText>
                  </PreviewContent.OpenLink>
                </Bindings.NativeView>
              : React.null}
          </>
        | _ =>
          <>
            <RescriptUi.Text style={Style.Array([RescriptUi.textMd])}>
              {Lingui.trans(Lingui.msgTag`Post unavailable`)}
            </RescriptUi.Text>
            {switch record {
            | Nullable.Value(record) =>
              <RescriptUi.Text
                style={Style.Array([RescriptUi.textSm, Style.Object(t.atoms.text_contrast_medium)])}
              >
                {posted(i18n, record)}
              </RescriptUi.Text>
            | _ => React.null
            }}
          </>
        }
      }}
    </Bindings.NativeView>
  }
})

let make = \"PostSubjectPreview"
