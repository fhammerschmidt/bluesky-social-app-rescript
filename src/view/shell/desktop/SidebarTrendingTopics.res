module Style = NativeStyle
type emptyProps = {}
let ellipsisIcon = SvgIconDotGrid.\"DotGrid3x1_Stroke2_Corner0_Rounded"
let trendingIcon = SvgIconTrending.\"Trending3_Stroke2_Corner1_Rounded"
let rankWidth = Style.Object(dict{"minWidth": JsValue.toUnknown(16)})

module Inner = {
  @react.componentWithProps
  let make = (_: emptyProps) => {
    let theme = RescriptUi.useTheme()
    let {translate} = Lingui.useLingui()
    let analytics = PostUi.useAnalytics()
    let features = PostUi.features(analytics)
    let exploreTopicCount = TrendingPresentation.getValue(
      features,
      TrendingPresentation.topicsFeature(features),
      UseGetTrendsQuery.\"DEFAULT_LIMIT",
    )
    let trendingPrompt = DraftUi.usePromptControl()
    let {setTrendingDisabled} = TrendingPreferences.useTrendingSettingsApi()
    let query = UseGetTrendsQuery.useGetTrendsQuery(Some({refetchOnWindowFocus: true}))
    let trending = ReactQuery.fullData(query)
    let error = ReactQuery.fullErrorObserved(query)
    let isLoading = ReactQuery.fullLoadingObserved(query)
    let onConfirmHide = () => {
      PostUi.metric(analytics, "trendingTopics:hide", dict{"context": JsValue.toUnknown("sidebar")})
      setTrendingDisabled(true)
    }
    switch TrendingPresentation.phase(~error, ~isLoading, trending) {
    | Hidden => React.null
    | (Loading | Topics(_)) as phase =>
      <>
        <NativeView.Styled
          style={Style.Array([
            RescriptUi.pLg,
            RescriptUi.roundedMd,
            RescriptUi.border,
            Style.Object(theme.atoms.border_contrast_low),
          ])}
        >
          <NativeView.Styled
            style={Style.Array([
              RescriptUi.flexRow,
              RescriptUi.alignCenter,
              RescriptUi.gapXs,
              RescriptUi.pbMd,
            ])}
          >
            {React.jsx(
              trendingIcon,
              dict{
                "width": JsValue.toUnknown(16),
                "height": JsValue.toUnknown(16),
                "fill": JsValue.toUnknown(RescriptUi.color(theme.atoms.text)),
              },
            )}
            <RescriptUi.Text
              style={Style.Array([RescriptUi.flex1, RescriptUi.textMd, RescriptUi.fontSemiBold])}
            >
              {Lingui.trans(Lingui.msgTag`Trending`)}
            </RescriptUi.Text>
            {exploreTopicCount > UseGetTrendsQuery.\"DEFAULT_LIMIT"
              ? <TrendingPresentation.BrowseLink
                  label={translate(Lingui.msgTag`See more trending topics`)} to="/search"
                >
                  {interaction => TrendingPresentation.renderSeeMore(theme, interaction)}
                </TrendingPresentation.BrowseLink>
              : React.null}
            <TrendingPresentation.OptionsButton
              variant=#ghost
              size=#tiny
              color=#secondary
              shape=#round
              label={translate(Lingui.msgTag`Trending options`)}
              onPress={() => BadgeUi.openDialog(trendingPrompt)}
              style={Style.Array([RescriptUi.bgTransparent])}
            >
              <TrendingPresentation.ButtonIcon icon=ellipsisIcon size=#xs />
            </TrendingPresentation.OptionsButton>
          </NativeView.Styled>
          <NativeView.Styled style={Style.Array([RescriptUi.gapXs])}>
            {switch phase {
            | TrendingPresentation.Loading =>
              JsArray.fromLengthWithIndex({length: UseGetTrendsQuery.\"DEFAULT_LIMIT"}, (_, i) =>
                <NativeView.Styled
                  key={Int.toString(i)}
                  style={Style.Array([
                    RescriptUi.flexRow,
                    RescriptUi.alignCenter,
                    RescriptUi.gapSm,
                  ])}
                >
                  <RescriptUi.Text
                    style={Style.Array([
                      RescriptUi.textSm,
                      Style.Object(RescriptUi.textContrastLow(theme.atoms)),
                      rankWidth,
                    ])}
                  >
                    {React.int(i + 1)}
                    {React.string(".")}
                  </RescriptUi.Text>
                  <NativeView
                    style={Style.Array([
                      RescriptUi.roundedXs,
                      Style.Object(RescriptUi.bgContrast50(theme.atoms)),
                      Style.Object(
                        dict{
                          "height": JsValue.toUnknown(14),
                          "width": JsValue.toUnknown(i->Int.mod(2) === 0 ? 80 : 100),
                        },
                      ),
                    ])}
                  />
                </NativeView.Styled>
              )->React.array
            | Topics(data) =>
              <>
                {JsArray.slice(data.trends, 0.0, UseGetTrendsQuery.\"DEFAULT_LIMIT")
                ->Array.mapWithIndex((topic, i) => {
                  let rank = Int.toFloat(i + 1)
                  <TrendingPresentation.TopicLink
                    key=topic.link
                    topic
                    metricContext=#sidebar
                    rank
                    recId=?data.recId
                    onPress={() =>
                      PostUi.metric(
                        analytics,
                        "trendingTopic:click",
                        dict{
                          "context": JsValue.toUnknown("sidebar"),
                          "feedUri": JsValue.toUnknown(
                            TrendingTopics.getTrendingTopicFeedUri(
                              topic :> TrendingTopics.linkOnly,
                            ),
                          ),
                          "rank": JsValue.toUnknown(rank),
                          "recId": JsValue.toUnknown(data.recId),
                        },
                      )}
                  >
                    {ReactElements.RenderChild.renderer(({hovered}: RescriptUi.interaction) =>
                      <NativeView.Styled
                        style={Style.Array([
                          RescriptUi.flex1,
                          RescriptUi.flexRow,
                          RescriptUi.gapXs,
                        ])}
                      >
                        <RescriptUi.Text
                          style={Style.Array([
                            RescriptUi.textSm,
                            RescriptUi.leadingSnug,
                            Style.Object(RescriptUi.textContrastLow(theme.atoms)),
                            rankWidth,
                          ])}
                        >
                          {React.float(rank)}
                          {React.string(".")}
                        </RescriptUi.Text>
                        <RescriptUi.Text
                          style={Style.Array([
                            RescriptUi.flex1,
                            RescriptUi.textSm,
                            RescriptUi.leadingSnug,
                            hovered
                              ? Style.Array([Style.Object(theme.atoms.text), RescriptUi.underline])
                              : Style.Object(theme.atoms.text_contrast_medium),
                          ])}
                        >
                          {React.string(
                            switch TrendView.displayNameNullable(topic) {
                            | Nullable.Value(name) => name
                            | _ => TrendView.topic(topic)
                            },
                          )}
                        </RescriptUi.Text>
                      </NativeView.Styled>
                    )}
                  </TrendingPresentation.TopicLink>
                })
                ->React.array}
              </>
            | Hidden => React.null
            }}
          </NativeView.Styled>
        </NativeView.Styled>
        <TrendingPresentation.Prompt control=trendingPrompt onConfirm=onConfirmHide />
      </>
    }
  }
}

@react.componentWithProps
let \"SidebarTrendingTopics" = (_: emptyProps) => {
  let {enabled} = ServiceConfigProvider.useTrendingConfig()
  let {trendingDisabled} = TrendingPreferences.useTrendingSettings()
  enabled && !trendingDisabled ? <Inner /> : React.null
}

let make = \"SidebarTrendingTopics"
