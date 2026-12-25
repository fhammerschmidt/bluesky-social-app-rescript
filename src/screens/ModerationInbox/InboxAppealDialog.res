module Q = ModerationInboxQueries
module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle
module Types = InboxModerationTypes
module Ui = InboxAppealUi

type props = {
  control: BadgeUi.dialogControl,
  data: Types.detail,
  appealedAction: option<Types.action>,
}

@module("#/lib/constants") external maxReasonLength: int = "MAX_REPORT_REASON_GRAPHEME_LENGTH"

let counterLabel = (l, detailsLength, \"MAX_REPORT_REASON_GRAPHEME_LENGTH") =>
  l(
    Lingui.msgTag`${Lingui.Number(Int.toFloat(detailsLength))} of ${Lingui.Number(
      Int.toFloat(\"MAX_REPORT_REASON_GRAPHEME_LENGTH"),
    )} characters used`,
  )

let \"InboxAppealDialog" = React.component(({control, data, appealedAction}: props) => {
  let t = RescriptUi.useTheme()
  let {i18n, translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let (details, setDetails) = Bindings.ReactState.useStringState("")
  let submitting = React.useRef(false)
  let appeal = Q.useAppealModerationInboxSubjectMutation(data.src)
  let invalidateInbox = Q.useModerationInboxCacheMutation()
  let errorCode = Q.appealErrorCode(Bindings.JsValue.toUnknown(appeal.error))
  let errorMessage = switch errorCode {
  | Some("AlreadyAppealed") => l(Lingui.msgTag`This subject has already been appealed.`)
  | Some("AppealWindowExpired") => l(Lingui.msgTag`The appeal window has closed.`)
  | Some("NotAppealable") => l(Lingui.msgTag`This subject can no longer be appealed.`)
  | Some("InvalidAppealSubject") =>
    l(Lingui.msgTag`This content could not be appealed. Please reload the notice and try again.`)
  | _ => l(Lingui.msgTag`Failed to submit appeal. Please try again.`)
  }
  let detailsLength = Bindings.Grapheme.count(details)
  let isOverLimit = detailsLength > maxReasonLength
  let isSubmitDisabled =
    String.length(String.trim(details)) == 0 ||
    isOverLimit ||
    appeal.isPending ||
    !(
      data.availableActions
      ->Option.filter(Bindings.JsValue.isTruthy)
      ->Option.map(actions => actions->Array.includes("appeal"))
      ->Option.getOr(false)
    ) ||
    Bindings.JsValue.isTruthy(errorCode)
  let onSubmit = async () => {
    if !submitting.current && !isSubmitDisabled {
      submitting.current = true
      try {
        let updatedSubject = await appeal.mutateAsync({
          subject: data.subject,
          reason: String.trim(details),
          action: ?AccountActions.appealReference(data, appealedAction),
        })
        PostUi.metric(
          ax,
          "moderation:inbox:submitAppeal",
          dict{
            "type": Bindings.JsValue.toUnknown(appealedAction->Option.map(action => action.kind)),
          },
        )
        BadgeUi.closeThen(control, () => {
          invalidateInbox(Some(updatedSubject))->ignore
          SettingsUtilityUi.showToast(l(Lingui.msgTag`Appeal submitted`))
        })
      } catch {
      | _ => submitting.current = false
      }
    }
  }
  let counterAccessibilityLabel = counterLabel(l, detailsLength, maxReasonLength)
  let cancelButton = () =>
    <Ui.Button
      testID="moderationInboxAppealCancelBtn"
      label={l(Lingui.msgTag`Cancel appeal`)}
      size=#small
      color=#secondary
      variant=#ghost
      disabled=appeal.isPending
      onPress={() => BadgeUi.close(control)}
    >
      <ModerationDialogUi.ButtonText style={Style.Array([RescriptUi.textMd])}>
        {Lingui.trans(Lingui.msgTag`Cancel`)}
      </ModerationDialogUi.ButtonText>
    </Ui.Button>
  let submitButton = () =>
    <Ui.Button
      testID="moderationInboxAppealSubmitBtn"
      label={l(Lingui.msgTag`Submit appeal`)}
      size=#small
      color=#primary
      disabled=isSubmitDisabled
      onPress={() => onSubmit()->ignore}
    >
      {appeal.isPending ? <ModerationDialogUi.ButtonIcon icon=Ui.loaderIcon /> : React.null}
      <ModerationDialogUi.ButtonText>
        {Lingui.trans(Lingui.msgTag`Submit`)}
      </ModerationDialogUi.ButtonText>
    </Ui.Button>
  <Ui.DialogOuter
    control
    onClose={() => {
      Bindings.ReactQuery.resetMutation(appeal)
      setDetails("")
      submitting.current = false
    }}
    nativeOptions={{preventDismiss: appeal.isPending}}
    webOptions={{
      onBackgroundPress: () => {
        if !submitting.current {
          BadgeUi.close(control)
        }
      },
    }}
  >
    <ModerationDialogUi.Handle />
    <Ui.ScrollableInner
      label={l(Lingui.msgTag`Appeal this decision`)}
      contentContainerStyle={Style.Array([RescriptUi.px0, RescriptUi.pt0])}
      header={<Ui.DialogHeader renderLeft=cancelButton renderRight=submitButton>
        <Ui.HeaderText>{Lingui.trans(Lingui.msgTag`Appeal`)}</Ui.HeaderText>
      </Ui.DialogHeader>}
    >
      <Bindings.NativeView style={Style.Array([RescriptUi.pLg, RescriptUi.gapLg])}>
        <RescriptUi.Text style={Style.Array([RescriptUi.textMd])}>
          {Lingui.trans(
            Lingui.msgTag`Tell us why you believe this decision was a mistake. We will review your appeal along with the original content.`,
          )}
        </RescriptUi.Text>
        {appeal.isError
          ? <Ui.Admonition kind=#error>{React.string(errorMessage)}</Ui.Admonition>
          : React.null}
        {Bindings.JsValue.isTruthy(errorCode)
          ? <Ui.Button
              label={l(Lingui.msgTag`Reload notice`)}
              size=#small
              color=#secondary
              onPress={() => BadgeUi.closeThen(control, () => invalidateInbox(None)->ignore)}
            >
              <ModerationDialogUi.ButtonText>
                {Lingui.trans(Lingui.msgTag`Reload notice`)}
              </ModerationDialogUi.ButtonText>
            </Ui.Button>
          : React.null}
        <Bindings.NativeView style={Style.Array([RescriptUi.gap2xs])}>
          <Bindings.NativeView
            style={Style.Array([
              RescriptUi.flexRow,
              RescriptUi.alignCenter,
              RescriptUi.justifyBetween,
            ])}
          >
            <RescriptUi.Text
              style={Style.Array([RescriptUi.textSm, Style.Object(t.atoms.text_contrast_high)])}
            >
              {Lingui.trans(Lingui.msgTag`Reason for appeal`)}
            </RescriptUi.Text>
            <RescriptUi.Text
              accessibilityLabel=counterAccessibilityLabel
              accessibilityHint=""
              style={Style.Array([
                RescriptUi.textSm,
                isOverLimit
                  ? Style.Object(
                      dict{"color": Bindings.JsValue.toUnknown(RescriptUi.negative500(t.palette))},
                    )
                  : Style.Object(t.atoms.text_contrast_medium),
                Style.Object(dict{"fontVariant": Bindings.JsValue.toUnknown(["tabular-nums"])}),
              ])}
            >
              {React.string(Lingui.number(i18n, Int.toFloat(detailsLength)))}
              {React.string("/")}
              {React.string(Lingui.number(i18n, Int.toFloat(maxReasonLength)))}
            </RescriptUi.Text>
          </Bindings.NativeView>
          <Ui.DialogInput
            testID="moderationInboxAppealInput"
            label={l(Lingui.msgTag`Reason for appeal`)}
            value=details
            onChangeText=setDetails
            editable={!appeal.isPending}
            autoFocus=true
            multiline=true
            numberOfLines=3
            isInvalid=isOverLimit
            maxLength={maxReasonLength * 10}
          />
        </Bindings.NativeView>
      </Bindings.NativeView>
    </Ui.ScrollableInner>
  </Ui.DialogOuter>
})

let make = \"InboxAppealDialog"
