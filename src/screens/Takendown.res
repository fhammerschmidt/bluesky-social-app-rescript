module Ui = RescriptUi
module Style = NativeStyle

type props = {}
type panel = OverviewPanel | AppealPanel
type screen = Overview | Editing | Submitted
let columnWidth = 400

type inboxParams = {tab: [#account]}

@react.componentWithProps
let make = (_: props) => {
  let {translate} = Lingui.useLingui()
  let theme = Ui.useTheme()
  let insets = NativeSafeArea.useInsets()
  let {gtMobile} = Ui.useBreakpoints()
  let {currentAccount} = SessionContexts.useSession()
  let {logoutCurrentAccount} = SessionContexts.useSessionApi()
  let client = SessionContexts.useFirstPartyProxyClient()
  let (panel, setPanel) = React.useState(() => OverviewPanel)
  let (reason, setReason) = ReactState.useStringState("")
  let reasonLength = Grapheme.count(reason)
  let maxReasonLength = InboxAppealDialog.maxReasonLength
  let isOverMaxLength = reasonLength > maxReasonLength

  let appeal = ReactQuery.useSuccessMutation({
    mutationFn: async appealText => {
      switch currentAccount {
      | None => JsExn.throw(JsError.make("No session"))
      | Some(account) =>
        let _ = await RescriptAtproto.Client.callWithService(
          client,
          AccountDataDialogsUi.appealTakedown,
          {
            action: {kind: #"tools.ozone.inbox.appealActionedSubject#takedownRef"},
            subject: {kind: #"com.atproto.admin.defs#repoRef", did: account.did},
            reason: appealText,
          },
          {service: ModerationInboxQueries.modProxyService},
        )
      }
    },
    onSuccess: (_, _) => setReason(""),
  })
  let {mutate: submitAppeal, isPending, isSuccess} = appeal
  let error = ReactQuery.mutationRawReason(appeal)
  let screen = switch panel {
  | OverviewPanel => Overview
  | AppealPanel => isSuccess ? Submitted : Editing
  }
  let primaryButton = switch screen {
  | Editing =>
    <Button
      color=#primary
      size=#large
      label={translate(Lingui.msgTag`Submit appeal`)}
      onPress={_ => submitAppeal(reason)}
      disabled={isPending || isOverMaxLength}
    >
      <Button.Text>{Lingui.trans(Lingui.msg({message: "Submit Appeal"}))}</Button.Text>
      {if isPending {
        <Button.Icon icon=Loader.make />
      } else {
        ReactElements.falseNode
      }}
    </Button>
  | Overview | Submitted =>
    <Button
      size=#large
      color=#secondary_inverted
      label={translate(Lingui.msgTag`Sign out`)}
      onPress={_ => logoutCurrentAccount(#Takendown)}
    >
      <Button.Text>{Lingui.trans(Lingui.msg({message: "Sign Out"}))}</Button.Text>
    </Button>
  }
  let secondaryButton = switch screen {
  | Overview =>
    <Button
      variant=#ghost
      size=#large
      color=#secondary
      label={translate(Lingui.msgTag`Appeal suspension`)}
      onPress={_ => setPanel(_ => AppealPanel)}
    >
      <Button.Text>{Lingui.trans(Lingui.msg({message: "Appeal Suspension"}))}</Button.Text>
    </Button>
  | Editing =>
    <Button
      variant=#ghost
      size=#large
      color=#secondary
      label={translate(Lingui.msgTag`Cancel`)}
      onPress={_ => setPanel(_ => OverviewPanel)}
    >
      <Button.Text>{Lingui.trans(Lingui.msg({message: "Cancel"}))}</Button.Text>
    </Button>
  | Submitted => ReactElements.falseNode
  }
  let webLayout = AppEnv.isWeb && gtMobile
  <NativeView style={Style.Array([Ui.utilScreenOuter, Ui.flex1])}>
    <NativeKeyboardController.AwareScrollView
      style={Style.Array([Ui.flex1, Style.Object(theme.atoms.bg)])} centerContent=true
    >
      <NativeView
        style={Style.Array([
          Ui.flexRow,
          Ui.justifyCenter,
          if gtMobile {
            Ui.pt4xl
          } else {
            Style.Array([Ui.pxXl, Ui.pt4xl])
          },
        ])}
      >
        <NativeView
          style={Style.Array([
            Ui.flex1,
            Style.Object(
              dict{
                "maxWidth": JsValue.toUnknown(columnWidth),
                "minHeight": JsValue.toUnknown(columnWidth),
              },
            ),
          ])}
        >
          <NativeView style={Style.Array([Ui.pbXl])}>
            <SplashUi.Logo allowVariants=false width=64. />
          </NativeView>
          <Ui.Text style={Style.Array([Ui.text4xl, Ui.fontBold, Ui.pbMd])}>
            {switch screen {
            | Overview => Lingui.trans(Lingui.msg({message: "Your account has been suspended"}))
            | Editing | Submitted => Lingui.trans(Lingui.msg({message: "Appeal suspension"}))
            }}
          </Ui.Text>
          {switch screen {
          | Overview =>
            <Typography.Paragraph
              style={Style.Array([Style.Object(theme.atoms.text_contrast_medium), Ui.leadingSnug])}
            >
              {Lingui.transWithComponents(
                Lingui.msg({
                  message: "Your account was found to be in violation of the <0>Bluesky Social Terms of Service</0>. You have been sent an email outlining the specific violation and suspension period, if applicable. You can appeal this decision if you believe it was made in error.",
                }),
                dict{
                  "0": <Link.SimpleInlineText
                    label={translate(Lingui.msgTag`Bluesky Social Terms of Service`)}
                    to="https://bsky.social/about/support/tos"
                    style={Style.Array([Ui.textMd, Ui.leadingSnug])}
                  />,
                },
              )}
            </Typography.Paragraph>
          | Editing | Submitted =>
            <NativeView style={Style.Array([Ui.relative, Ui.wFull, Ui.mtXl])}>
              {switch screen {
              | Submitted =>
                <Typography.Paragraph
                  style={Style.Array([
                    Style.Object(theme.atoms.text_contrast_medium),
                    Ui.textCenter,
                  ])}
                >
                  {Lingui.trans(
                    Lingui.msg({
                      message: "Your appeal has been submitted. If your appeal succeeds, you will receive an email.",
                    }),
                  )}
                </Typography.Paragraph>
              | _ =>
                <>
                  <TextField.LabelComponent>
                    {Lingui.trans(Lingui.msg({message: "Reason for appeal"}))}
                  </TextField.LabelComponent>
                  <TextField.RootComponent isInvalid={isOverMaxLength || JsValue.isTruthy(error)}>
                    <TextField.InputView
                      label={translate(Lingui.msgTag`Reason for appeal`)}
                      value=reason
                      onChangeText=setReason
                      placeholder={Null.make(translate(Lingui.msgTag`Why are you appealing?`))}
                      multiline=true
                      numberOfLines=5.
                      autoFocus=true
                      style={Style.Object(
                        dict{
                          "paddingBottom": JsValue.toUnknown(40),
                          "minHeight": JsValue.toUnknown(150),
                        },
                      )}
                      maxLength={Int.toFloat(maxReasonLength * 10)}
                    />
                  </TextField.RootComponent>
                  <NativeView
                    style={Style.Array([
                      Ui.absolute,
                      Ui.flexRow,
                      Ui.alignCenter,
                      Ui.prMd,
                      Ui.pbSm,
                      Style.Object(
                        dict{"bottom": JsValue.toUnknown(0), "right": JsValue.toUnknown(0)},
                      ),
                    ])}
                  >
                    <CharProgress
                      count={Int.toFloat(reasonLength)}
                      max={Nullable.make(Int.toFloat(maxReasonLength))}
                    />
                  </NativeView>
                </>
              }}
              {if JsValue.isTruthy(error) {
                <Ui.Text
                  style={Style.Array([
                    Ui.textMd,
                    Ui.leadingSnug,
                    Style.Object(dict{"color": JsValue.toUnknown(theme.palette.negative_500)}),
                    Ui.mtLg,
                  ])}
                >
                  {React.string(AccountSecurityUi.cleanError(error))}
                </Ui.Text>
              } else {
                React.null
              }}
            </NativeView>
          }}
          {switch screen {
          | Overview =>
            <NativeView style={Style.Array([Ui.mtLg])}>
              <Button
                variant=#ghost
                color=#secondary
                size=#large
                label={translate(Lingui.msgTag`View your moderation inbox`)}
                onPress={_ =>
                  Navigation.navigate({
                    name: "ModerationInbox",
                    params: ({tab: #account}: inboxParams),
                  })->ignore}
              >
                <Button.Text>
                  {Lingui.trans(Lingui.msg({message: "View your moderation inbox"}))}
                </Button.Text>
              </Button>
            </NativeView>
          | _ => ReactElements.falseNode
          }}
          {if webLayout {
            <NativeView
              style={Style.Array([
                Ui.wFull,
                Ui.flexRow,
                Ui.justifyBetween,
                Ui.pt5xl,
                Style.Object(dict{"paddingBottom": JsValue.toUnknown(200)}),
              ])}
            >
              {secondaryButton}
              {primaryButton}
            </NativeView>
          } else {
            ReactElements.falseNode
          }}
        </NativeView>
      </NativeView>
    </NativeKeyboardController.AwareScrollView>
    {if !webLayout {
      <NativeView
        style={Style.Array([
          Ui.alignCenter,
          Style.Object(theme.atoms.bg),
          gtMobile ? Ui.px5xl : Ui.pxXl,
          Style.Object(
            dict{
              "paddingBottom": JsValue.toUnknown(
                Math.max(insets.bottom, Ui.paddingBottom(Ui.pb5xl)),
              ),
            },
          ),
        ])}
      >
        <NativeView
          style={Style.Array([
            Ui.wFull,
            Ui.gapSm,
            Style.Object(dict{"maxWidth": JsValue.toUnknown(columnWidth)}),
          ])}
        >
          {primaryButton}
          {secondaryButton}
        </NativeView>
      </NativeView>
    } else {
      ReactElements.falseNode
    }}
  </NativeView>
}

let \"Takendown" = make
