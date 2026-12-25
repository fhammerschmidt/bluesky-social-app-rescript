module Q = ModerationInboxQueries
module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle
module Types = InboxModerationTypes
module Header = LayoutHeaderUi
module ScreenUi = ModerationInboxScreenUi
type routeParams = {moderationService?: string, subject?: string}
type route = {params: Nullable.t<routeParams>}
type props = {route: route}
type detailsProps = {data: Types.detail, actions: array<Types.action>, serviceName: string}
@module("#/lib/constants") @scope("webLinks") external community: string = "community"
@module("#/lib/constants") @scope("webLinks") external terms: string = "tos"
external subjectPreview: Types.detail => BskyRecordSnapshot.report = "%identity"
// Exact original shallow spread of the latest subject and all action pages.
external detailFields: Types.detail => dict<unknown> = "%identity"
external detailFromFields: dict<unknown> => Types.detail = "%identity"
let actionKind = action => action->Option.map((action: Types.action) => action.kind)

let canAppeal = (data: Types.detail) =>
  data.availableActions
  ->Option.filter(Bindings.JsValue.isTruthy)
  ->Option.map(actions => actions->Array.includes("appeal"))
  ->Option.getOr(false)

let validSubject = rawSubject =>
  switch rawSubject {
  | Some(subject) if RescriptAtproto.Identifiers.isValidDid(subject) => Some(subject)
  | Some(subject) if RescriptAtproto.AtUri.isUriString(subject, {strict: false}) =>
    let uri = RescriptAtproto.AtUri.make(subject)
    RescriptAtproto.Identifiers.isValidDid(RescriptAtproto.AtUri.host(uri)) &&
    Bindings.JsValue.isTruthy(RescriptAtproto.AtUri.collection(uri)) &&
    Bindings.JsValue.isTruthy(RescriptAtproto.AtUri.rkey(uri))
      ? Some(subject)
      : None
  | _ => None
  }

