module Style = NativeStyle
module Select = SettingsScreenUi.Select
let maxFeedbackLength = 300

type props = {
  control: BadgeUi.dialogControl,
  description?: string,
  betaFeatures: array<BetaFeaturesUi.feature>,
}

type innerProps = {betaFeatures: array<BetaFeaturesUi.feature>, description: option<string>}
@get @return(nullable) external description: props => option<string> = "description"

module DialogInner = {
  let \"BetaFeaturesFeedbackDialogInner" = React.component((
    {betaFeatures, description}: innerProps,
  ) => {
    let t = RescriptUi.useTheme()
    let {translate: l} = Lingui.useLingui()
    let ax = PostUi.useAnalytics()
    let currentAccount = BadgeUi.useSession()->BadgeUi.currentAccount
    let control = ComposerSettingsUi.useDialogContext()
    let (feedback, setFeedback) = ReactState.useStringState("")
    let (selectedKey, setSelectedKey) = ReactState.useStringState("")
    let selectedFeatureKey = if betaFeatures->Array.length == 1 {
      betaFeatures->Array.get(0)->Option.map(feature => feature.Features.key)
    } else {
      betaFeatures
      ->Array.find(feature => feature.Features.key == selectedKey)
      ->Option.map(feature => feature.key)
    }
    let {mutate: onSubmit, isPending} = ReactQuery.useSuccessErrorMutation({
      mutationFn: betaFeatureKey => {
        let enabled =
          SentryRuntime.\"Sentry".getClient()
          ->Option.flatMap(client => SentryScope.getOptions(client)->SentryScope.enabledOption)
          ->Option.getOr(false)
        if !enabled {
          JsError.throwWithMessage("Sentry is disabled; feedback was not sent")
        }
        SentryRuntime.\"Sentry".captureFeedback(
          (
            {
              name: currentAccount->Option.map(BetaFeaturesUi.handle),
              message: String.trim(feedback),
            }: BetaFeaturesUi.feedback
          ),
          (
            {
              captureContext: {
                tags: {betaFeature: betaFeatureKey},
                contexts: {betaFeatures: {keys: betaFeatures->Array.map(feature => feature.key)}},
              },
            }: BetaFeaturesUi.feedbackOptions
          ),
        )->ignore
        Promise.resolve()
      },
      onSuccess: (_data, betaFeatureKey) => {
        PostUi.metric(
          ax,
          "betaFeatures:feedback:submit",
          dict{
            "betaFeatureKeys": JsValue.toUnknown([betaFeatureKey]),
            "feedbackLength": JsValue.toUnknown(String.length(String.trim(feedback))),
          },
        )
        BadgeUi.closeThen(control, () => {
          setFeedback("")
          setSelectedKey("")
          SettingsUtilityUi.showToast(l(Lingui.msgTag`Thanks for your feedback!`))
        })
      },
      onError: Some(
        error => {
          BetaFeaturesUi.logError("Failed to send beta features feedback", {safeMessage: error})
          BetaFeaturesUi.showError(
            l(Lingui.msgTag`Something went wrong, please try again.`),
            {kind: #error},
          )
        },
      ),
    })
    let remaining = maxFeedbackLength - String.length(feedback)
    let canSubmit =
      JsValue.isTruthy(selectedFeatureKey) && String.length(String.trim(feedback)) > 0 && !isPending
    <BadgeUi.DialogScrollableInner
      label={l(Lingui.msgTag`Share feedback`)}
      style={RescriptUi.web(Style.Object(dict{"maxWidth": JsValue.toUnknown(400)}))}
    >
      <NativeView style={Style.Array([RescriptUi.gapLg])}>
        <NativeView style={Style.Array([RescriptUi.gapXs])}>
          <RescriptUi.Text style={Style.Array([RescriptUi.text2xl, RescriptUi.fontSemiBold])}>
            {React.string(l(Lingui.msgTag`Share feedback`))}
          </RescriptUi.Text>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.textMd,
              RescriptUi.leadingSnug,
              Style.Object(t.atoms.text_contrast_high),
            ])}
          >
            {React.string(
              switch description {
              | Some(text) => text
              | None =>
                l(Lingui.msgTag`We’d love to hear about your experience testing beta features!`)
              },
            )}
          </RescriptUi.Text>
        </NativeView>
        {betaFeatures->Array.length > 1
          ? <Select.Root
              value={selectedFeatureKey->Option.getOr("")}
              onValueChange=setSelectedKey
              disabled=isPending
            >
              <Select.Trigger label={l(Lingui.msgTag`Select a beta feature`)}>
                <Select.ValueText placeholder={l(Lingui.msgTag`Select a beta feature`)} />
                <Select.Icon />
              </Select.Trigger>
              <Select.Content
                label={l(Lingui.msgTag`Select a beta feature`)}
                items={betaFeatures->Array.map(feature => {
                  Select.value: feature.key,
                  label: feature.name,
                })}
                renderItem={({label, value}) =>
                  <Select.Item value label>
                    <Select.ItemIndicator />
                    <Select.ItemText>{React.string(label)}</Select.ItemText>
                  </Select.Item>}
              />
            </Select.Root>
          : ReactElements.falseNode}
        <NativeView>
          <TextFieldUi.Root>
            <BetaFeaturesUi.DialogInput
              multiline=true
              autoFocus=true
              numberOfLines=5.0
              label={l(Lingui.msgTag`Share your thoughts…`)}
              style={Style.Object(dict{"paddingRight": JsValue.toUnknown(60)})}
              value=feedback
              maxLength=maxFeedbackLength
              onChangeText={value =>
                setFeedback(value->String.slice(~start=0, ~end=maxFeedbackLength))}
            />
          </TextFieldUi.Root>
          <NativeView
            accessible=true
            accessibilityLabel={Lingui.pluralText(
              Int.toFloat(remaining),
              {one: "# character remaining", other: "# characters remaining"},
            )}
            accessibilityHint=""
            style={Style.Array([
              RescriptUi.absolute,
              RescriptUi.flexRow,
              RescriptUi.alignCenter,
              RescriptUi.prMd,
              RescriptUi.pbSm,
              Style.Object(
                dict{
                  "bottom": JsValue.toUnknown(0),
                  "right": JsValue.toUnknown(0),
                },
              ),
            ])}
          >
            <BetaFeaturesUi.CharProgress count={String.length(feedback)} max=maxFeedbackLength />
          </NativeView>
        </NativeView>
        <NativeView style={Style.Array([RescriptUi.gapSm])}>
          <BetaFeaturesUi.Button
            label={l(Lingui.msgTag`Submit`)}
            size=#large
            color=#primary
            disabled={!canSubmit}
            onPress={() =>
              switch selectedFeatureKey {
              | Some(key) if JsValue.isTruthy(key) => onSubmit(key)
              | _ => ()
              }}
          >
            <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Submit feedback`)}</BadgeUi.ButtonText>
          </BetaFeaturesUi.Button>
          <BetaFeaturesUi.Button
            label={l(Lingui.msgTag`Cancel`)}
            size=#large
            color=#secondary
            onPress={() =>
              BadgeUi.closeThen(control, () => {
                setFeedback("")
                setSelectedKey("")
              })}
          >
            <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Cancel`)}</BadgeUi.ButtonText>
          </BetaFeaturesUi.Button>
        </NativeView>
      </NativeView>
    </BadgeUi.DialogScrollableInner>
  })

  let make = \"BetaFeaturesFeedbackDialogInner"
}

let \"BetaFeaturesFeedbackDialog" = React.component((props: props) =>
  <BadgeUi.DialogOuter control={props.control} nativeOptions={{preventExpansion: true}}>
    <ModerationDialogUi.Handle />
    <DialogInner betaFeatures={props.betaFeatures} description={description(props)} />
    <ModerationDialogUi.Close />
  </BadgeUi.DialogOuter>
)

let make = \"BetaFeaturesFeedbackDialog"
