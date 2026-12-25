module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Profile = Bindings.ProfileModeration
module JsValue = Bindings.JsValue

type props = {
  post?: RescriptAtproto.PostView.t,
  modui: Profile.ui,
  view?: [#expanded | #compact],
  includeMute?: bool,
  style?: Style.t,
  additionalCauses?: array<UseModerationCauseDescription.cause>,
}

// Include the application's own moderation-cause variant alongside SDK
// causes. This app-level projection preserves the SDK-owned raw objects.
@get external alerts: Profile.ui => array<UseModerationCauseDescription.cause> = "alerts"
@get external informs: Profile.ui => array<UseModerationCauseDescription.cause> = "informs"
@get external blurs: Profile.ui => array<UseModerationCauseDescription.cause> = "blurs"
@get external inform: Profile.ui => bool = "inform"

@get
external postLabels: RescriptAtproto.PostView.t => Nullable.t<array<UseLabelInfo.label>> = "labels"

@get external rawStyle: props => Style.t = "style"
@get @return(nullable) external ownedPost: props => option<RescriptAtproto.PostView.t> = "post"

@get @return(nullable)
external additionalCauses: props => option<array<UseModerationCauseDescription.cause>> =
  "additionalCauses"

@module("#/components/moderation/LabelsOnMeDialog")
external useLabelsOnMeDialogControl: unit => BadgeUi.dialogControl = "useLabelsOnMeDialogControl"

module LabelsOnMeDialog = {
  type props = {
    control: BadgeUi.dialogControl,
    labels: array<UseLabelInfo.label>,
    @as("type") kind: [#content],
  }

  @module("#/components/moderation/LabelsOnMeDialog")
  external make: React.component<props> = "LabelsOnMeDialog"
}

type additionalProps = {
  labels: array<UseLabelInfo.label>,
  size: Pills.size,
  hasPrecedingPills: bool,
}

let \"AdditionalLabels" = React.component(({labels, size, hasPrecedingPills}: additionalProps) => {
  let {translate} = Lingui.useLingui()
  let control = useLabelsOnMeDialogControl()
  <Bindings.NativeView style={Style.Array([RescriptUi.flexRow])}>
    <LabelsOnMeDialog control labels kind=#content />
    {React.jsx(
      Pills.\"LabelBase",
      {
        label: translate(
          Lingui.msg({
            message: Lingui.pluralText(
              labels->Array.length->Int.toFloat,
              {one: "# label applied to your post", other: "# labels applied to your post"},
            ),
          }),
        ),
        cta: hasPrecedingPills
          ? translate(
              Lingui.msg({
                message: Lingui.macroTemplate`+${Lingui.Number(labels->Array.length->Int.toFloat)}`,
              }),
            )
          : translate(
              Lingui.msg({
                message: Lingui.pluralText(
                  labels->Array.length->Int.toFloat,
                  {one: "# label applied", other: "# labels applied"},
                ),
              }),
            ),
        size,
        noBg: size === #sm,
        onPress: () => BadgeUi.openDialog(control),
      },
    )}
  </Bindings.NativeView>
})

let uniqueCauses = values =>
  values->Array.filterWithIndex((cause, index) => Moderation.unique(cause, index, values))

let renderCauses = (causes, size) =>
  React.array(
    causes->Array.map(cause =>
      React.jsxKeyed(
        Pills.\"Label",
        {cause, size, noBg: size === #sm},
        ~key=Moderation.getModerationCauseKey(cause),
        (),
      )
    ),
  )

let \"PostAlerts" = React.component((props: props) => {
  let {modui, ?view} = props
  let {?currentAccount} = BadgeUi.useSession()
  let currentDid =
    currentAccount->Option.flatMap(account => JsValue.isTruthy(account) ? Some(account.did) : None)
  let expanded = view === Some(#expanded)
  let size = expanded ? #lg : #sm
  let alerts = uniqueCauses(alerts(modui))
  let informs = uniqueCauses(informs(modui))
  // Expanded own-post views expose labels that aren't already visible.
  let allLabels = switch ownedPost(props) {
  | Some(post) if expanded && Some(RescriptAtproto.PostView.authorDid(post)) === currentDid =>
    postLabels(post)->Nullable.toOption->Option.map(Array.copy)->Option.getOr([])
  | _ => []
  }
  let shownCauses = Array.concat(Array.concat(alerts, informs), blurs(modui))
  let additionalLabels =
    Moderation.filterUserFacingLabels(allLabels, currentDid)->Array.filter(label =>
      shownCauses->Array.every(
        cause =>
          cause.kind != "label" ||
          cause.label.val != label.val ||
          cause.label.src != label.src ||
          cause.label.uri != label.uri,
      )
    )
  let additional = additionalCauses(props)
  let additionalCount = additional->Option.map(Array.length)->Option.getOr(0)
  if (
    !JsValue.isTruthy(Profile.alert(modui)) &&
    !JsValue.isTruthy(inform(modui)) &&
    additionalCount == 0 &&
    Array.length(additionalLabels) == 0
  ) {
    React.null
  } else {
    React.jsxs(
      Pills.\"Row",
      {
        size,
        style: Style.Array([
          size === #sm ? Style.Object(dict{"marginLeft": JsValue.toUnknown(-3)}) : Style.False,
          rawStyle(props),
        ]),
        children: React.array([
          renderCauses(alerts, size),
          renderCauses(informs, size),
          additional
          ->Option.map(causes => renderCauses(causes, size))
          ->Option.getOr(Bindings.ReactElements.undefined),
          Array.length(additionalLabels) > 0
            ? React.jsx(
                \"AdditionalLabels",
                {
                  labels: additionalLabels,
                  size,
                  hasPrecedingPills: Array.length(alerts) > 0 ||
                  Array.length(informs) > 0 ||
                  additionalCount > 0,
                },
              )
            : React.null,
        ]),
      },
    )
  }
})

let make = \"PostAlerts"
