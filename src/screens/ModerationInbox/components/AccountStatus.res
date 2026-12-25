module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Prompt = DraftUi.Prompt
type status = [#good | #warning | #atRisk]

type accountPhase =
  | TakenDown
  | Suspended
  | RiskWithEnforcement
  | RiskWithEnforcementAndStrikes
  | RiskUnconfirmed
  | GoodStanding
  | ActiveStrikes
  | ModerationActions

type props = {
  status: status,
  enforcement?: AccountData.accountEnforcement,
  hasActiveStrikes?: bool,
  autoOpen?: bool,
  onAutoOpen?: unit => unit,
}

let \"AccountStatus" = React.component((
  {status, ?enforcement, ?hasActiveStrikes, ?autoOpen, ?onAutoOpen}: props,
) => {
  let theme = RescriptUi.useTheme()
  let {i18n, translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let markSeen = ModerationInboxQueries.useUpdateModerationInboxSeenMutation(Some({silent: true}))
  let control = DraftUi.usePromptControl()
  let didAutoOpen = React.useRef(false)
  let autoOpen = autoOpen->Option.getOr(false)
  let hasActiveStrikes = hasActiveStrikes->Option.getOr(false)
  let enforcement = enforcement->Option.filter(Bindings.JsValue.isTruthy)
  let onPress = () => {
    PostUi.metric(
      ax,
      "moderation:inbox:viewAccountStatus",
      dict{"status": Bindings.JsValue.toUnknown(status)},
    )
    BadgeUi.openDialog(control)
    markSeen.mutate({sections: ["accountStatus"]})
  }
  let openFromLink = React.useEffectEvent(() => {
    onPress()
    onAutoOpen->Option.filter(Bindings.JsValue.isTruthy)->Option.forEach(callback => callback())
  })
  React.useEffect1(() => {
    if !autoOpen {
      didAutoOpen.current = false
    } else if !didAutoOpen.current {
      didAutoOpen.current = true
      openFromLink()
    }
    None
  }, [autoOpen])
  let isTakenDown = enforcement->Option.map(enforcement => enforcement.state) === Some(#takendown)
  let isSuspended = enforcement->Option.map(enforcement => enforcement.state) === Some(#suspended)
  let isSerious = status == #atRisk || isTakenDown || isSuspended
  let isGood = status == #good && !isSerious
  let icon = isSerious
    ? SvgIconExclamationCircle.\"ExclamationCircle_Stroke2_Corner0_Rounded"
    : isGood
    ? SvgIconCircle.\"CircleCheck_Stroke2_Corner0_Rounded"
    : SvgIconCircle.\"CircleInfo_Stroke2_Corner0_Rounded"
  let iconColor = isSerious
    ? RescriptUi.negative500(theme.palette)
    : isGood
    ? RescriptUi.positive500(theme.palette)
    : RescriptUi.yellow(theme.palette)
  let renderIcon = size =>
    React.jsx(
      icon,
      dict{
        "size": Bindings.JsValue.toUnknown(size),
        "style": Bindings.JsValue.toUnknown(dict{"color": Bindings.JsValue.toUnknown(iconColor)}),
      },
    )
  let phase = switch (isTakenDown, isSuspended, status, hasActiveStrikes) {
  | (true, _, _, _) => TakenDown
  | (_, true, _, _) => Suspended
  | (_, _, #atRisk, hasActiveStrikes) if Bindings.JsValue.isTruthy(enforcement) =>
    hasActiveStrikes ? RiskWithEnforcementAndStrikes : RiskWithEnforcement
  | (_, _, #atRisk, _) => RiskUnconfirmed
  | (_, _, #good, _) => GoodStanding
  | (_, _, _, true) => ActiveStrikes
  | _ => ModerationActions
  }
  let title = switch phase {
  | TakenDown => l(Lingui.msgTag`Your account has been suspended`)
  | Suspended => l(Lingui.msgTag`Your account is temporarily suspended`)
  | RiskWithEnforcement | RiskWithEnforcementAndStrikes =>
    l(Lingui.msgTag`Your account is at risk of permanent suspension`)
  | RiskUnconfirmed => l(Lingui.msgTag`Your account may be suspended or at risk of suspension`)
  | GoodStanding => l(Lingui.msgTag`Your account is in good standing`)
  | ActiveStrikes => l(Lingui.msgTag`Your account has strikes against it`)
  | ModerationActions => l(Lingui.msgTag`Your account has moderation actions`)
  }
  let description = Lingui.trans(
    switch phase {
    | TakenDown =>
      Lingui.msg({
        message: "Your account is suspended on Bluesky. See your notices for details and available appeal options.",
      })
    | Suspended =>
      Lingui.msg({
        message: "Your account is temporarily suspended on Bluesky. See your notices for details and available appeal options.",
      })
    | RiskWithEnforcementAndStrikes =>
      Lingui.msg({
        message: "We’ve taken action on your account for violating our Community Guidelines. Your record now carries enough strikes that another violation could lead to permanent suspension.",
      })
    | RiskWithEnforcement =>
      Lingui.msg({
        message: "Further violations of our Community Guidelines could lead to permanent suspension.",
      })
    | RiskUnconfirmed =>
      Lingui.msg({
        message: "Your account may already be suspended or at risk of suspension. See your notices for details.",
      })
    | GoodStanding =>
      Lingui.msg({
        message: "There are no restrictions on your account. Repeated or serious violations of our Community Guidelines will lead to suspension.",
      })
    | ActiveStrikes =>
      Lingui.msg({
        message: "We’ve taken action on your account for violating our Community Guidelines, and strikes have been added to your record. More violations will lead to stronger enforcement, including suspension.",
      })
    | ModerationActions =>
      Lingui.msg({message: "We’ve taken action on your account. See your notices for details."})
    },
  )
  let scheduledEnd = switch enforcement->Option.flatMap(enforcement => enforcement.expiresAt) {
  | Some(expiresAt) if isSuspended && Bindings.JsValue.isTruthy(expiresAt) =>
    Some(
      Lingui.trans(
        Lingui.msgTag`Scheduled end: ${Lingui.Text(
          Lingui.dateTimeWithOptions(
            i18n,
            Date.fromString(expiresAt),
            {dateStyle: #medium, timeStyle: #short},
          ),
        )}`,
      ),
    )
  | _ => None
  }
  let disclaimer = if isGood {
    None
  } else if hasActiveStrikes {
    Some(
      Lingui.trans(
        isTakenDown || isSuspended
          ? Lingui.msgTag`Your account has strikes against it. Strikes come off your record over time.`
          : Lingui.msgTag`Some account features may be restricted. Strikes come off your record over time.`,
      ),
    )
  } else if !isTakenDown && !isSuspended {
    Some(Lingui.trans(Lingui.msgTag`Some account features may be restricted.`))
  } else {
    None
  }
  <>
    <Bindings.NativePressable
      accessibilityRole=#button
      accessibilityLabel={l(Lingui.msgTag`Show account status`)}
      accessibilityHint=""
      onPress
      style={Style.Array([
        RescriptUi.pLg,
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        RescriptUi.justifyBetween,
        RescriptUi.gapSm,
        RescriptUi.borderB,
        Style.Object(theme.atoms.border_contrast_low),
      ])}
    >
      {renderIcon("md")}
      <RescriptUi.Text
        style={Style.Array([RescriptUi.flex1, RescriptUi.textSm, RescriptUi.fontSemiBold])}
      >
        {React.string(title)}
      </RescriptUi.Text>
      {React.jsx(
        SvgIconChevron.\"ChevronRight_Stroke2_Corner0_Rounded",
        dict{
          "size": Bindings.JsValue.toUnknown("md"),
          "style": Bindings.JsValue.toUnknown([theme.atoms.text_contrast_medium]),
        },
      )}
    </Bindings.NativePressable>
    <Prompt.Outer control>
      <Prompt.Content>
        <Bindings.NativeView
          style={Style.Array([RescriptUi.pyLg, RescriptUi.alignCenter, RescriptUi.justifyCenter])}
        >
          {renderIcon("4xl")}
        </Bindings.NativeView>
        <Prompt.Title>{React.string(title)}</Prompt.Title>
        <Prompt.Description>{description}</Prompt.Description>
        {switch scheduledEnd {
        | Some(scheduledEnd) => <Prompt.Description>{scheduledEnd}</Prompt.Description>
        | None => React.null
        }}
        {switch disclaimer {
        | Some(disclaimer) => <Prompt.Description>{disclaimer}</Prompt.Description>
        | None => React.null
        }}
      </Prompt.Content>
      <Prompt.Actions>
        <Prompt.Action cta={l(Lingui.msgTag`Done`)} onPress={() => BadgeUi.close(control)} />
      </Prompt.Actions>
    </Prompt.Outer>
  </>
})

let make = \"AccountStatus"
