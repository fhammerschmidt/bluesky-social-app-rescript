module U = ExploreRecommendationsUi
module Ui = RescriptUi
module Style = NativeStyle
module View = NativeView
module Lingui = Bindings.Lingui
module V = JsValue
module Query = ReactQuery
module Post = RescriptAtproto.PostView

let cardWidth = 100.
let feedDesc = "feedgen|" ++ U.videoFeedUri
let feedParams: U.feedParams = {feedCacheKey: #explore}

module VideoCards = {
  @react.component
  let make = (~data: U.feedData) => {
    let t = Ui.useTheme()
    let {translate: l} = Lingui.useLingui()
    let ax = PostUi.useAnalytics()
    let items = React.useMemo1(() =>
      data.pages
      ->Array.flatMap(page => page.slices)
      ->Array.map(slice => slice.items[0]->Option.flatMap(Nullable.toOption))
      ->Array.keepSome
      ->Array.filter(item =>
        LexiconBindings.isType(LexiconBindings.videoView, Post.embed(item.post))
      )
      ->Array.slice(~start=0, ~end=8)
    , [data])
    let href = React.useMemo0(() => {
      let uri = RescriptAtproto.AtUri.make(U.videoFeedUri)
      U.makeCustomFeedLink(
        uri->RescriptAtproto.AtUri.host,
        uri->RescriptAtproto.AtUri.rkey,
        None,
        #explore,
      )
    })
    <>
      {items
      ->Array.map(item =>
        <View
          key={Post.uri(item.post)}
          style={Style.Array([Style.Object(dict{"width": V.toUnknown(cardWidth)})])}
        >
          <VideoPostCard.Compact
            post=item.post
            moderation=item.moderation
            sourceContext={VideoFeedSource.Feedgen({
              uri: U.videoFeedUri,
              sourceInterstitial: #explore,
            })}
            onInteract={() =>
              ax->PostUi.metric(
                "videoCard:click",
                dict{"context": V.toUnknown("interstitial:explore")},
              )}
          />
        </View>
      )
      ->React.array}
      <View style={Style.Array([Style.Object(dict{"width": V.toUnknown(cardWidth *. 2.)})])}>
        <U.VideoLink
          to=href
          label={l(Lingui.msg({message: "View more"}))}
          style={Style.Array([
            Ui.justifyCenter,
            Ui.alignCenter,
            Ui.flex1,
            Ui.roundedMd,
            Style.Object(t.atoms.bg_contrast_25),
          ])}
        >
          {state =>
            <View
              style={Style.Array([
                Ui.flexRow,
                Ui.alignCenter,
                Ui.gapMd,
                Style.Object(dict{"opacity": V.toUnknown(state.pressed ? 0.6 : 1.)}),
              ])}
            >
              <Ui.Text style={Style.Array([Ui.textMd])}>
                {Lingui.trans(Lingui.msg({message: "View more"}))}
              </Ui.Text>
              <View
                style={Style.Array([
                  Ui.alignCenter,
                  Ui.justifyCenter,
                  Ui.roundedFull,
                  Style.Object(
                    dict{
                      "width": V.toUnknown(34),
                      "height": V.toUnknown(34),
                      "backgroundColor": V.toUnknown(t.palette.primary_500),
                    },
                  ),
                ])}
              >
                <LanguagePickerUi.ButtonIcon
                  icon={SvgIconChevron.\"ChevronRight_Stroke2_Corner0_Rounded"}
                />
              </View>
            </View>}
        </U.VideoLink>
      </View>
    </>
  }
}

type emptyProps = {}

@react.componentWithProps
let make = (_: emptyProps) => {
  let gutters = RescriptUi.useBaseGutters((0., #base))
  let {data, isLoading, error} = U.usePostFeedQuery(feedDesc, feedParams)
  let queryClient = Query.useQueryClient()
  // Refetch on tab change only when no other observer is using the query.
  ReactNavigation.useFocusEffectCleanup(() =>
    () => {
      let query =
        queryClient->Query.getQueryCache->Query.find({queryKey: U.queryKey(feedDesc, feedParams)})
      switch query {
      | Some(query) if query->Query.getObserversCount <= 1 => query->Query.fetch->ignore
      | _ => ()
      }
    }
  )
  if V.isTruthy(error) {
    React.null
  } else {
    <View style={Style.Array([Ui.pbXl])}>
      <SearchHistoryUi.BlockDrawerGesture>
        <NativeControls.ScrollView
          horizontal=true
          showsHorizontalScrollIndicator=false
          decelerationRate=#fast
          snapToInterval={cardWidth +. U.spaceSm}
        >
          <View
            style={Style.Array([
              U.ptLg,
              Ui.flexRow,
              Ui.gapSm,
              Style.Object(
                dict{
                  "paddingLeft": V.toUnknown(gutters->DraftUi.paddingLeft),
                  "paddingRight": V.toUnknown(gutters->DraftUi.paddingRight),
                },
              ),
            ])}
          >
            {isLoading
              ? Array.make(~length=10, 0)
                ->Array.mapWithIndex((_, index) =>
                  <View
                    key={Int.toString(index)}
                    style={Style.Array([Style.Object(dict{"width": V.toUnknown(cardWidth)})])}
                  >
                    <VideoPostCard.CompactPlaceholder />
                  </View>
                )
                ->React.array
              : switch data {
                | Nullable.Value(data) => <VideoCards data />
                | _ =>
                  <U.PlainText>
                    {Lingui.trans(Lingui.msg({message: "Whoops! Trending videos failed to load."}))}
                  </U.PlainText>
                }}
          </View>
        </NativeControls.ScrollView>
      </SearchHistoryUi.BlockDrawerGesture>
    </View>
  }
}

let \"ExploreTrendingVideos" = make
