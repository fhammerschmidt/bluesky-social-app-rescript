module Lingui = Bindings.Lingui
module Style = Bindings.NativeStyle
module SettingsUi = SettingsScreenUi
module Header = LayoutHeaderUi

@react.component
let make = () => {
  let t = RescriptUi.useTheme()
  let ax = PostUi.useAnalytics()
  let {translate: l, i18n} = Lingui.useLingui()
  let isBetaUser = BetaPreferences.useIsBetaUser()
  let currentAccount = BadgeUi.useSession()->BadgeUi.currentAccount
  let {mutateAsync: setIsBetaUser} = BetaFeaturesUi.useSetIsBetaUserMutation()
  let (isPending, setIsPending) = Bindings.ReactState.useBoolState(false)
  let feedbackControl = BadgeUi.useDialogControl()
  let (betaFeatures, setBetaFeatures) = Bindings.ReactState.useLazyArrayState(() =>
    BetaFeaturesUi.getTargetedFeatures(i18n)
  )
  React.useEffect1(() => {
    let cancelled = ref(false)
    BetaFeaturesUi.refresh({strategy: #"prefer-fresh-gates"})
    ->Bindings.JsPromise.thenDo(_ => {
      if !cancelled.contents {
        setBetaFeatures(BetaFeaturesUi.getTargetedFeatures(i18n))
      }
    })
    ->ignore
    Some(() => cancelled.contents = true)
  }, [i18n])
  let feedbackFeatureKeys = betaFeatures->Array.map(feature => feature.BetaFeaturesUi.key)
  let onChange = next =>
    Bindings.NativeControl.createAwaitGuard(
      () => {
        setIsPending(true)
        setIsBetaUser(next)
      },
      () => {
        switch currentAccount {
        | Some(account) =>
          BetaFeaturesUi.setBetaUser(
            BetaFeaturesUi.accountStorage,
            (account.did, "isBetaUser"),
            next,
          )
        | None => ()
        }
        PostUi.metric(
          ax,
          "betaFeatures:toggle",
          dict{
            "enabled": Bindings.JsValue.toUnknown(next),
            "betaFeatureKeys": Bindings.JsValue.toUnknown(
              betaFeatures->Array.map(feature => feature.key),
            ),
          },
        )
        setIsPending(false)
        let refresh = async () =>
          try {
            await BetaFeaturesUi.refresh({strategy: #"prefer-fresh-gates"})
            setBetaFeatures(BetaFeaturesUi.getTargetedFeatures(i18n))
          } catch {
          | _ => ()
          }
        refresh()->ignore
      },
      error => {
        BetaFeaturesUi.logError("Failed to toggle beta features", {safeMessage: error})
        BetaFeaturesUi.showError(
          l(Lingui.msgTag`Something went wrong, please try again.`),
          {kind: #error},
        )
        setIsPending(false)
      },
    )()
  let onPressShareFeedback = () => {
    PostUi.metric(
      ax,
      "betaFeatures:feedback:open",
      dict{"betaFeatureKeys": Bindings.JsValue.toUnknown(feedbackFeatureKeys)},
    )
    BadgeUi.openDialog(feedbackControl)
  }
  let canSubmitFeedback = !isPending && isBetaUser && betaFeatures->Array.length > 0
  <Header.Screen>
    <Header.Outer>
      <Header.BackButton />
      <Header.Content>
        <Header.TitleText>{Lingui.trans(Lingui.msgTag`Beta features`)}</Header.TitleText>
      </Header.Content>
      <Header.Slot />
    </Header.Outer>
    <SettingsUi.Content>
      <SettingsList.ContainerComponent>
        <SettingsUi.Toggle.Item
          name="enable_beta_features"
          label={l(Lingui.msgTag`Enable beta features`)}
          value=isBetaUser
          disabled=isPending
          onChange={value => onChange(value)->ignore}
        >
          <SettingsList.ItemComponent>
            <Bindings.NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.gap2xs])}>
              <SettingsList.ItemTextComponent style={Style.Array([RescriptUi.fontSemiBold])}>
                {Lingui.trans(Lingui.msgTag`Enable beta features`)}
              </SettingsList.ItemTextComponent>
              <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.textSm,
                  RescriptUi.leadingSnug,
                  Style.Object(t.atoms.text_contrast_medium),
                ])}
              >
                {Lingui.trans(
                  Lingui.msgTag`Get early access to experimental features we’re testing.`,
                )}
              </RescriptUi.Text>
            </Bindings.NativeView>
            <SettingsUi.Toggle.Platform />
          </SettingsList.ItemComponent>
        </SettingsUi.Toggle.Item>
        <Bindings.NativeView style={Style.Array([RescriptUi.pxXl, RescriptUi.gapMd])}>
          <SettingsUi.Info kind=#info>
            {React.string(
              BetaFeaturesUi.isWeb
                ? l(
                    Lingui.msg({
                      message: "Beta features may be unstable. Some changes may require reloading the app. Some beta features may not work properly with ad blockers or VPNs enabled.",
                      context: "web",
                    }),
                  )
                : l(
                    Lingui.msg({
                      message: "Beta features may be unstable. Some changes may require restarting the app. Some beta features may not work properly with ad blockers or VPNs enabled.",
                      context: "native",
                    }),
                  ),
            )}
          </SettingsUi.Info>
          <BetaFeaturesUi.Button
            disabled={!canSubmitFeedback}
            label={l(Lingui.msgTag`Share feedback`)}
            size=#small
            color=#primary_subtle
            onPress=onPressShareFeedback
            style={Style.Array([RescriptUi.selfStart, RescriptUi.mtXs, RescriptUi.mbXl])}
          >
            <ModerationDialogUi.ButtonIcon
              icon=SvgIconBubbleInfo.\"BubbleInfo_Stroke2_Corner2_Rounded"
            />
            <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Share feedback`)}</BadgeUi.ButtonText>
          </BetaFeaturesUi.Button>
          {if betaFeatures->Array.length < 1 {
            <Bindings.NativeView
              style={Style.Array([RescriptUi.alignCenter, RescriptUi.gapXs, RescriptUi.py5xl])}
            >
              {React.jsx(
                SvgIconBeaker.\"Beaker_Stroke2_Corner2_Rounded",
                dict{
                  "size": Bindings.JsValue.toUnknown("4xl"),
                  "fill": Bindings.JsValue.toUnknown(RescriptUi.contrast100(t.palette)),
                  "style": Bindings.JsValue.toUnknown([RescriptUi.mbMd]),
                },
              )}
              <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.textMd,
                  RescriptUi.fontSemiBold,
                  RescriptUi.leadingSnug,
                ])}
              >
                {Lingui.trans(Lingui.msgTag`No beta features at the moment.`)}
              </RescriptUi.Text>
              <RescriptUi.Text
                style={Style.Array([RescriptUi.textSm, Style.Object(t.atoms.text_contrast_high)])}
                emoji=false
              >
                {Lingui.trans(Lingui.msgTag`Check back later!`)}
              </RescriptUi.Text>
            </Bindings.NativeView>
          } else {
            <>
              <RescriptUi.Text style={Style.Array([RescriptUi.textMd, RescriptUi.fontSemiBold])}>
                {Lingui.trans(Lingui.msgTag`Current beta features`)}
              </RescriptUi.Text>
              <Bindings.NativeView style={Style.Array([RescriptUi.gapSm])}>
                {betaFeatures
                ->Array.map(feature =>
                  <Bindings.NativeView
                    key={feature.key}
                    style={Style.Array([
                      RescriptUi.pMd,
                      RescriptUi.roundedMd,
                      RescriptUi.border,
                      Style.Object(t.atoms.border_contrast_low),
                    ])}
                  >
                    <RescriptUi.Text
                      style={Style.Array([
                        RescriptUi.textMd,
                        RescriptUi.fontMedium,
                        RescriptUi.pb2xs,
                        Style.Object(t.atoms.text_contrast_high),
                      ])}
                    >
                      {React.string(feature.name)}
                    </RescriptUi.Text>
                    <RescriptUi.Text
                      style={Style.Array([
                        RescriptUi.textSm,
                        RescriptUi.leadingSnug,
                        Style.Object(t.atoms.text_contrast_high),
                      ])}
                    >
                      {feature.description
                      ->Option.map(React.string)
                      ->Option.getOr(Bindings.ReactElements.undefined)}
                    </RescriptUi.Text>
                  </Bindings.NativeView>
                )
                ->React.array}
              </Bindings.NativeView>
            </>
          }}
        </Bindings.NativeView>
      </SettingsList.ContainerComponent>
    </SettingsUi.Content>
    <BetaFeaturesFeedbackDialog control=feedbackControl betaFeatures />
  </Header.Screen>
}

let \"BetaFeaturesSettingsScreen" = make
