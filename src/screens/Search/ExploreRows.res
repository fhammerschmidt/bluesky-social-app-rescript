module Ui = RescriptUi
module Style = NativeStyle

type loadMoreProps = {item: ExploreSections.item}

@react.componentWithProps
let loadMore = ({item}: loadMoreProps) => {
  let theme = Ui.useTheme()
  let {translate} = Lingui.useLingui()
  switch item {
  | ExploreSections.LoadMore({message, isLoadingMore, onLoadMore}) =>
    <Button.Render
      label={translate(Lingui.msgTag`Load more`)}
      onPress={_ => onLoadMore()->ignore}
      style={Style.Array([Ui.relative, Ui.wFull])}
      children={ReactElements.RenderChild.renderer(({hovered, pressed}: Button.context) => <>
        <SubtleHover hover={hovered || pressed} />
        <NativeView
          style={Style.Array([
            Ui.flex1,
            Ui.flexRow,
            Ui.alignCenter,
            Ui.justifyCenter,
            Ui.pxLg,
            Ui.pyMd,
            Ui.gapSm,
          ])}
        >
          <Ui.Text style={Style.Array([Ui.leadingSnug])}>{React.string(message)}</Ui.Text>
          {if isLoadingMore {
            React.jsx(Loader.make, dict{"size": JsValue.toUnknown("sm")})
          } else {
            React.jsx(
              SvgIconChevron.\"ChevronBottom_Stroke2_Corner0_Rounded",
              dict{
                "size": JsValue.toUnknown("sm"),
                "style": JsValue.toUnknown(theme.atoms.text_contrast_medium),
              },
            )
          }}
        </NativeView>
      </>)}
    />
  | _ => React.null
  }
}

module LoadMore = {
  let make = loadMore
}

type context = {
  analytics: PostUi.analytics,
  theme: Ui.theme,
  focusSearchInput: option<SearchQueryManager.tab> => unit,
  selectedInterest: Null.t<string>,
  selectInterest: Null.t<string> => unit,
  moderation: option<ProfileModeration.options>,
  interests: dict<string>,
  translate: Lingui.descriptor => string,
  fetchNextPage: unit => promise<unknown>,
}

let feedMetric = (
  feed,
  recommendation: ExploreSections.recommendation,
): FeedMetricPayloads.feedSuggestionSeen => {
  feedUrl: RescriptAtproto.FeedView.uri(feed),
  logContext: #Explore,
  recId: ?recommendation.recId,
  position: Int.toFloat(recommendation.position),
}

let search = (focusSearchInput, button: option<ExploreSections.searchButton>) =>
  switch button {
  | Some({label, metricsTag, tab}) =>
    <ModuleHeader.Search
      label
      metricsTag
      onPress={Nullable.make(() => focusSearchInput(Some(tab :> SearchQueryManager.tab)))}
    />
  | None => ReactElements.undefined
  }

