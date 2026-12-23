module Lingui = Bindings.Lingui
module Toggle = SettingsScreenUi.Toggle

type appState = {hidePostViewCounts: Nullable.t<bool>}
type prefs = {bskyAppState: appState}
type query = {data: Nullable.t<prefs>}

@module("#/state/queries/preferences")
external usePreferencesQuery: unit => query = "usePreferencesQuery"

@module("#/state/queries/preferences")
external useSetHidePostViewCountsMutation: unit => Bindings.ReactQuery.callbackMutationResult<
  bool,
> = "useSetHidePostViewCountsMutation"

@get external postViewCountsEnable: PostUi.features => string = "PostViewCountsEnable"
type logger
@get external analyticsLogger: PostUi.analytics => logger = "logger"
type safeError = {safeMessage: unknown}
@send external logError: (logger, string, safeError) => unit = "error"
@module("#/components/Toast") external showToast: string => unit = "show"
@module("#/lib/strings/errors") external isNetworkError: unknown => bool = "isNetworkError"

@module("#/state/preferences")
external useAutoplayDisabled: unit => Nullable.t<bool> = "useAutoplayDisabled"

@module("#/state/preferences")
external useSetAutoplayDisabled: unit => bool => unit = "useSetAutoplayDisabled"

@module("#/state/preferences/in-app-browser")
external useInAppBrowser: unit => Nullable.t<bool> = "useInAppBrowser"

@module("#/state/preferences/in-app-browser")
external useSetInAppBrowser: unit => bool => unit = "useSetInAppBrowser"

type trendingConfig = {enabled: bool}

type trendingSettings = {
  trendingDisabled: Nullable.t<bool>,
  trendingVideoDisabled: Nullable.t<bool>,
}

type trendingApi = {setTrendingDisabled: bool => unit, setTrendingVideoDisabled: bool => unit}

@module("#/state/service-config")
external useTrendingConfig: unit => trendingConfig = "useTrendingConfig"

@module("#/state/preferences/trending")
external useTrendingSettings: unit => trendingSettings = "useTrendingSettings"

@module("#/state/preferences/trending")
external useTrendingSettingsApi: unit => trendingApi = "useTrendingSettingsApi"

let linkRow = (to, label, icon, title) =>
  <SettingsList.LinkItemComponent to={SettingsList.Path(to)} label>
    <SettingsList.ItemIconComponent icon />
    <SettingsList.ItemTextComponent>{title}</SettingsList.ItemTextComponent>
  </SettingsList.LinkItemComponent>

let toggleRow = (icon, title) =>
  <SettingsList.ItemComponent>
    <SettingsList.ItemIconComponent icon />
    <SettingsList.ItemTextComponent>{title}</SettingsList.ItemTextComponent>
    <Toggle.Platform />
  </SettingsList.ItemComponent>

let settingsContext = () => dict{"context": Bindings.JsValue.toUnknown("settings")}

type props = {key?: string}

