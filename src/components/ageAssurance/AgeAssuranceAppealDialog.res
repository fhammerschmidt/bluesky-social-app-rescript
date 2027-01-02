module Style = NativeStyle

type props = {control: BadgeUi.dialogControl}

module Inner = {
  type props = {control: BadgeUi.dialogControl}

  @react.componentWithProps
  let make = ({control}: props) => {
    let {translate} = Lingui.useLingui()
    let analytics = PostUi.useAnalytics()
    let {?currentAccount} = BadgeUi.useSession()
    let {gtPhone} = RescriptUi.useBreakpoints()
    let client = LiveDialogUi.useFirstPartyProxyClient()
    let (details, setDetails) = ReactState.useStringState("")
    let isInvalid = String.length(details) > 1000
    let {mutate, isPending} = ReactQuery.useActionWithSuccessAndError({
      mutationFn: async () => {
        PostUi.metricEvent(analytics, MetricEvent.ageAssuranceAppealDialogSubmit, {})->ignore
        let did = switch currentAccount {
        | Some(account) => account.did
        | None => JsExn.throw(JsError.make("No current account, should be unreachable"))
        }
        let _ = await RescriptAtproto.Client.callWithService(
          client,
          AgeAssuranceApiUi.appeal,
          {
            subject: {tag: #"com.atproto.admin.defs#repoRef", did},
            reason: `AGE_ASSURANCE_INQUIRY: ${details}`,
          },
          {service: LiveDialogUi.modProxyService},
        )
      },
      onError: reason => {
        AgeAssuranceLogger.errorWithDetails(
          AgeAssuranceApiUi.logger,
          "AgeAssuranceAppealDialog failed",
          {"safeMessage": reason},
        )->ignore
        RescriptUi.Toast.showText(
          translate(Lingui.msgTag`Age assurance inquiry failed to send, please try again.`),
          {kind: #error},
        )
      },
      onSuccess: _ => {
        BadgeUi.close(control)
        RescriptUi.Toast.showDefault(
          React.string(
            translate(
              Lingui.msg({
                message: "Age assurance inquiry was submitted",
                context: "toast",
              }),
            ),
          ),
        )
      },
    })
    <NativeView>
      <NativeView style={Style.Array([RescriptUi.alignStart])}>
        <AgeAssuranceBadge />
      </NativeView>
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.text2xl,
          RescriptUi.fontBold,
          RescriptUi.ptMd,
          RescriptUi.leadingTight,
        ])}
      >
        {Lingui.trans(Lingui.msgTag`Contact us`)}
      </RescriptUi.Text>
      <RescriptUi.Text
        style={Style.Array([RescriptUi.textSm, RescriptUi.ptSm, RescriptUi.leadingSnug])}
      >
        {Lingui.trans(
          Lingui.msgTag`Please provide any additional details you feel moderators may need in order to properly assess your Age Assurance status.`,
        )}
      </RescriptUi.Text>
      <NativeView style={Style.Array([RescriptUi.ptMd])}>
        <AgeAssuranceDialogUi.AppealInput
          multiline=true
          isInvalid
          value=details
          onChangeText=setDetails
          label={translate(Lingui.msgTag`Additional details (limit 1000 characters)`)}
          numberOfLines=4.0
          onSubmitEditing={() => mutate()}
        />
        <NativeView
          style={Style.Array([
            RescriptUi.ptMd,
            RescriptUi.gapSm,
            gtPhone ? Style.Array([RescriptUi.flexRowReverse]) : Style.False,
          ])}
        >
          <AgeAssuranceDialogUi.Button
            label={translate(Lingui.msgTag`Submit`)}
            size=#small
            variant=#solid
            color=#primary
            onPress={() => mutate()}
          >
            <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Submit`)}</BadgeUi.ButtonText>
            {isPending
              ? <AgeAssuranceUi.ButtonIcon icon=AccountDataDialogsUi.loaderIcon position=#right />
              : React.null}
          </AgeAssuranceDialogUi.Button>
          <AgeAssuranceDialogUi.Button
            label={translate(Lingui.msgTag`Cancel`)}
            size=#small
            variant=#solid
            color=#secondary
            onPress={() => BadgeUi.close(control)}
          >
            <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Cancel`)}</BadgeUi.ButtonText>
          </AgeAssuranceDialogUi.Button>
        </NativeView>
      </NativeView>
    </NativeView>
  }
}

@react.componentWithProps
let make = ({control}: props) => {
  let {translate} = Lingui.useLingui()
  <AgeAssuranceDialogUi.Outer control>
    <ModerationDialogUi.Handle />
    <ModerationDialogUi.ScrollableInner
      label={translate(Lingui.msgTag`Contact our moderation team`)}
      style={Style.Array([RescriptUi.web(Style.Object(dict{"maxWidth": JsValue.toUnknown(400)}))])}
    >
      <Inner control />
      <ModerationDialogUi.Close />
    </ModerationDialogUi.ScrollableInner>
  </AgeAssuranceDialogUi.Outer>
}

let \"AgeAssuranceAppealDialog" = make
