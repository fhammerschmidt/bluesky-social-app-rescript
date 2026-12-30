module Style = NativeStyle

type props = {
  children: React.element,
  screenTitle?: string,
  infoText?: string,
  rightHeaderSlot?: React.element,
}

@get external screenTitle: props => Nullable.t<string> = "screenTitle"
@get external infoText: props => Nullable.t<string> = "infoText"
@get external rightHeaderSlot: props => Nullable.t<React.element> = "rightHeaderSlot"

@react.componentWithProps
let make = (props: props) => {
  let children = props.children
  let screenTitle = screenTitle(props)
  let infoText = infoText(props)
  let rightHeaderSlot = rightHeaderSlot(props)
  let {translate} = Lingui.useLingui()
  let analytics = PostUi.useAnalytics()
  let copy = UseAgeAssuranceCopy.useAgeAssuranceCopy()
  let aa = AgeAssuranceUi.useAgeAssurance()
  if aa.state.access == aa.access.full {
    children
  } else {
    <LayoutHeaderUi.Screen>
      <LayoutHeaderUi.Outer>
        <LayoutHeaderUi.BackButton />
        <LayoutHeaderUi.Content align=#left>
          <LayoutHeaderUi.TitleText>
            {switch screenTitle {
            | Nullable.Value(title) => React.string(title)
            | _ => React.jsx(Lingui.transComponent, Lingui.msgTag`Unavailable`)
            }}
          </LayoutHeaderUi.TitleText>
        </LayoutHeaderUi.Content>
        {switch rightHeaderSlot {
        | Nullable.Value(slot) => slot
        | _ => <LayoutHeaderUi.Slot />
        }}
      </LayoutHeaderUi.Outer>
      <SettingsScreenUi.Content>
        <NativeView style={Style.Array([RescriptUi.pLg])}>
          {if (
            switch aa.state.error {
            | Some(#config) => true
            | _ => false
            }
          ) {
            <NativeView style={Style.Array([RescriptUi.pbLg])}>
              <AgeAssuranceErrors />
            </NativeView>
          } else {
            ReactElements.falseNode
          }}
          <NativeView style={Style.Array([RescriptUi.alignStart, RescriptUi.pbLg])}>
            <AgeAssuranceBadge />
          </NativeView>
          <NativeView style={Style.Array([RescriptUi.gapSm, RescriptUi.pbLg])}>
            <RescriptUi.Text
              style={Style.Array([RescriptUi.textXl, RescriptUi.leadingSnug, RescriptUi.fontBold])}
            >
              {React.jsx(
                Lingui.transComponent,
                Lingui.msgTag`We're sorry, you cannot access this screen at this time.`,
              )}
            </RescriptUi.Text>
            <RescriptUi.Text style={Style.Array([RescriptUi.textMd, RescriptUi.leadingSnug])}>
              {React.string(copy.notice)}
            </RescriptUi.Text>
          </NativeView>
          <NativeView
            style={Style.Array([
              RescriptUi.flexRow,
              RescriptUi.justifyBetween,
              RescriptUi.alignCenter,
              RescriptUi.pbXl,
            ])}
          >
            <AgeAssuranceUi.AccountLink
              label={translate(Lingui.msgTag`Go to account settings`)}
              to="/settings/account"
              size=#small
              variant=#solid
              color=#primary
              onPress={() =>
                PostUi.metricEvent(
                  analytics,
                  MetricEvent.ageAssuranceNavigateToSettings,
                  {},
                )->ignore}
            >
              <BadgeUi.ButtonText>
                {React.jsx(Lingui.transComponent, Lingui.msgTag`Go to account settings`)}
              </BadgeUi.ButtonText>
              <AgeAssuranceUi.ButtonIcon
                icon=SvgIconChevron.\"ChevronRight_Stroke2_Corner0_Rounded" position=#right
              />
            </AgeAssuranceUi.AccountLink>
          </NativeView>
          {switch infoText {
          | Nullable.Value(text) if text != "" =>
            <AgeAssuranceUi.Admonition.Tip kind=#tip>
              {React.string(text)}
            </AgeAssuranceUi.Admonition.Tip>
          | _ => ReactElements.FalsyChild.make(JsValue.toUnknown(infoText))
          }}
        </NativeView>
      </SettingsScreenUi.Content>
    </LayoutHeaderUi.Screen>
  }
}

let \"AgeRestrictedScreen" = make
