module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Q = ModerationInboxQueries
module Header = LayoutHeaderUi
module ScreenUi = ModerationInboxScreenUi
type routeParams = {moderationService: string, id: string}
type route = {params: routeParams}
type props = {route: route}

type legacyKey = [
  | #reasonSpam
  | #reasonViolation
  | #reasonMisleading
  | #reasonSexual
  | #reasonRude
  | #reasonOther
  | #reasonAppeal
]

type legacyDefinitions
type reasonDefinition = {value: string}

@module("#/lexicons") @scope(("com", "atproto", "moderation"))
external legacyDefinitions: legacyDefinitions = "defs"

@get_index external legacyDefinition: (legacyDefinitions, legacyKey) => reasonDefinition = ""
let legacyReason = key => legacyDefinition(legacyDefinitions, key).value
// Full getReport payload has each narrower component's fields; retain the
// raw report reference and unknown SDK fields rather than projecting copies.
external subjectPreviewReport: Q.report => BskyRecordSnapshot.report = "%identity"
external statusReport: Q.report => InboxModerationTypes.reportStatus = "%identity"
external summaryReport: Q.report => InboxModerationTypes.reportSummary = "%identity"

module ReportDetails = {
  type props = {data: Q.reportData}

  let \"ReportDetails" = React.component(({data: {report, resolution}}: props) => {
    let t = RescriptUi.useTheme()
    let {translate: l} = Lingui.useLingui()
    let {categories, getCategory} = UseReportOptions.useReportOptions()
    let reasonType =
      report.reasonType == legacyReason(#reasonSpam)
        ? UseReportOptions.reasonValue(#reasonMisleadingSpam)
        : report.reasonType
    let selectedReason =
      categories
      ->Array.flatMap(category => category.options)
      ->Array.find(option => option.reason == reasonType)
    let fallbackReasonLabels =
      [
        (legacyReason(#reasonViolation), getCategory(#ruleBreaking).title),
        (legacyReason(#reasonMisleading), getCategory(#misleading).title),
        (legacyReason(#reasonSexual), getCategory(#sexualAdultContent).title),
        (legacyReason(#reasonRude), getCategory(#harassmentHate).title),
        (legacyReason(#reasonOther), getCategory(#other).title),
        (legacyReason(#reasonAppeal), l(Lingui.msgTag`Appeal`)),
        (UseReportOptions.reasonValue(#reasonAppeal), l(Lingui.msgTag`Appeal`)),
      ]->Map.fromArray
    let reasonLabel = switch selectedReason {
    | Some(option) => option.title
    | None =>
      switch fallbackReasonLabels->Map.get(report.reasonType) {
      | Some(label) => label
      | None => l(Lingui.msgTag`Unknown report reason`)
      }
    }
    let note = report.reason
    <Bindings.NativeView style={Style.Array([RescriptUi.pLg, RescriptUi.gapLg])}>
      <ReportActionSummary report={summaryReport(report)} resolution />
      <ContentBlock header={l(Lingui.msgTag`What you reported`)}>
        <ReportSubjectPreview
          report={subjectPreviewReport(report)} allowReportRecordSnapshot=true
        />
        <ReportedSubjectStatus report={statusReport(report)} />
        <Bindings.NativeView style={Style.Array([RescriptUi.gap2xs])}>
          <RescriptUi.Text
            style={Style.Array([RescriptUi.textSm, Style.Object(t.atoms.text_contrast_high)])}
          >
            {Lingui.trans(Lingui.msgTag`Reason:`)}
          </RescriptUi.Text>
          <RescriptUi.Text emoji=true style={Style.Array([RescriptUi.textMd])}>
            {React.string(reasonLabel)}
          </RescriptUi.Text>
        </Bindings.NativeView>
        {switch note {
        | Some(note) if Bindings.JsValue.isTruthy(note) =>
          <Bindings.NativeView style={Style.Array([RescriptUi.gap2xs])}>
            <RescriptUi.Text
              style={Style.Array([RescriptUi.textSm, Style.Object(t.atoms.text_contrast_high)])}
            >
              {Lingui.trans(Lingui.msgTag`Your note:`)}
            </RescriptUi.Text>
            <RescriptUi.Text emoji=true style={Style.Array([RescriptUi.textMd])}>
              {Lingui.trans(Lingui.msgTag`“${Lingui.Text(note)}”`)}
            </RescriptUi.Text>
          </Bindings.NativeView>
        | _ => React.null
        }}
      </ContentBlock>
    </Bindings.NativeView>
  })

  let make = \"ReportDetails"
}

let \"ModerationInboxReportDetailsScreen" = React.component(({route}: props) => {
  let t = RescriptUi.useTheme()
  let {translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let {hasSession} = BadgeUi.useSession()
  let {mutate: markSeen} = Q.useUpdateModerationInboxSeenMutation(Some({silent: true}))
  let moderationOpts = PostUi.useModerationOpts()
  let moderationService = RescriptAtproto.Identifiers.isValidDid(route.params.moderationService)
    ? Some(route.params.moderationService)
    : None
  let parsedId = Bindings.JsValue.toNumber(route.params.id)
  let id = Bindings.JsValue.isSafeInteger(parsedId) && parsedId > 0.0 ? Some(parsedId) : None
  let reportQuery = Q.useModerationInboxReportQuery({?moderationService, ?id})
  let {data: labeler} = ScreenUi.useLabelerInfoQuery({
    did: moderationService,
    enabled: Option.isSome(id),
  })
  let serviceName = ScreenUi.serviceName(moderationService, labeler, moderationOpts, l)
  let isLoading = !reportQuery.isError && !Bindings.JsValue.isTruthy(reportQuery.data)
  let notFound = Q.isReportNotFound(Bindings.JsValue.toUnknown(reportQuery.error))
  let canMarkSeen =
    hasSession &&
    Bindings.JsValue.isTruthy(moderationService) &&
    Option.isSome(id) &&
    !reportQuery.isError &&
    Bindings.JsValue.isTruthy(reportQuery.data)
  Bindings.ReactNavigation.useFocusEffect(React.useCallback2(() => {
      if canMarkSeen {
        markSeen({sections: ["reports"]})
        ()
      }
    }, (canMarkSeen, markSeen)))
  Bindings.ReactNavigation.useFocusEffect(React.useCallback4(() => {
      if Bindings.JsValue.isTruthy(moderationService) && Option.isSome(id) && !notFound {
        PostUi.metric(ax, "moderation:inbox:viewReport", dict{})
      }
    }, (ax, moderationService, id, notFound)))
  if !Bindings.JsValue.isTruthy(moderationService) || Option.isNone(id) || notFound {
    <ScreenUi.NotFound />
  } else {
    <Header.Screen testID="moderationInboxReportDetailsScreen">
      <Header.Outer>
        <Header.BackButton />
        <Header.Content align=#left>
          <Header.TitleText>{Lingui.trans(Lingui.msgTag`Your report`)}</Header.TitleText>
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
        {if reportQuery.isError {
          <ListMembersUi.ErrorMessage
            message={ScreenUi.cleanError(Bindings.JsValue.toUnknown(reportQuery.error))}
            onPressTryAgain={Some(() => reportQuery.refetch()->ignore)}
          />
        } else {
          switch reportQuery.data {
          | Nullable.Value(data) => <ReportDetails data />
          | _ =>
            <Bindings.NativeView style={Style.Array([RescriptUi.alignCenter, RescriptUi.p5xl])}>
              <SettingsActivityUi.Loader size=#xl />
            </Bindings.NativeView>
          }
        }}
      </ScreenUi.Content>
    </Header.Screen>
  }
})

let make = \"ModerationInboxReportDetailsScreen"
