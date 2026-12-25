module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type verificationPrefs = {hideBadges: bool}
type preferences = {verificationPrefs: verificationPrefs}
type query = {data: Nullable.t<preferences>}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => query = "usePreferencesQuery"

type mutation = {mutate: verificationPrefs => unit, isPending: bool}

@module("#/state/queries/preferences")
external useSetVerificationPrefsMutation: unit => mutation = "useSetVerificationPrefsMutation"

@module("#/alf") external useGutters: array<[#base]> => Style.t = "useGutters"

module Tip = {
  type props = {@as("type") kind: [#tip], style: Style.t, children: React.element}
  @module("#/components/Admonition") external make: React.component<props> = "Admonition"
}

module LearnMore = {
  type props = {
    overridePresentation: bool,
    to: string,
    label: string,
    onPress: unit => unit,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "InlineLinkText"
}

module Inner = {
  @react.component
  let make = (~preferences: preferences) => {
    let {translate: l} = Lingui.useLingui()
    let {hideBadges} = preferences.verificationPrefs
    let {mutate, isPending} = useSetVerificationPrefsMutation()
    <SettingsScreenUi.Toggle.Item
      kind=#checkbox
      name="hideBadges"
      label={l(Lingui.msgTag`Hide verification badges`)}
      value=hideBadges
      disabled=isPending
      onChange={value => mutate({hideBadges: value})}
    >
      <SettingsList.ItemComponent>
        <SettingsList.ItemIconComponent
          icon=SvgIconCircleCheck.\"CircleCheck_Stroke2_Corner0_Rounded"
        />
        <SettingsList.ItemTextComponent>
          {Lingui.trans(Lingui.msgTag`Hide verification badges`)}
        </SettingsList.ItemTextComponent>
        <SettingsScreenUi.Toggle.Platform />
      </SettingsList.ItemComponent>
    </SettingsScreenUi.Toggle.Item>
  }
}

type screenProps = {}

let \"Screen" = React.component((_props: screenProps) => {
  let {translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let gutters = useGutters([#base])
  let {data: preferences} = usePreferencesQuery()
  <SettingsScreenUi.Screen testID="ModerationVerificationSettingsScreen">
    <SettingsScreenUi.HeaderOuter>
      <SettingsScreenUi.BackButton />
      <SettingsScreenUi.HeaderContent>
        <SettingsScreenUi.TitleText>
          {Lingui.trans(Lingui.msgTag`Verification Settings`)}
        </SettingsScreenUi.TitleText>
      </SettingsScreenUi.HeaderContent>
      <SettingsScreenUi.HeaderSlot />
    </SettingsScreenUi.HeaderOuter>
    <SettingsScreenUi.Content>
      <SettingsList.ContainerComponent>
        <SettingsList.ItemComponent>
          <Tip kind=#tip style={Style.Array([RescriptUi.flex1])}>
            {Lingui.transWithComponents(
              Lingui.msg({
                message: "Verifications on Bluesky work differently than on other platforms. <0>Learn more here.</0>",
              }),
              dict{
                "0": <LearnMore
                  overridePresentation=true
                  to=VerificationUi.learnMoreUrl
                  label={l(Lingui.msg({message: "Learn more", context: "english-only-resource"}))}
                  onPress={() =>
                    PostUi.metric(
                      ax,
                      "verification:learn-more",
                      dict{"location": Bindings.JsValue.toUnknown("verificationSettings")},
                    )}
                >
                  {React.null}
                </LearnMore>,
              },
            )}
          </Tip>
        </SettingsList.ItemComponent>
        {switch preferences {
        | Nullable.Value(preferences) if Bindings.JsValue.isTruthy(preferences) =>
          <Inner preferences />
        | _ =>
          <Bindings.NativeView
            style={Style.Array([gutters, RescriptUi.justifyCenter, RescriptUi.alignCenter])}
          >
            <SettingsActivityUi.Loader size=#xl />
          </Bindings.NativeView>
        }}
      </SettingsList.ContainerComponent>
    </SettingsScreenUi.Content>
  </SettingsScreenUi.Screen>
})

let make = \"Screen"
