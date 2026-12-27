module Style = NativeStyle
let topicCount = 3
let ellipsisIcon = SvgIconDotGrid.\"DotGrid3x1_Stroke2_Corner0_Rounded"
let trendingIcon = SvgIconTrending.\"Trending3_Stroke2_Corner1_Rounded"
let rowGap = Style.Object(dict{"gap": JsValue.toUnknown(6)})
let rankStyle = Style.Object(dict{"fontVariant": JsValue.toUnknown(["tabular-nums"])})
let borderStyle = rank => rank < Int.toFloat(topicCount) ? RescriptUi.borderB : Style.False

module TrendRow = {
  type props = {
    trend: TrendView.t,
    rank: float,
    feedSliceIndex: float,
    recId?: string,
    onPress?: unit => unit,
  }

  @react.componentWithProps
  let make = ({trend, rank, feedSliceIndex, ?recId, ?onPress}: props) => {
    let theme = RescriptUi.useTheme()
    let {translate, i18n} = Lingui.useLingui()
    let actors = TrendingPresentation.useModerateTrendingActors(trend.actors)
    let formattedPostCount = React.useMemo2(
      () => Format.formatCount(i18n, trend.postCount),
      (i18n, trend.postCount),
    )
    TrendingTopics.useTrendingTopicSeen(
      #interstitial,
      TrendingTopics.getTrendingTopicFeedUri(trend :> TrendingTopics.linkOnly),
      rank,
      recId,
      Some(feedSliceIndex),
    )
    <TrendingPresentation.TrendLink
      testID=trend.link
      label={translate(Lingui.msgTag`Browse topic ${Lingui.Text(trend.displayName)}`)}
      to=trend.link
      ?onPress
      style={Style.Array([borderStyle(rank), Style.Object(theme.atoms.border_contrast_low)])}
      pressableComponent=NativeControls.pressableComponent
    >
      {({hovered, pressed}) => <>
        <SubtleHover hover={hovered || pressed} native=true />
        <NativeView.Styled
          style={Style.Array([
            RescriptUi.wFull,
            RescriptUi.flexRow,
            RescriptUi.flexRow,
            Style.Object(
              dict{
                "gap": JsValue.toUnknown(6),
                "padding": JsValue.toUnknown(14),
                "paddingLeft": JsValue.toUnknown(16),
              },
            ),
          ])}
        >
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.textMd,
              RescriptUi.fontSemiBold,
              Style.Object(RescriptUi.textContrastLow(theme.atoms)),
              rankStyle,
            ])}
          >
            {Lingui.trans(
              Lingui.msg({
                message: Lingui.macroTemplate`${Lingui.Number(rank)}.`,
                comment: "The trending topic rank, i.e. \"1. March Madness\", \"2. The Bachelor\"",
              }),
            )}
          </RescriptUi.Text>
          <NativeView.Styled style={Style.Array([RescriptUi.flex1, RescriptUi.gapXs])}>
            <RescriptUi.Text
              style={Style.Array([RescriptUi.textMd, RescriptUi.fontMedium])} numberOfLines=2.0
            >
              {React.string(trend.displayName)}
            </RescriptUi.Text>
            <NativeView.Styled
              style={Style.Array([RescriptUi.flexRow, RescriptUi.gapSm, RescriptUi.alignCenter])}
            >
              {Array.length(actors) > 0 ? <AvatarStack size=24.0 profiles=actors /> : React.null}
              <RescriptUi.Text
                style={Style.Array([
                  RescriptUi.textSm,
                  Style.Object(theme.atoms.text_contrast_medium),
                ])}
                numberOfLines=1.0
              >
                {
                  let postCount = trend.postCount
                  Lingui.trans(
                    Lingui.msg({
                      message: `${formattedPostCount} ${Lingui.pluralText(
                          postCount,
                          {one: "post", other: "posts"},
                        )}`,
                      comment: "'{postCount} {posts}', e.g., '1.2K posts'",
                    }),
                  )
                }
              </RescriptUi.Text>
            </NativeView.Styled>
          </NativeView.Styled>
        </NativeView.Styled>
      </>}
    </TrendingPresentation.TrendLink>
  }
}