let \"ContentAndMediaSettingsScreen" = React.component((_props: props) => {
  let {translate: l} = Lingui.useLingui()
  let ax = PostUi.useAnalytics()
  let postViewCountsEnabled =
    ax->PostUi.features->PostUi.enabled(ax->PostUi.features->postViewCountsEnable)
  let {data: preferences} = usePreferencesQuery()
  let {
    mutate: setHidePostViewCounts,
    isPending: isSavingViewCounts,
  } = useSetHidePostViewCountsMutation()
  let onHidePostViewCountsChange = show => {
    ax->PostUi.metric(show ? "postViewCounts:show" : "postViewCounts:hide", settingsContext())
    setHidePostViewCounts(
      !show,
      {
        onError: error => {
          showToast(l(Lingui.msgTag`There was an issue saving your preference. Please try again.`))
          if !isNetworkError(Bindings.JsValue.toUnknown(error)) {
            ax
            ->analyticsLogger
            ->logError(
              "Failed to save post view count preference",
              {safeMessage: Bindings.JsValue.toUnknown(error)},
            )
          }
        },
      },
    )
  }
  let autoplayDisabledPref = useAutoplayDisabled()
  let setAutoplayDisabledPref = useSetAutoplayDisabled()
  let inAppBrowserPref = useInAppBrowser()
  let setUseInAppBrowser = useSetInAppBrowser()
  let {enabled: trendingEnabled} = useTrendingConfig()
  let {trendingDisabled, trendingVideoDisabled} = useTrendingSettings()
  let {setTrendingDisabled, setTrendingVideoDisabled} = useTrendingSettingsApi()
  <SettingsScreenUi.Screen>
    <SettingsScreenUi.HeaderOuter>
      <SettingsScreenUi.BackButton />
      <SettingsScreenUi.HeaderContent>
        <SettingsScreenUi.TitleText>
          {Lingui.trans(Lingui.msg({message: "Content and media"}))}
        </SettingsScreenUi.TitleText>
      </SettingsScreenUi.HeaderContent>
      <SettingsScreenUi.HeaderSlot />
    </SettingsScreenUi.HeaderOuter>
    <SettingsScreenUi.Content>
      <SettingsList.ContainerComponent>
        {linkRow(
          "/settings/saved-feeds",
          l(Lingui.msgTag`Manage saved feeds`),
          SvgIconHashtag.\"Hashtag_Stroke2_Corner0_Rounded",
          Lingui.trans(Lingui.msg({message: "Manage saved feeds"})),
        )}
        {linkRow(
          "/settings/threads",
          l(Lingui.msgTag`Thread preferences`),
          SvgIconBubbles.\"Bubbles_Stroke2_Corner2_Rounded",
          Lingui.trans(Lingui.msg({message: "Thread preferences"})),
        )}
        {linkRow(
          "/settings/following-feed",
          l(Lingui.msgTag`Following feed preferences`),
          SvgIconHome.\"Home_Stroke2_Corner2_Rounded",
          Lingui.trans(Lingui.msg({message: "Following feed preferences"})),
        )}
        {linkRow(
          "/settings/external-embeds",
          l(Lingui.msgTag`External media`),
          SvgIconMacintosh.\"Macintosh_Stroke2_Corner2_Rounded",
          Lingui.trans(Lingui.msg({message: "External media"})),
        )}
        {linkRow(
          "/settings/interests",
          l(Lingui.msgTag`Your interests`),
          SvgIconCircle.\"CircleInfo_Stroke2_Corner0_Rounded",
          Lingui.trans(Lingui.msg({message: "Your interests"})),
        )}
        <SettingsList.DividerComponent />
        {postViewCountsEnabled
          ? <>
              <Toggle.Item
                name="show_post_view_counts"
                testID="showPostViewCountsToggle"
                label={l(Lingui.msgTag`See view counts on your posts`)}
                value={switch preferences {
                | Nullable.Value(prefs) =>
                  prefs.bskyAppState.hidePostViewCounts !== Nullable.make(true)
                | _ => true
                }}
                disabled={!Bindings.JsValue.isTruthy(preferences) || isSavingViewCounts}
                onChange=onHidePostViewCountsChange
              >
                {toggleRow(
                  SvgIconEye.\"Eye_Stroke2_Corner0_Rounded",
                  Lingui.trans(Lingui.msg({message: "See view counts on your posts"})),
                )}
              </Toggle.Item>
              <SettingsList.DividerComponent />
            </>
          : React.null}
        {LanguagePickerUi.isNative
          ? <Toggle.Item
              name="use_in_app_browser"
              label={l(Lingui.msgTag`Use in-app browser to open links`)}
              value={inAppBrowserPref->Nullable.toOption->Option.getOr(false)}
              onChange={value => setUseInAppBrowser(value)}
            >
              {toggleRow(
                SvgIconWindow.\"Window_Stroke2_Corner2_Rounded",
                Lingui.trans(Lingui.msg({message: "Use in-app browser to open links"})),
              )}
            </Toggle.Item>
          : React.null}
        <Toggle.Item
          name="disable_autoplay"
          label={l(Lingui.msgTag`Autoplay videos and GIFs`)}
          value={!Bindings.JsValue.isTruthy(autoplayDisabledPref)}
          onChange={value => setAutoplayDisabledPref(!value)}
        >
          {toggleRow(
            SvgIconPlay.\"Play_Stroke2_Corner2_Rounded",
            Lingui.trans(Lingui.msg({message: "Autoplay videos and GIFs"})),
          )}
        </Toggle.Item>
        {trendingEnabled
          ? <>
              <SettingsList.DividerComponent />
              <Toggle.Item
                name="show_trending_topics"
                label={l(Lingui.msgTag`Enable trending topics`)}
                value={!Bindings.JsValue.isTruthy(trendingDisabled)}
                onChange={value => {
                  let hide = !value
                  ax->PostUi.metric(
                    hide ? "trendingTopics:hide" : "trendingTopics:show",
                    settingsContext(),
                  )
                  setTrendingDisabled(hide)
                }}
              >
                {toggleRow(
                  SvgIconTrending.\"Trending2_Stroke2_Corner2_Rounded",
                  Lingui.trans(Lingui.msg({message: "Enable trending topics"})),
                )}
              </Toggle.Item>
              <Toggle.Item
                name="show_trending_videos"
                label={l(Lingui.msgTag`Enable trending videos in your Discover feed`)}
                value={!Bindings.JsValue.isTruthy(trendingVideoDisabled)}
                onChange={value => {
                  let hide = !value
                  ax->PostUi.metric(
                    hide ? "trendingVideos:hide" : "trendingVideos:show",
                    settingsContext(),
                  )
                  setTrendingVideoDisabled(hide)
                }}
              >
                {toggleRow(
                  SvgIconTrending.\"Trending2_Stroke2_Corner2_Rounded",
                  Lingui.trans(
                    Lingui.msg({message: "Enable trending videos in your Discover feed"}),
                  ),
                )}
              </Toggle.Item>
            </>
          : React.null}
      </SettingsList.ContainerComponent>
    </SettingsScreenUi.Content>
  </SettingsScreenUi.Screen>
})