let render = (context: context, row: ExploreSections.item, index: int) => {
  let {
    analytics,
    theme,
    focusSearchInput,
    selectedInterest,
    selectInterest,
    moderation,
    interests,
    translate,
    fetchNextPage,
  } = context
  let border = Style.Object(theme.atoms.border_contrast_low)
  switch row {
  | TopBorder(_) => <NativeView style={Style.Array([Ui.wFull, border, Ui.borderT])} />
  | ModuleHeader({title, icon, ?iconSize, ?bottomBorder, ?searchButton}) =>
    <ModuleHeader.ContainerView ?bottomBorder>
      <ModuleHeader.IconView icon size=?iconSize />
      <ModuleHeader.Title>{React.string(title)}</ModuleHeader.Title>
      {search(focusSearchInput, searchButton)}
    </ModuleHeader.ContainerView>
  | TabbedHeader({title, icon, ?iconSize, ?searchButton, ?hideDefaultTab}) =>
    <NativeView style={Style.Array([Ui.pbMd])}>
      <ModuleHeader.ContainerView style={Style.Array([Ui.pbXs])}>
        <ModuleHeader.IconView icon size=?iconSize />
        <ModuleHeader.Title>{React.string(title)}</ModuleHeader.Title>
        {search(focusSearchInput, searchButton)}
      </ModuleHeader.ContainerView>
      <ExploreSuggestedAccounts.Tabs
        selectedInterest={switch selectedInterest {
        | Null.Value(value) => Nullable.make(value)
        | Null => Nullable.null
        }}
        onSelectInterest=selectInterest
        ?hideDefaultTab
        defaultTabLabel=Nullable.undefined
      />
    </NativeView>
  | TrendingTopics(_) => <ExploreTrendingTopics />
  | TrendingVideos(_) => <ExploreTrendingVideos />
  | Profile({profile, recId}) =>
    <ExploreSuggestedAccounts.ProfileCard
      profile moderationOpts={moderation->Option.getUnsafe} recId position={Int.toFloat(index)}
    />
  | ProfileEmpty(_) =>
    <NativeView style={Style.Array([Ui.pxLg, Ui.pbLg])}>
      <Admonition>
        {switch selectedInterest {
        | Null.Value(interest) if interest != "" =>
          Lingui.trans(
            Lingui.msg({message: `No results for "${interests->Dict.getUnsafe(interest)}".`}),
          )
        | _ => Lingui.trans(Lingui.msg({message: "No results."}))
        }}
      </Admonition>
    </NativeView>
  | Feed({feed, ?recommendation}) =>
    <NativeView style={Style.Array([Ui.borderT, border, Ui.pxLg, Ui.pyLg])}>
      <FeedCard
        view=feed
        onPress={() =>
          recommendation->Option.forEach(suggestion =>
            PostUi.metricEvent(
              analytics,
              MetricEvent.feedSuggestionPress,
              feedMetric(feed, suggestion),
            )
          )}
        onSavedFeedChange={action =>
          switch recommendation {
          | Some({recId: Some(recId), position}) if JsValue.isTruthy(recId) =>
            let event = switch action {
            | #save => MetricEvent.feedSaveFromExplore
            | #unsave => MetricEvent.feedUnsaveFromExplore
            | #pin => MetricEvent.feedPinFromExplore
            | #unpin => MetricEvent.feedUnpinFromExplore
            }
            PostUi.metricEvent(
              analytics,
              event,
              {
                feedUrl: RescriptAtproto.FeedView.uri(feed),
                logContext: #Explore,
                recId,
                position: Int.toFloat(position),
              },
            )
          | _ => ()
          }}
      />
    </NativeView>
  | StarterPack({view, recommendation}) =>
    <NativeView style={Style.Array([Ui.pxLg, Ui.pbLg])}>
      <SearchStarterPackCard
        view
        onPress={Nullable.make(() =>
          switch recommendation.recId {
          | Some(recId) if JsValue.isTruthy(recId) =>
            PostUi.metricEvent(
              analytics,
              MetricEvent.starterPackSuggestionPress,
              {
                logContext: #Explore,
                starterPack: RescriptAtproto.StarterPackView.uri(view),
                recId,
                position: Int.toFloat(recommendation.position),
              },
            )
          | _ => ()
          }
        )}
      />
    </NativeView>
  | StarterPackSkeleton(_) =>
    <NativeView style={Style.Array([Ui.pxLg, Ui.pbLg])}>
      <SearchStarterPackCard.Skeleton />
    </NativeView>
  | LoadMore(_) =>
    <NativeView style={Style.Array([Ui.borderT, border])}>
      <LoadMore item=row />
    </NativeView>
  | ProfilePlaceholder(_) =>
    <>
      {Array.fromInitializer(~length=3, index =>
        <NativeView
          key={Int.toString(index)} style={Style.Array([Ui.pxLg, Ui.pyLg, Ui.borderT, border])}
        >
          <ProfileCardMain.OuterView>
            <ProfileCardMain.HeaderView>
              <ProfileCardMain.AvatarPlaceholderView />
              <ProfileCardMain.NameAndHandlePlaceholderView />
            </ProfileCardMain.HeaderView>
            <ProfileCardMain.DescriptionPlaceholderView numberOfLines=2. />
          </ProfileCardMain.OuterView>
        </NativeView>
      )->React.array}
    </>
  | FeedPlaceholder(_) => <FeedCardSkeleton.List />
  | SectionError({message, error}) | Error({message, error}) =>
    <NativeView style={Style.Array([Ui.borderT, Ui.ptMd, Ui.pxMd, border])}>
      <NativeView
        style={Style.Array([
          Ui.flexRow,
          Ui.gapMd,
          Ui.pLg,
          Ui.roundedSm,
          Style.Object(theme.atoms.bg_contrast_25),
        ])}
      >
        {React.jsx(
          SvgIconCircleInfo.\"CircleInfo_Stroke2_Corner0_Rounded",
          dict{
            "size": JsValue.toUnknown("md"),
            "fill": JsValue.toUnknown(theme.palette.negative_400),
          },
        )}
        <NativeView style={Style.Array([Ui.flex1, Ui.gapSm])}>
          <Ui.Text style={Style.Array([Ui.fontSemiBold, Ui.leadingSnug])}>
            {React.string(message)}
          </Ui.Text>
          <Ui.Text
            style={Style.Array([
              Ui.italic,
              Ui.leadingSnug,
              Style.Object(theme.atoms.text_contrast_medium),
            ])}
          >
            {React.string(error)}
          </Ui.Text>
        </NativeView>
      </NativeView>
    </NativeView>
  | Spacer(_) => <NativeView style={Style.Array([Ui.wFull, Ui.pt4xl])} />
  | Empty(_) => React.null
  | Loading(_) =>
    <NativeView style={Style.Array([Ui.py2xl, Ui.flex1, Ui.alignCenter])}>
      {React.jsx(Loader.make, dict{"size": JsValue.toUnknown("lg")})}
    </NativeView>
  | Header({feed}) =>
    <ModuleHeader.ContainerView style={Style.Array([Ui.ptXs])} bottomBorder=true>
      {/* Slight overdraw avoids a gap when the sticky header scrolls. */}
      <NativeView
        style={Style.Array([
          Ui.absolute,
          Ui.inset0,
          Style.Object(theme.atoms.bg),
          Style.Object(dict{"top": JsValue.toUnknown(-2)}),
        ])}
      />
      <ModuleHeader.Link feed>
        <ModuleHeader.Avatar feed />
        <NativeView style={Style.Array([Ui.flex1, Ui.gap2xs])}>
          <ModuleHeader.Title style={Style.Array([Ui.textLg])}>
            {React.string(RescriptAtproto.FeedView.displayName(feed))}
          </ModuleHeader.Title>
          <ModuleHeader.Subtitle>
            {Lingui.trans(
              Lingui.msg({
                message: `By ${Handles.sanitizeHandle(
                    RescriptAtproto.FeedView.creatorHandle(RescriptAtproto.FeedView.creator(feed)),
                    Some("@"),
                    None,
                  )}`,
              }),
            )}
          </ModuleHeader.Subtitle>
        </NativeView>
      </ModuleHeader.Link>
      <ModuleHeader.Pin feed />
    </ModuleHeader.ContainerView>
  | Footer(_) => <NativeView style={Style.Array([Ui.borderT, border, Ui.wFull, Ui.pt4xl])} />
  | SliceItem({slice, indexInSlice, showReplyTo, hideTopBorder}) =>
    let item = slice.items->Array.getUnsafe(indexInSlice)
    let sliceIndex = Int.toFloat(indexInSlice)
    <PostFeedItem
      post=item.post
      record={PostFeedRender.presentationRecord(item)}
      postNumbering=?{PostFeedRender.presentationNumbering(item)}
      reason={if indexInSlice == 0 {
        Nullable.fromOption(slice.reason)
      } else {
        Nullable.undefined
      }}
      feedContext={Nullable.fromOption(slice.feedContext)}
      reqId={Nullable.fromOption(slice.reqId)}
      moderation=item.moderation
      parentAuthor={PostFeedRender.presentationParent(item)}
      showReplyTo
      isThreadParent={PostFeedRows.isThreadParentAt(slice.items, sliceIndex)}
      isThreadChild={PostFeedRows.isThreadChildAt(slice.items, sliceIndex)}
      isThreadLastChild={PostFeedRows.isThreadChildAt(slice.items, sliceIndex) &&
      slice.items->Array.length == indexInSlice + 1}
      isParentBlocked=item.isParentBlocked
      isParentNotFound=item.isParentNotFound
      hideTopBorder
      rootPost={(slice.items->Array.getUnsafe(0)).post}
    />
  | ViewFullThread({uri}) => <ViewFullThread uri />
  | LoadMoreError(_) =>
    <LoadMoreRetryBtn
      label={translate(Lingui.msgTag`There was an issue fetching posts. Tap here to try again.`)}
      onPress={() => fetchNextPage()->ignore}
    />
  | InterestsCard(_) => <ExploreInterestsCard />
  | LiveEventFeedsBanner(_) => <ExploreScreenLiveEventFeedsBanner />
  }
}