module NoticeDetails = {
  let \"NoticeDetails" = React.component(({data, actions, serviceName}: detailsProps) => {
    let t = RescriptUi.useTheme()
    let {i18n, translate: l} = Lingui.useLingui()
    let ax = PostUi.useAnalytics()
    let appealDialogControl = BadgeUi.useDialogControl()
    let labels = NoticeLabels.getNoticeLabels(data)
    let isAccount = Types.hasDid(data.subject)
    let currentAction =
      isAccount && (data.enforcement.state == "takendown" || data.enforcement.state == "suspended")
        ? AccountActions.currentAccountAction(data, actions)
        : Types.firstAction(data.actions, 0)
    let actionLabels = UseActionedSubjectLabels.useActionedSubjectLabels({
      src: data.src,
      subject: data.subject,
      enforcement: data.enforcement,
      latestAction: ?currentAction,
    })
    let policies =
      currentAction->Option.flatMap(action => action.policies->Nullable.toOption)->Option.getOr([])
    let canAppeal = canAppeal(data)
    let appealedAction = AccountActions.appealAction(data, actions)
    let appealState = data.appeal->Nullable.toOption->Option.map(appeal => appeal.state)
    let description = if labels.appealResolved {
      React.string(Lingui.translate(i18n, labels.appealSummary))
    } else if appealState === Some("pending") {
      Lingui.trans(Lingui.msgTag`Your appeal has been submitted and is awaiting review.`)
    } else {
      switch currentAction {
      | Some(action)
        if action.kind == "contentRemoved" && !Bindings.JsValue.isTruthy(action.reversedAt) =>
        Lingui.transWithComponents(
          Lingui.msgTag`${Lingui.Text(
            serviceName,
          )} removed your content for violating our <0>Community Guidelines</0>.`,
          dict{
            "0": <ModerationDialogUi.InlineLinkText
              to=community
              label={l(Lingui.msgTag`Read our Community Guidelines`)}
              style={Style.Array([RescriptUi.textMd])}
            />,
          },
        )
      | _ => Bindings.ReactElements.undefined
      }
    }
    <>
      <Bindings.NativeView style={Style.Array([RescriptUi.pLg, RescriptUi.gapLg])}>
        <ActionSummaryText
          header={Lingui.translate(i18n, labels.header)}
          date=?{labels.date
          ->Nullable.toOption
          ->Option.filter(Bindings.JsValue.isTruthy)
          ->Option.map(Date.fromString)}
        >
          {description}
        </ActionSummaryText>
        <ContentBlock header={Lingui.translate(i18n, labels.blockHeader)}>
          <ReportSubjectPreview
            report={subjectPreview(data)} enforcement=data.enforcement allowOwnRecordSnapshot=true
          />
          {switch actionLabels->Option.flatMap(labels => labels.summary) {
          | Some(summary)
            if (actionKind(currentAction) === Some("labelApplied") ||
              actionKind(currentAction) === Some("labelRemoved")) &&
              Bindings.JsValue.isTruthy(summary) =>
            <RescriptUi.Text emoji=true style={Style.Array([RescriptUi.textSm])}>
              {React.string(summary)}
            </RescriptUi.Text>
          | _ => React.null
          }}
          {policies->Array.length > 0
            ? <Bindings.NativeView style={Style.Array([RescriptUi.gap2xs])}>
                <RescriptUi.Text
                  style={Style.Array([RescriptUi.textSm, Style.Object(t.atoms.text_contrast_high)])}
                >
                  {Lingui.trans(
                    Lingui.msg({
                      message: Lingui.pluralText(
                        Int.toFloat(Array.length(policies)),
                        {one: "Rule violated:", other: "Rules violated:"},
                      ),
                    }),
                  )}
                </RescriptUi.Text>
                {policies
                ->Array.map(policy =>
                  <RescriptUi.Text
                    key={policy.Types.key} emoji=true style={Style.Array([RescriptUi.textMd])}
                  >
                    <ModerationDialogUi.InlineLinkText
                      to=policy.link
                      label=policy.displayName
                      style={Style.Array([RescriptUi.textMd])}
                    >
                      {React.string(policy.displayName)}
                    </ModerationDialogUi.InlineLinkText>
                  </RescriptUi.Text>
                )
                ->React.array}
              </Bindings.NativeView>
            : React.null}
          {if canAppeal {
            <Bindings.NativeView style={Style.Array([RescriptUi.gap2xs])}>
              <RescriptUi.Text
                style={Style.Array([RescriptUi.textSm, Style.Object(t.atoms.text_contrast_high)])}
              >
                {if isAccount {
                  Lingui.trans(
                    Lingui.msgTag`You can submit one account appeal at a time. A different moderator will review the appeal.`,
                  )
                } else {
                  Lingui.trans(
                    Lingui.msgTag`You can appeal once per decision. A different moderator will review the appeal.`,
                  )
                }}
                {React.string(" ")}
                {Lingui.transWithComponents(
                  Lingui.msgTag`For more information about our appeals and redress process, please see our <0>Terms of Service</0>.`,
                  dict{
                    "0": <ModerationDialogUi.InlineLinkText
                      to=terms
                      label={l(Lingui.msgTag`Read our Terms of Service`)}
                      style={Style.Array([RescriptUi.textSm])}
                    />,
                  },
                )}
              </RescriptUi.Text>
              <Bindings.NativeView style={Style.Array([RescriptUi.alignStart, RescriptUi.mt2xs])}>
                <InboxAppealUi.Button
                  testID="moderationInboxAppealBtn"
                  label={l(Lingui.msgTag`Appeal this decision`)}
                  size=#tiny
                  variant=#outline
                  color=#secondary
                  onPress={() => {
                    PostUi.metric(
                      ax,
                      "moderation:inbox:startAppeal",
                      dict{"type": Bindings.JsValue.toUnknown(actionKind(appealedAction))},
                    )
                    BadgeUi.openDialog(appealDialogControl)
                  }}
                >
                  <ModerationDialogUi.ButtonText>
                    {Lingui.trans(Lingui.msgTag`Appeal this decision`)}
                  </ModerationDialogUi.ButtonText>
                </InboxAppealUi.Button>
              </Bindings.NativeView>
            </Bindings.NativeView>
          } else if appealState === Some("expired") {
            <RescriptUi.Text
              style={Style.Array([RescriptUi.textSm, Style.Object(t.atoms.text_contrast_high)])}
            >
              {Lingui.trans(Lingui.msgTag`The appeal window has closed.`)}
            </RescriptUi.Text>
          } else {
            React.null
          }}
        </ContentBlock>
        {isAccount ? <AccountActionTimeline data actions /> : Bindings.ReactElements.falseNode}
      </Bindings.NativeView>
      <InboxAppealDialog
        control=appealDialogControl
        data={detailFromFields(
          dict{...detailFields(data), "actions": Bindings.JsValue.toUnknown(actions)},
        )}
        appealedAction
      />
    </>
  })

  let make = \"NoticeDetails"
}