module Skeleton = {
  type props = {rank: float}

  @react.componentWithProps
  let make = ({rank}: props) => {
    let theme = RescriptUi.useTheme()
    <NativeView.Styled
      style={Style.Array([
        RescriptUi.wFull,
        RescriptUi.flexRow,
        RescriptUi.pxLg,
        RescriptUi.pyLg,
        RescriptUi.flexRow,
        borderStyle(rank),
        Style.Object(theme.atoms.border_contrast_low),
        rowGap,
      ])}
    >
      <LoadingPlaceholder
        width={LoadingPlaceholder.Number(17.0)}
        height={LoadingPlaceholder.Number(17.0)}
        style={Style.Array([RescriptUi.roundedFull])}
      />
      <NativeView.Styled style={Style.Array([RescriptUi.flex1, RescriptUi.gapXs])}>
        <NativeView.Styled
          style={Style.Array([RescriptUi.flexRow, RescriptUi.gapSm, RescriptUi.alignCenter])}
        >
          <LoadingPlaceholder
            width={LoadingPlaceholder.Number(70.0)} height={LoadingPlaceholder.Number(17.0)}
          />
          <LoadingPlaceholder
            width={LoadingPlaceholder.Number(40.0)} height={LoadingPlaceholder.Number(17.0)}
          />
          <LoadingPlaceholder
            width={LoadingPlaceholder.Number(60.0)} height={LoadingPlaceholder.Number(17.0)}
          />
        </NativeView.Styled>
        <LoadingPlaceholder
          width={LoadingPlaceholder.Number(24.0)}
          height={LoadingPlaceholder.Number(24.0)}
          style={Style.Array([RescriptUi.roundedFull])}
        />
      </NativeView.Styled>
    </NativeView.Styled>
  }
}

type props = {feedSliceIndex: float}

