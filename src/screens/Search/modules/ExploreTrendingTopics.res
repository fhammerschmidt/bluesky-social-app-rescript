module U = ExploreTrendingUi
module Ui = RescriptUi
module Style = NativeStyle
module View = NativeView
module V = JsValue
module Profile = ProfileModeration
module Trend = TrendView
module Lingui = Bindings.Lingui

let useRankWidth = () => {
  let {fonts} = U.useAlf()
  let nativeFontScale = U.useNativeFontScale()
  28. *. fonts.scaleMultiplier *. nativeFontScale
}

let useModerateTrendingActors = actors => {
  let moderationOpts = PostUi.useModerationOpts()
  React.useMemo2(() =>
    switch moderationOpts {
    | Nullable.Value(opts) =>
      actors
      ->Array.filter(actor => {
        let decision = Profile.moderate(actor, opts)
        !PostUi.filtered(Profile.ui(decision, "avatar")) &&
        !PostUi.blurred(Profile.ui(decision, "avatar"))
      })
      ->Array.slice(~start=0, ~end=3)
    | _ => []
    }
  , (actors, moderationOpts))
}

type rowProps = {
  trend: Trend.t,
  rank: float,
  recId?: string,
  children?: React.element,
  onPress?: unit => unit,
}

let \"TrendRow" = React.component((props: rowProps) => {
  let {trend, rank, ?recId, ?children, ?onPress} = props
  let t = Ui.useTheme()
  let {translate: l, i18n} = Lingui.useLingui()
  let gutters = U.useGutters((0., #base))
  let rankWidth = useRankWidth()
  let actors = useModerateTrendingActors(trend.actors)
  let formattedPostCount = TopicPickerUi.formatCount(i18n, trend.postCount)
  U.useTrendingTopicSeen(
    #explore,
    TrendingTopics.getTrendingTopicFeedUri(trend :> TrendingTopics.linkOnly),
    rank,
    recId,
  )

  let description = React.useMemo1(() =>
    switch trend.description {
    | Nullable.Value(description) if description !== "" =>
      let rt = SdkRichText.makeText({text: description})
      rt->SdkRichText.detectFacetsWithoutResolution
      Some(rt)
    | _ => None
    }
  , [trend.description])

  <U.Link
    testID=trend.link
    label={l(Lingui.msgTag`Browse topic ${Lingui.Text(trend.displayName)}`)}
    to=trend.link
    ?onPress
    style={Style.Array([SearchResultsUi.borderB, Style.Object(t.atoms.border_contrast_low)])}
    pressableComponent=NativeControls.pressableComponent
  >
    {({hovered, pressed}) => <>
      <U.SubtleHover hover={hovered || pressed} native=true />
      <View style={Style.Array([gutters, Ui.wFull, Ui.flexRow, TopicPickerUi.pyMd, Ui.gapSm])}>
        <Ui.Text
          style={Style.Array([
            Ui.flexShrink0,
            Ui.textMd,
            Ui.fontMedium,
            t.atoms->U.textContrastLow,
            Style.Object(
              dict{"width": V.toUnknown(rankWidth), "fontVariant": V.toUnknown(["tabular-nums"])},
            ),
          ])}
        >
          {Lingui.trans(
            Lingui.msg({
              message: Lingui.macroTemplate`${Lingui.Number(rank)}.`,
              comment: "The trending topic rank, i.e. \"1. March Madness\", \"2. The Bachelor\"",
            }),
          )}
        </Ui.Text>
        <View style={Style.Array([Ui.flex1, Ui.gap2xs])}>
          <Ui.Text
            style={Style.Array([Ui.textMd, Ui.fontSemiBold, Ui.leadingSnug])} numberOfLines=2.
          >
            {React.string(trend.displayName)}
          </Ui.Text>
          {switch description {
          | Some(value) =>
            <U.RichText
              value
              disableLinks=true
              style={Style.Array([Ui.textSm, Style.Object(t.atoms.text_contrast_medium)])}
              numberOfLines=2.
            />
          | None => React.null
          }}
          <View style={Style.Array([U.mtXs, Ui.flexRow, Ui.gapSm, Ui.alignCenter])}>
            {actors->Array.length > 0 ? <AvatarStack size=24. profiles=actors /> : React.null}
            <Ui.Text
              style={Style.Array([Ui.textSm, Style.Object(t.atoms.text_contrast_medium)])}
              numberOfLines=1.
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
            </Ui.Text>
          </View>
        </View>
        {/* TODO Add the image when a trending-topic image URL becomes available. */}
      </View>
      {children->Option.getOr(React.null)}
    </>}
  </U.Link>
})

let useCategoryDisplayName = category => {
  let {translate: l} = Lingui.useLingui()
  switch category {
  | Some("sports") => Nullable.make(l(Lingui.msg({message: "Sports"})))
  | Some("politics") => Nullable.make(l(Lingui.msg({message: "Politics"})))
  | Some("video-games") => Nullable.make(l(Lingui.msg({message: "Video Games"})))
  | Some("pop-culture") => Nullable.make(l(Lingui.msg({message: "Entertainment"})))
  | Some("news") => Nullable.make(l(Lingui.msg({message: "News"})))
  | _ => Nullable.null
  }
}

type skeletonProps = {children?: React.element}

let \"TrendingTopicRowSkeleton" = React.component((_: skeletonProps) => {
  let t = Ui.useTheme()
  let gutters = U.useGutters((0., #base))
  let rankWidth = useRankWidth()
  <View
    style={Style.Array([
      gutters,
      Ui.wFull,
      TopicPickerUi.pyMd,
      Ui.flexRow,
      Ui.gapSm,
      SearchResultsUi.borderB,
      Style.Object(t.atoms.border_contrast_low),
    ])}
  >
    <View
      style={Style.Array([Ui.flexShrink0, Style.Object(dict{"width": V.toUnknown(rankWidth)})])}
    >
      <U.Placeholder width=17. height=17. style={Style.Array([Ui.roundedFull])} />
    </View>
    <View style={Style.Array([Ui.flex1, Ui.gap2xs])}>
      <U.Placeholder width=90. height=17. />
      <View style={Style.Array([Ui.flexRow, Ui.gapSm, Ui.alignCenter])}>
        <U.Placeholder width=70. height=16. />
        <U.Placeholder width=40. height=16. />
        <U.Placeholder width=60. height=16. />
      </View>
      <View style={Style.Array([Ui.flexRow, Ui.gapSm, Ui.alignCenter])}>
        <U.Placeholder width=50. height=16. />
        <U.Placeholder width=70. height=16. />
        <U.Placeholder width=30. height=16. />
      </View>
      <View style={Style.Array([Ui.flex1, Ui.gapSm])}>
        <View style={Style.Array([U.mtXs, Ui.flexRow, Ui.gapSm, Ui.alignCenter])}>
          <U.Placeholder width=24. height=24. style={Style.Array([Ui.roundedFull])} />
          <U.Placeholder width=60. height=16. />
        </View>
      </View>
    </View>
    {/* TODO Image placeholder when images become available. */}
  </View>
})

module Container = {
  let make = ModuleHeader.\"Container"
}

module Icon = {
  let make = ModuleHeader.\"Icon"
}

module Ellipsis = {
  let make = ModuleHeader.\"EllipsisButton"
}

module Row = {
  let make = \"TrendRow"
}

module Skeleton = {
  let make = \"TrendingTopicRowSkeleton"
}

module Inner = {
  @react.component
  let make = () => {
    let ax = PostUi.useAnalytics()
    let {translate: l} = Lingui.useLingui()
    let features = ax->PostUi.features
    let topicCount = U.getValue(
      features,
      features->U.topicsFeature,
      UseGetTrendsQuery.\"DEFAULT_LIMIT",
    )
    let trendingPrompt = DraftUi.usePromptControl()
    let {setTrendingDisabled} = U.useTrendingSettingsApi()
    let query = UseGetTrendsQuery.useGetTrendsQuery(
      Some({
        fetchLimit: Math.min(topicCount * 2., UseGetTrendsQuery.\"DEFAULT_FETCH_LIMIT"),
        limit: topicCount,
      }),
    )
    let trending = ReactQuery.fullData(query)
    let error = ReactQuery.fullErrorObserved(query)
    let isLoading = ReactQuery.fullLoadingObserved(query)
    let isRefetching = ReactQuery.fullRefetchingObserved(query)
    let trends = trending->Option.map(data => data.trends)
    let noTopics =
      !isLoading &&
      !V.isTruthy(error) &&
      trends->Option.mapOr(true, items => items->Array.length === 0)
    let showLoading = isLoading || isRefetching
    if !showLoading && (V.isTruthy(error) || trends->Option.isNone || noTopics) {
      React.null
    } else {
      <>
        <View style={Style.Array([Ui.pbMd])}>
          <Container bottomBorder=true>
            <Icon icon={SvgIconTrending.\"Trending3_Stroke2_Corner1_Rounded"} size=#md />
            {React.jsx(
              ModuleHeader.\"TitleText",
              dict{"children": V.toUnknown(Lingui.trans(Lingui.msg({message: "Trending"})))},
            )}
            <Ellipsis
              label={l(Lingui.msg({message: "Trending options"}))}
              onPress={Nullable.make(() => trendingPrompt->BadgeUi.openDialog)}
            />
          </Container>
          {showLoading
            ? JsArray.fromLength({length: topicCount})
              ->Array.mapWithIndex((_, index) => <Skeleton key={Int.toString(index)} />)
              ->React.array
            : switch trending {
              | Some(data) =>
                data.trends
                ->Array.mapWithIndex((trend, index) => {
                  let rank = (index + 1)->Int.toFloat
                  <Row
                    key=trend.link
                    trend
                    rank
                    recId=?data.recId
                    onPress={() =>
                      ax->PostUi.metric(
                        "trendingTopic:click",
                        dict{
                          "context": V.toUnknown("explore"),
                          "feedUri": V.toUnknown(
                            TrendingTopics.getTrendingTopicFeedUri(
                              trend :> TrendingTopics.linkOnly,
                            ),
                          ),
                          "rank": V.toUnknown(rank),
                          "recId": V.toUnknown(data.recId),
                        },
                      )}
                  />
                })
                ->React.array
              | _ => React.null
              }}
        </View>
        <U.Prompt
          control=trendingPrompt
          onConfirm={() => {
            ax->PostUi.metric(
              "trendingTopics:hide",
              dict{"context": V.toUnknown("explore:trending")},
            )
            setTrendingDisabled(true)
          }}
        />
      </>
    }
  }
}

let \"ExploreTrendingTopics" = React.component(() => {
  let {enabled} = U.useTrendingConfig()
  let {trendingDisabled} = U.useTrendingSettings()
  enabled && !trendingDisabled ? <Inner /> : React.null
})
