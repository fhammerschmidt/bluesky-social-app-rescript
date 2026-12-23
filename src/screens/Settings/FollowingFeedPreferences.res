module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

let lookup = (prefs: Nullable.t<SettingsFeedUi.feedViewPreferences>, field) =>
  switch prefs {
  | Nullable.Value(prefs) => field(prefs)
  | _ => Nullable.undefined
  }

let effective = (
  variables,
  preferences: Nullable.t<SettingsFeedUi.preferences>,
  field: SettingsFeedUi.feedViewPreferences => Nullable.t<bool>,
) =>
  switch lookup(variables, field) {
  | Nullable.Value(value) => Bindings.JsValue.isTruthy(value)
  | _ =>
    switch preferences {
    | Nullable.Value(prefs) => lookup(prefs.feedViewPrefs, field)->Bindings.JsValue.isTruthy
    | _ => false
    }
  }

type props = {key?: string}

let \"FollowingFeedPreferencesScreen" = React.component((_props: props) => {
  let {translate: l} = Lingui.useLingui()
  let {data: preferences} = SettingsFeedUi.usePreferencesQuery()
  let {mutate: setFeedViewPref, variables} = SettingsFeedUi.useSetFeedViewPreferencesMutation()
  let showReplies = !effective(variables, preferences, prefs => prefs.SettingsFeedUi.hideReplies)
  let showReposts = !effective(variables, preferences, prefs => prefs.SettingsFeedUi.hideReposts)
  let showQuotePosts = !effective(variables, preferences, prefs =>
    prefs.SettingsFeedUi.hideQuotePosts
  )
  let mergeFeedEnabled = effective(variables, preferences, prefs =>
    prefs.SettingsFeedUi.lab_mergeFeedEnabled
  )
  <SettingsScreenUi.Screen testID="followingFeedPreferencesScreen">
    <SettingsScreenUi.HeaderOuter>
      <SettingsScreenUi.BackButton />
      <SettingsScreenUi.HeaderContent>
        <SettingsScreenUi.TitleText>
          {Lingui.trans(Lingui.msg({message: "Following Feed Preferences"}))}
        </SettingsScreenUi.TitleText>
      </SettingsScreenUi.HeaderContent>
      <SettingsScreenUi.HeaderSlot />
    </SettingsScreenUi.HeaderOuter>
    <SettingsScreenUi.Content>
      <SettingsList.ContainerComponent>
        <SettingsList.ItemComponent>
          <SettingsFeedUi.Tip kind=#tip style={Style.Array([RescriptUi.flex1])}>
            {Lingui.trans(
              Lingui.msg({message: "These settings only apply to the Following feed."}),
            )}
          </SettingsFeedUi.Tip>
        </SettingsList.ItemComponent>
        <SettingsScreenUi.Toggle.Item
          kind=#checkbox
          name="show-replies"
          label={l(Lingui.msgTag`Show replies`)}
          value=showReplies
          onChange={value => setFeedViewPref({hideReplies: !value})}
        >
          <SettingsList.ItemComponent>
            <SettingsList.ItemIconComponent icon=SvgIconBubble.\"Bubbles_Stroke2_Corner2_Rounded" />
            <SettingsList.ItemTextComponent>
              {Lingui.trans(Lingui.msg({message: "Show replies"}))}
            </SettingsList.ItemTextComponent>
            <SettingsScreenUi.Toggle.Platform />
          </SettingsList.ItemComponent>
        </SettingsScreenUi.Toggle.Item>
        <SettingsScreenUi.Toggle.Item
          kind=#checkbox
          name="show-reposts"
          label={l(Lingui.msgTag`Show reposts`)}
          value=showReposts
          onChange={value => setFeedViewPref({hideReposts: !value})}
        >
          <SettingsList.ItemComponent>
            <SettingsList.ItemIconComponent icon=SvgIconRepost.\"Repost_Stroke2_Corner2_Rounded" />
            <SettingsList.ItemTextComponent>
              {Lingui.trans(Lingui.msg({message: "Show reposts"}))}
            </SettingsList.ItemTextComponent>
            <SettingsScreenUi.Toggle.Platform />
          </SettingsList.ItemComponent>
        </SettingsScreenUi.Toggle.Item>
        <SettingsScreenUi.Toggle.Item
          kind=#checkbox
          name="show-quotes"
          label={l(Lingui.msgTag`Show quote posts`)}
          value=showQuotePosts
          onChange={value => setFeedViewPref({hideQuotePosts: !value})}
        >
          <SettingsList.ItemComponent>
            <SettingsList.ItemIconComponent
              icon=SvgIconQuote.\"CloseQuote_Stroke2_Corner1_Rounded"
            />
            <SettingsList.ItemTextComponent>
              {Lingui.trans(Lingui.msg({message: "Show quote posts"}))}
            </SettingsList.ItemTextComponent>
            <SettingsScreenUi.Toggle.Platform />
          </SettingsList.ItemComponent>
        </SettingsScreenUi.Toggle.Item>
        <SettingsList.DividerComponent />
        <SettingsList.GroupComponent>
          <SettingsList.ItemIconComponent icon=SvgIconBeaker.\"Beaker_Stroke2_Corner2_Rounded" />
          <SettingsList.ItemTextComponent>
            {Lingui.trans(Lingui.msg({message: "Experimental"}))}
          </SettingsList.ItemTextComponent>
          <SettingsScreenUi.Toggle.Item
            kind=#checkbox
            name="merge-feed"
            label={l(Lingui.msgTag`Show samples of your saved feeds in your Following feed`)}
            value=mergeFeedEnabled
            onChange={value => setFeedViewPref({lab_mergeFeedEnabled: value})}
            style={Style.Array([RescriptUi.wFull, RescriptUi.gapMd])}
          >
            <SettingsScreenUi.Toggle.LabelText style={Style.Array([RescriptUi.flex1])}>
              {Lingui.trans(
                Lingui.msg({message: "Show samples of your saved feeds in your Following feed"}),
              )}
            </SettingsScreenUi.Toggle.LabelText>
            <SettingsScreenUi.Toggle.Platform />
          </SettingsScreenUi.Toggle.Item>
        </SettingsList.GroupComponent>
      </SettingsList.ContainerComponent>
    </SettingsScreenUi.Content>
  </SettingsScreenUi.Screen>
})