module Inner = {
  @react.componentWithProps
  let make = ({feedSliceIndex}: props) => {
    let theme = RescriptUi.useTheme()
    let {translate} = Lingui.useLingui()
    let gutters = RescriptUi.useBaseGutters((0.0, #base))
    let analytics = PostUi.useAnalytics()
    let trendingPrompt = DraftUi.usePromptControl()
    let {setTrendingDisabled} = TrendingPresentation.useTrendingSettingsApi()
    let query = UseGetTrendsQuery.useGetTrendsQuery(Some({limit: Int.toFloat(topicCount)}))
    let trending = ReactQuery.fullData(query)
    let error = ReactQuery.fullErrorObserved(query)
    let isLoading = ReactQuery.fullLoadingObserved(query)
    let isRefetching = ReactQuery.fullRefetchingObserved(query)
    switch TrendingPresentation.phase(~error, ~isLoading, ~isRefetching, trending) {
    | Hidden => React.null
    | (Loading | Topics(_)) as phase =>
      <>
        <NativeView.Styled
          style={Style.Array([
            gutters,
            RescriptUi.ptXs,
            RescriptUi.pbLg,
            RescriptUi.gapXs,
            RescriptUi.borderT,
            Style.Object(theme.atoms.border_contrast_low),
            Style.Object(theme.atoms.bg_contrast_25),
          ])}
        >
          <NativeView.Styled
            style={Style.Array([
              RescriptUi.relative,
              RescriptUi.z20,
              RescriptUi.plXs,
              RescriptUi.flexRow,
              RescriptUi.alignCenter,
              RescriptUi.justifyBetween,
              RescriptUi.gapSm,
            ])}
          >
            <NativeView.Styled
              style={Style.Array([
                RescriptUi.flexRow,
                RescriptUi.alignCenter,
                RescriptUi.justifyBetween,
                RescriptUi.gapXs,
              ])}
            >
              {React.jsx(
                trendingIcon,
                dict{
                  "width": JsValue.toUnknown(18),
                  "fill": JsValue.toUnknown(RescriptUi.color(theme.atoms.text)),
                },
              )}
              <RescriptUi.Text
                style={Style.Array([RescriptUi.textMd, RescriptUi.fontMedium])} numberOfLines=1.0
              >
                {Lingui.trans(Lingui.msgTag`Trending`)}
              </RescriptUi.Text>
            </NativeView.Styled>
            <NativeView.Styled
              style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapXs])}
            >
              <TrendingPresentation.BrowseLink
                label={translate(Lingui.msgTag`See more trending topics`)} to="/search"
              >
                {interaction => TrendingPresentation.renderSeeMore(theme, interaction)}
              </TrendingPresentation.BrowseLink>
              <TrendingPresentation.OptionsButton
                variant=#ghost
                size=#medium
                color=#secondary
                shape=#round
                label={translate(Lingui.msgTag`Trending options`)}
                onPress={() => BadgeUi.openDialog(trendingPrompt)}
                style={Style.Array([RescriptUi.bgTransparent])}
              >
                <TrendingPresentation.ButtonIcon icon=ellipsisIcon size=#md />
              </TrendingPresentation.OptionsButton>
            </NativeView.Styled>
          </NativeView.Styled>
          <NativeView.Styled
            style={Style.Array([
              RescriptUi.relative,
              RescriptUi.z10,
              RescriptUi.roundedXl,
              Style.Object(RescriptUi.shadowMd(theme.atoms)),
            ])}
          >
            <NativeView.Styled
              style={Style.Array([
                RescriptUi.overflowHidden,
                RescriptUi.border,
                RescriptUi.roundedXl,
                Style.Object(theme.atoms.bg),
                Style.Object(theme.atoms.border_contrast_low),
              ])}
            >
              {switch phase {
              | TrendingPresentation.Loading =>
                JsArray.fromLengthWithIndex({length: Int.toFloat(topicCount)}, (_, index) =>
                  <Skeleton key={Int.toString(index)} rank={Int.toFloat(index + 1)} />
                )->React.array
              | Topics(data) =>
                data.trends
                ->Array.mapWithIndex((trend, index) => {
                  let rank = Int.toFloat(index + 1)
                  <TrendRow
                    key=trend.link
                    trend
                    rank
                    feedSliceIndex
                    recId=?data.recId
                    onPress={() =>
                      PostUi.metric(
                        analytics,
                        "trendingTopic:click",
                        dict{
                          "context": JsValue.toUnknown("interstitial"),
                          "feedUri": JsValue.toUnknown(
                            TrendingTopics.getTrendingTopicFeedUri(
                              trend :> TrendingTopics.linkOnly,
                            ),
                          ),
                          "rank": JsValue.toUnknown(rank),
                          "feedSliceIndex": JsValue.toUnknown(feedSliceIndex),
                          "recId": JsValue.toUnknown(data.recId),
                        },
                      )}
                  />
                })
                ->React.array
              | Hidden => React.null
              }}
            </NativeView.Styled>
          </NativeView.Styled>
        </NativeView.Styled>
        <TrendingPresentation.Prompt
          control=trendingPrompt
          onConfirm={() => {
            PostUi.metric(
              analytics,
              "trendingTopics:hide",
              dict{"context": JsValue.toUnknown("interstitial")},
            )
            setTrendingDisabled(true)
          }}
        />
      </>
    }
  }
}

@react.componentWithProps
let \"FeedTrendingTopicsInterstitial" = ({feedSliceIndex}: props) => {
  let {enabled} = TrendingPresentation.useTrendingConfig()
  let {trendingDisabled} = TrendingPresentation.useTrendingSettings()
  let {rightNavVisible} = RescriptUi.useLayoutBreakpoints()
  enabled && !trendingDisabled && !rightNavVisible ? <Inner feedSliceIndex /> : React.null
}
