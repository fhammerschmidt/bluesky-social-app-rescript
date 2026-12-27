module Style = NativeStyle
module Post = RescriptAtproto.PostView
let cardWidth = 108.
let videoFeedUri = ExploreRecommendationsUi.videoFeedUri
let feedDesc = "feedgen|" ++ videoFeedUri
let feedParams: LegacyPostFeedTypes.params = {feedCacheKey: #discover}

@module("#/state/queries/LegacyPostFeedQuery")
external queryKey: (string, LegacyPostFeedTypes.params) => ReactQuery.queryKey = "RQKEY"

@module("#/lib/routes/links")
external makeCustomFeedLink: (string, string, option<string>, [#discover]) => string =
  "makeCustomFeedLink"

@module("#/alf") @scope("atoms") external overflowVisible: Style.t = "overflow_visible"

module ActionButton = {
  type props = {
    label: string,
    size: [#small],
    color: [#primary | #secondary],
    shape: [#round],
    variant?: [#ghost],
    style?: Style.t,
    onPress?: unit => unit,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module CompactCard = {
  type props = {
    post: Post.t,
    moderation: ProfileModeration.decision,
    sourceContext: VideoFeedSource.t,
    onInteract: unit => unit,
  }

  @module("#/components/VideoPostCard")
  external make: React.component<props> = "CompactVideoPostCard"
}

module ViewMoreCard = {
  @react.component
  let make = () => {
    let theme = RescriptUi.useTheme()
    let {translate} = Lingui.useLingui()
    let href = React.useMemo0(() => {
      let uri = RescriptAtproto.AtUri.make(videoFeedUri)
      makeCustomFeedLink(
        RescriptAtproto.AtUri.host(uri),
        RescriptAtproto.AtUri.rkey(uri),
        None,
        #discover,
      )
    })
    <NativeView
      style={Style.Array([Style.Object(dict{"width": JsValue.toUnknown(cardWidth * 2.)})])}
    >
      <ExploreRecommendationsUi.VideoLink
        to=href
        label={translate(Lingui.msgTag`View more`)}
        style={Style.Array([
          RescriptUi.justifyCenter,
          RescriptUi.alignCenter,
          RescriptUi.flex1,
          RescriptUi.roundedXl,
          RescriptUi.border,
          Style.Object(theme.atoms.border_contrast_low),
          Style.Object(theme.atoms.bg),
          Style.Object(RescriptUi.shadowMd(theme.atoms)),
        ])}
      >
        {({pressed}: RescriptUi.interaction) =>
          <NativeView
            style={Style.Array([
              RescriptUi.flexRow,
              RescriptUi.alignCenter,
              RescriptUi.gapMd,
              Style.Object(dict{"opacity": JsValue.toUnknown(pressed ? 0.6 : 1.)}),
            ])}
          >
            <RescriptUi.Text style={Style.Array([RescriptUi.textMd])}>
              {Lingui.trans(Lingui.msgTag`View more`)}
            </RescriptUi.Text>
            <ActionButton
              color=#primary
              size=#small
              shape=#round
              label={translate(Lingui.msgTag`View more trending videos`)}
            >
              <LanguagePickerUi.ButtonIcon
                icon={SvgIconChevron.\"ChevronRight_Stroke2_Corner0_Rounded"}
              />
            </ActionButton>
          </NativeView>}
      </ExploreRecommendationsUi.VideoLink>
    </NativeView>
  }
}

module VideoCards = {
  @react.component
  let make = (~data: LegacyPostFeedTypes.data) => {
    let analytics = PostUi.useAnalytics()
    let items = React.useMemo1(() =>
      data.pages
      ->Array.flatMap(page => page.slices)
      ->Array.filterMap(slice => slice.items->Array.get(0))
      ->Array.filter(item =>
        LexiconBindings.isType(LexiconBindings.videoView, Post.embed(item.post))
      )
      ->Array.slice(~start=0, ~end=8)
    , [data])
    <>
      {items
      ->Array.map(item =>
        <NativeView
          key={Post.uri(item.post)}
          style={Style.Array([Style.Object(dict{"width": JsValue.toUnknown(cardWidth)})])}
        >
          <CompactCard
            post=item.post
            moderation=item.moderation
            sourceContext={VideoFeedSource.Feedgen({
              uri: videoFeedUri,
              sourceInterstitial: #discover,
            })}
            onInteract={() =>
              PostUi.metric(
                analytics,
                "videoCard:click",
                dict{"context": JsValue.toUnknown("interstitial:discover")},
              )}
          />
        </NativeView>
      )
      ->React.array}
      <ViewMoreCard />
    </>
  }
}

type phase = Hidden | Loading | Unavailable | Ready(LegacyPostFeedTypes.data)

@react.component
let make = () => {
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let analytics = PostUi.useAnalytics()
  let gutters = RescriptUi.useBaseGutters((0., #base))
  let query = LegacyPostFeedQuery.usePostFeedQuery(feedDesc, Some(feedParams), None)
  let data = ReactQuery.SelectedInfinite.selectedInfiniteData(query)
  let isLoading = ReactQuery.SelectedInfinite.selectedIsLoading(query)
  let error = ReactQuery.SelectedInfinite.selectedError(query)
  let queryClient = ReactQuery.useQueryClient()
  React.useEffect1(() => Some(
    () => {
      switch ReactQuery.find(
        ReactQuery.getQueryCache(queryClient),
        {queryKey: queryKey(feedDesc, feedParams)},
      ) {
      | Some(query) if ReactQuery.getObserversCount(query) <= 1 => ReactQuery.fetch(query)->ignore
      | _ => ()
      }
    },
  ), [queryClient])
  let {setTrendingVideoDisabled} = TrendingPreferences.useTrendingSettingsApi()
  let trendingPrompt = DraftUi.usePromptControl()
  let onConfirmHide = React.useCallback2(() => {
    setTrendingVideoDisabled(true)
    PostUi.metric(
      analytics,
      "trendingVideos:hide",
      dict{"context": JsValue.toUnknown("interstitial:discover")},
    )
  }, (analytics, setTrendingVideoDisabled))
  let phase = if JsValue.isTruthy(error) {
    Hidden
  } else if isLoading {
    Loading
  } else {
    switch data {
    | Some(data) => Ready(data)
    | None => Unavailable
    }
  }
  switch phase {
  | Hidden => React.null
  | Loading | Unavailable | Ready(_) =>
    <NativeView
      style={Style.Array([
        RescriptUi.ptSm,
        RescriptUi.pbLg,
        RescriptUi.borderT,
        RescriptUi.overflowHidden,
        Style.Object(theme.atoms.border_contrast_low),
        Style.Object(theme.atoms.bg_contrast_25),
      ])}
    >
      <NativeView
        style={Style.Array([
          gutters,
          RescriptUi.pbSm,
          RescriptUi.flexRow,
          RescriptUi.alignCenter,
          RescriptUi.justifyBetween,
        ])}
      >
        <NativeView
          style={Style.Array([RescriptUi.plXs, RescriptUi.flexRow, RescriptUi.alignCenter])}
        >
          <RescriptUi.Text
            style={Style.Array([RescriptUi.flex1, RescriptUi.textMd, RescriptUi.fontSemiBold])}
          >
            {Lingui.trans(Lingui.msgTag`Trending videos`)}
          </RescriptUi.Text>
          <ActionButton
            label={translate(Lingui.msgTag`Dismiss this section`)}
            size=#small
            variant=#ghost
            color=#secondary
            shape=#round
            style={Style.Array([RescriptUi.bgTransparent])}
            onPress={() => BadgeUi.openDialog(trendingPrompt)}
          >
            <TrendingPresentation.ButtonIcon
              icon={SvgIconDotGrid.\"DotGrid3x1_Stroke2_Corner0_Rounded"} size=#md
            />
          </ActionButton>
        </NativeView>
      </NativeView>
      <SearchHistoryUi.BlockDrawerGesture>
        <NativeControls.ScrollView
          horizontal=true
          showsHorizontalScrollIndicator=false
          decelerationRate=#fast
          snapToInterval={cardWidth + RescriptUi.gap(RescriptUi.gapMd)}
          style={Style.Array([overflowVisible])}
        >
          <NativeView
            style={Style.Array([
              RescriptUi.flexRow,
              RescriptUi.gapMd,
              Style.Object(
                dict{
                  "paddingLeft": JsValue.toUnknown(DraftUi.paddingLeft(gutters)),
                  "paddingRight": JsValue.toUnknown(DraftUi.paddingRight(gutters)),
                },
              ),
            ])}
          >
            {switch phase {
            | Loading =>
              Array.make(~length=10, 0)
              ->Array.mapWithIndex((_, index) =>
                <NativeView
                  key={Int.toString(index)}
                  style={Style.Array([Style.Object(dict{"width": JsValue.toUnknown(cardWidth)})])}
                >
                  <ExploreRecommendationsUi.VideoPlaceholder />
                </NativeView>
              )
              ->React.array
            | Ready(data) => <VideoCards data />
            | Unavailable =>
              <RescriptUi.Text>
                {Lingui.trans(Lingui.msgTag`Whoops! Trending videos failed to load.`)}
              </RescriptUi.Text>
            | Hidden => React.null
            }}
          </NativeView>
        </NativeControls.ScrollView>
      </SearchHistoryUi.BlockDrawerGesture>
      <DraftUi.Prompt.Basic
        control=trendingPrompt
        title={translate(Lingui.msgTag`Hide trending videos?`)}
        description={translate(Lingui.msgTag`You can update this later from your settings.`)}
        confirmButtonCta={translate(Lingui.msgTag`Hide`)}
        onConfirm=onConfirmHide
      />
    </NativeView>
  }
}

let \"TrendingVideos" = make