let \"ModerationInboxNoticeDetailsScreen" = React.component(({route}: props) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let session = BadgeUi.useSession()
  let currentAccount = BadgeUi.currentAccount(session)
  let {hasSession} = session
  let {mutate: markSeen} = Q.useUpdateModerationInboxSeenMutation(Some({silent: true}))
  let moderationOpts = PostUi.useModerationOpts()
  let params = route.params->Nullable.toOption
  let moderationService =
    params
    ->Option.flatMap(p => p.moderationService)
    ->Option.filter(RescriptAtproto.Identifiers.isValidDid)
  let subject = params->Option.flatMap(p => p.subject)->validSubject
  let subjectQuery = Q.useModerationInboxSubjectQuery({?moderationService, ?subject})
  let {data: labeler} = ScreenUi.useLabelerInfoQuery({
    did: moderationService,
    enabled: Bindings.JsValue.isTruthy(subject) && hasSession,
  })
  let serviceName = ScreenUi.serviceName(moderationService, labeler, moderationOpts, l)
  let data =
    subjectQuery.data
    ->Nullable.toOption
    ->Option.flatMap(data => Types.first(data.pages)->Nullable.toOption)
  let isLoading = !Bindings.JsValue.isTruthy(data) && !subjectQuery.isError
  let notFound = Q.isSubjectNotFound(Bindings.JsValue.toUnknown(subjectQuery.error))
  let canMarkSeen =
    hasSession &&
    Bindings.JsValue.isTruthy(moderationService) &&
    Bindings.JsValue.isTruthy(subject) &&
    !notFound &&
    Bindings.JsValue.isTruthy(data)
  Bindings.ReactNavigation.useFocusEffect(React.useCallback2(() => {
      if canMarkSeen {
        markSeen({sections: ["subjects"]})
        ()
      }
    }, (canMarkSeen, markSeen)))
  Bindings.ReactNavigation.useFocusEffect(React.useCallback5(() => {
      if (
        hasSession &&
        Bindings.JsValue.isTruthy(moderationService) &&
        Bindings.JsValue.isTruthy(subject) &&
        !notFound
      ) {
        PostUi.metric(ax, "moderation:inbox:viewNotice", dict{})
      }
    }, (ax, hasSession, moderationService, subject, notFound)))
  switch (moderationService, subject) {
  | (Some(moderationService), Some(subject))
    if hasSession &&
    Bindings.JsValue.isTruthy(moderationService) &&
    Bindings.JsValue.isTruthy(subject) &&
    !notFound =>
    <Header.Screen testID="moderationInboxSubjectDetailsScreen">
      <Header.Outer>
        <Header.BackButton />
        <Header.Content align=#left>
          <Header.TitleText>{Lingui.trans(Lingui.msgTag`Notice`)}</Header.TitleText>
          <Header.SubtitleText>
            <RescriptUi.Text
              emoji=true
              style={Style.Array([RescriptUi.textSm, Style.Object(t.atoms.text_contrast_medium)])}
            >
              {serviceName
              ->Option.map(React.string)
              ->Option.getOr(Bindings.ReactElements.undefined)}
            </RescriptUi.Text>
          </Header.SubtitleText>
        </Header.Content>
        <Header.Slot />
      </Header.Outer>
      <ScreenUi.Content
        contentContainerStyle={isLoading
          ? Style.Array([RescriptUi.flexGrow, RescriptUi.justifyCenter])
          : Style.Undefined}
      >
        {switch data {
        | Some(data) =>
          <NoticeDetails
            key={`${currentAccount
              ->Option.map(account => account.did)
              ->Option.getOr("undefined")}:${moderationService}:${subject}`}
            data
            actions={subjectQuery.data
            ->Nullable.toOption
            ->Option.map(data => data.pages->Array.flatMap(page => page.actions))
            ->Option.getOr([])}
            serviceName={serviceName->Option.getOr(moderationService)}
          />
        | None if isLoading =>
          <Bindings.NativeView style={Style.Array([RescriptUi.alignCenter, RescriptUi.p5xl])}>
            <SettingsActivityUi.Loader size=#xl />
          </Bindings.NativeView>
        | _ => React.null
        }}
        {subjectQuery.isError
          ? <ListMembersUi.ErrorMessage
              message={ScreenUi.cleanError(Bindings.JsValue.toUnknown(subjectQuery.error))}
              onPressTryAgain={Some(() => subjectQuery.refetch()->ignore)}
            />
          : React.null}
        {Bindings.JsValue.isTruthy(data) && subjectQuery.hasNextPage
          ? <Bindings.NativeView style={Style.Array([RescriptUi.pLg, RescriptUi.alignStart])}>
              <InboxAppealUi.Button
                testID="moderationInboxOlderActionsBtn"
                label={l(Lingui.msgTag`Load older actions`)}
                size=#small
                color=#secondary
                disabled=subjectQuery.isFetchingNextPage
                onPress={() => subjectQuery.fetchNextPage()->ignore}
              >
                {subjectQuery.isFetchingNextPage
                  ? <ModerationDialogUi.ButtonIcon icon=InboxAppealUi.loaderIcon />
                  : React.null}
                <ModerationDialogUi.ButtonText>
                  {Lingui.trans(Lingui.msgTag`Load older actions`)}
                </ModerationDialogUi.ButtonText>
              </InboxAppealUi.Button>
            </Bindings.NativeView>
          : React.null}
      </ScreenUi.Content>
    </Header.Screen>
  | _ => <ScreenUi.NotFound />
  }
})

let make = \"ModerationInboxNoticeDetailsScreen"
