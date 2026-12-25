module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module SavedFeed = RescriptAtproto.SavedFeed

type headerControls = {
  theme: RescriptUi.theme,
  translate: Lingui.descriptor => string,
  gtMobile: bool,
  overwriteSavedFeeds: array<SavedFeed.t> => promise<unit>,
  isOverwritePending: bool,
  navigation: Bindings.ReactNavigation.navigation,
}

let useHeaderControls = () => {
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let {gtMobile} = RescriptUi.useBreakpoints()
  let mutation = FeedDefaultsUi.useOverwrite()
  let overwriteSavedFeeds = FeedDefaultsUi.overwriteAsync(mutation)
  let isOverwritePending = FeedDefaultsUi.overwritePending(mutation)
  let navigation = Bindings.ReactNavigation.useNavigation()
  {theme, translate, gtMobile, overwriteSavedFeeds, isOverwritePending, navigation}
}

type followingState = NoSavedFeeds | MissingFollowing | HasFollowing

type draftView = {
  draft: SavedFeedsDraft.draft,
  hasUnsavedChanges: bool,
  pinnedFeeds: array<SavedFeed.t>,
  unpinnedFeeds: array<SavedFeed.t>,
  following: followingState,
}

let useDraftView = preferences => {
  let draft = SavedFeedsDraft.useSavedFeedsDraft(preferences)
  let hasUnsavedChanges = draft.currentFeeds !== FeedDefaultsUi.savedFeeds(preferences)
  let pinnedFeeds =
    draft.currentFeeds->Array.filter(feed => Bindings.JsValue.isTruthy(SavedFeed.pinned(feed)))
  let unpinnedFeeds =
    draft.currentFeeds->Array.filter(feed => !Bindings.JsValue.isTruthy(SavedFeed.pinned(feed)))
  let missingFollowing = draft.currentFeeds->Array.every(feed => SavedFeed.kind(feed) != "timeline")
  let following = if Array.length(pinnedFeeds) + Array.length(unpinnedFeeds) == 0 {
    NoSavedFeeds
  } else if missingFollowing {
    MissingFollowing
  } else {
    HasFollowing
  }
  {draft, hasUnsavedChanges, pinnedFeeds, unpinnedFeeds, following}
}

// Preserve the native iterable order from drag reorder (and the fresh dense
// accessible array) before appending the existing unpinned records.
let combine = (pinned: array<SavedFeed.t>, unpinned: array<SavedFeed.t>) => {
  let all = []
  for feed of Array.asIterable(pinned) {
    all->Array.push(feed)->ignore
  }
  for feed of Array.asIterable(unpinned) {
    all->Array.push(feed)->ignore
  }
  all
}

// Native SortableList synchronizes slots in an effect keyed by this function.
let feedKey = feed => SavedFeed.id(feed)

let move = (pinned, unpinned, setCurrentFeeds, from, to) => {
  let next = Array.copy(pinned)
  let first = Array.getUnsafe(next, to)
  let second = Array.getUnsafe(next, from)
  next->Array.setUnsafe(from, first)
  next->Array.setUnsafe(to, second)
  setCurrentFeeds(Bindings.ReactState.ArrayUpdate.Set(combine(next, unpinned)))
}

type layoutMode =
  | Accessible
  | Sortable({
      scrollRef: SavedFeedsScreenUi.scrollRef,
      scrollOffset: Bindings.Reanimated.sharedValue<float>,
      isDragging: bool,
      setIsDragging: bool => unit,
    })

type sortableRowsProps = {
  pinnedFeeds: array<SavedFeed.t>,
  unpinnedFeeds: array<SavedFeed.t>,
  currentFeeds: array<SavedFeed.t>,
  setCurrentFeeds: Bindings.ReactState.ArrayUpdate.update<SavedFeed.t> => unit,
  scrollRef: SavedFeedsScreenUi.scrollRef,
  scrollOffset: Bindings.Reanimated.sharedValue<float>,
  setIsDragging: bool => unit,
}

// Keep gesture-facing callbacks stable independently of scroll-enabled updates.
let \"SavedFeedsSortableRows" = React.component(@directive("'use memo'") (
  {
    pinnedFeeds,
    unpinnedFeeds,
    currentFeeds,
    setCurrentFeeds,
    scrollRef,
    scrollOffset,
    setIsDragging,
  }: sortableRowsProps,
) =>
  <DraggableList
    data=pinnedFeeds
    keyExtractor=feedKey
    itemHeight=68.
    scrollRef
    scrollOffset
    onDragStart={() => setIsDragging(true)}
    onDragEnd={() => setIsDragging(false)}
    onReorder={reordered =>
      setCurrentFeeds(Bindings.ReactState.ArrayUpdate.Set(combine(reordered, unpinnedFeeds)))}
    renderItem={(feed, dragHandle) =>
      <SavedFeedRows.Pinned feed currentFeeds setCurrentFeeds dragHandle />}
  />
)

type sharedProps = {header: headerControls, draftView: draftView, mode: layoutMode}

let \"SavedFeedsShared" = React.component(({header, draftView, mode}: sharedProps) => {
  let {
    theme: t,
    translate: l,
    gtMobile,
    overwriteSavedFeeds,
    isOverwritePending,
    navigation,
  } = header
  let {
    draft: {currentFeeds, setCurrentFeeds, invalidCount, removedInvalidCount},
    hasUnsavedChanges,
    pinnedFeeds,
    unpinnedFeeds,
    following,
  } = draftView
  let onSaveChanges = () => {
    if invalidCount > 0 {
      Promise.resolve()
    } else {
      Bindings.NativeControl.createAwaitGuard(
        () => overwriteSavedFeeds(currentFeeds),
        () => {
          ProfileListMenuUi.showToast(l(Lingui.msg({message: "Feeds updated!", context: "toast"})))
          if Bindings.ReactNavigation.canGoBack(navigation) {
            Bindings.ReactNavigation.goBack(navigation)
          } else {
            Bindings.ReactNavigation.navigate(navigation, "Feeds")
          }
        },
        e => {
          ProfileListMenuUi.showErrorToast(
            l(Lingui.msgTag`There was an issue contacting the server`),
            {kind: #error},
          )
          ProfileListMenuUi.logError(
            "Failed to toggle pinned feed",
            {message: Bindings.JsValue.toUnknown(e)},
          )
        },
      )()
    }
  }
  let onAddRecommendedFeeds = () =>
    setCurrentFeeds(
      Bindings.ReactState.ArrayUpdate.Set(
        FeedDefaultsUi.recommended->Array.map(FeedDefaultsUi.SavedRecord.withId),
      ),
    )
  let onAddFeed = () =>
    setCurrentFeeds(
      Bindings.ReactState.ArrayUpdate.Modify(
        feeds => {
          let next = []
          for feed of Array.asIterable(feeds) {
            next->Array.push(feed)->ignore
          }
          next->Array.push(FeedDefaultsUi.SavedRecord.withNextId(FeedDefaultsUi.timeline))->ignore
          next
        },
      ),
    )
  let pinnedRows = if Array.length(pinnedFeeds) == 0 {
    <Bindings.NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.pLg])}>
      <SavedFeedRowsUi.Admonition kind=#info>
        {Lingui.trans(Lingui.msgTag`You don't have any pinned feeds.`)}
      </SavedFeedRowsUi.Admonition>
    </Bindings.NativeView>
  } else {
    switch mode {
    | Accessible =>
      React.array(
        pinnedFeeds->Array.mapWithIndex((feed, index) =>
          React.jsxKeyed(
            SavedFeedRows.\"PinnedFeedItem",
            {
              feed,
              currentFeeds,
              setCurrentFeeds,
              index: Int.toFloat(index),
              total: Int.toFloat(Array.length(pinnedFeeds)),
              onMoveUp: () => move(pinnedFeeds, unpinnedFeeds, setCurrentFeeds, index - 1, index),
              onMoveDown: () => move(pinnedFeeds, unpinnedFeeds, setCurrentFeeds, index, index + 1),
            },
            ~key=SavedFeed.id(feed),
            (),
          )
        ),
      )
    | Sortable({scrollRef, scrollOffset, setIsDragging}) =>
      React.jsx(
        \"SavedFeedsSortableRows",
        {
          pinnedFeeds,
          unpinnedFeeds,
          currentFeeds,
          setCurrentFeeds,
          scrollRef,
          scrollOffset,
          setIsDragging,
        },
      )
    }
  }
  let unpinnedRows = if Array.length(unpinnedFeeds) == 0 {
    <Bindings.NativeView style={Style.Array([RescriptUi.flex1, RescriptUi.pLg])}>
      <SavedFeedRowsUi.Admonition kind=#info>
        {Lingui.trans(Lingui.msgTag`You don't have any saved feeds.`)}
      </SavedFeedRowsUi.Admonition>
    </Bindings.NativeView>
  } else {
    React.array(
      unpinnedFeeds->Array.map(feed =>
        React.jsxKeyed(
          SavedFeedRows.\"UnpinnedFeedItem",
          {feed, currentFeeds, setCurrentFeeds},
          ~key=SavedFeed.id(feed),
          (),
        )
      ),
    )
  }
  let children = [
    <SavedFeedRows.InvalidNotice invalidCount removedCount=removedInvalidCount />,
    switch following {
    | NoSavedFeeds =>
      <Bindings.NativeView
        style={Style.Array([Style.Object(t.atoms.border_contrast_low), RescriptUi.borderB])}
      >
        <NoSavedFeedsOfAnyType onAddRecommendedFeeds />
      </Bindings.NativeView>
    | MissingFollowing | HasFollowing => Bindings.ReactElements.falseNode
    },
    <SavedFeedRows.SectionHeader>
      {Lingui.trans(Lingui.msgTag`Pinned Feeds`)}
    </SavedFeedRows.SectionHeader>,
    pinnedRows,
    switch following {
    | MissingFollowing =>
      <Bindings.NativeView
        style={Style.Array([Style.Object(t.atoms.border_contrast_low), RescriptUi.borderB])}
      >
        <NoFollowingFeed onAddFeed />
      </Bindings.NativeView>
    | NoSavedFeeds | HasFollowing => Bindings.ReactElements.falseNode
    },
    <SavedFeedRows.SectionHeader>
      {Lingui.trans(Lingui.msgTag`Saved Feeds`)}
    </SavedFeedRows.SectionHeader>,
    unpinnedRows,
    <Bindings.NativeView style={Style.Array([RescriptUi.pxLg, RescriptUi.pyXl])}>
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textSm,
          Style.Object(t.atoms.text_contrast_medium),
          RescriptUi.leadingSnug,
        ])}
      >
        {Lingui.transWithComponents(
          Lingui.msg({
            message: "Feeds are custom algorithms that users build with a little coding expertise. <0>See this guide</0> for more information.",
          }),
          dict{
            "0": React.jsx(
              RescriptUi.InlineLinkText.make,
              {
                to: "https://github.com/bluesky-social/feed-generator",
                label: l(Lingui.msgTag`See this guide`),
                disableMismatchWarning: true,
                style: Style.Array([RescriptUi.leadingSnug]),
                children: React.null,
              },
            ),
          },
        )}
      </RescriptUi.Text>
    </Bindings.NativeView>,
  ]
  <LayoutHeaderUi.Screen>
    <LayoutHeaderUi.Outer>
      <LayoutHeaderUi.BackButton />
      <LayoutHeaderUi.Content align=#left>
        <LayoutHeaderUi.TitleText>{Lingui.trans(Lingui.msgTag`Feeds`)}</LayoutHeaderUi.TitleText>
      </LayoutHeaderUi.Content>
      <SavedFeedsScreenUi.SaveButton
        testID="saveChangesBtn"
        size=#small
        color={hasUnsavedChanges ? #primary : #secondary}
        onPress=onSaveChanges
        label={l(Lingui.msgTag`Save changes`)}
        disabled={isOverwritePending || !hasUnsavedChanges || invalidCount > 0}
      >
        <InterestTabsUi.ButtonIcon
          icon={isOverwritePending
            ? SavedFeedsScreenUi.loaderIcon
            : SvgIconFloppyDisk.\"FloppyDisk_Stroke2_Corner0_Rounded"}
        />
        <BadgeUi.ButtonText>
          {gtMobile ? Lingui.trans(Lingui.msgTag`Save changes`) : Lingui.trans(Lingui.msgTag`Save`)}
        </BadgeUi.ButtonText>
      </SavedFeedsScreenUi.SaveButton>
    </LayoutHeaderUi.Outer>
    {switch mode {
    | Accessible => React.jsxs(SavedFeedsScreenUi.Content.make, {children: children})
    | Sortable({scrollRef, isDragging}) =>
      React.jsxs(
        SavedFeedsScreenUi.ScrollableContent.make,
        {ref: scrollRef, scrollEnabled: !isDragging, children},
      )
    }}
  </LayoutHeaderUi.Screen>
})

type readyProps = {preferences: ProfileListScreenUi.preferences}

let \"SavedFeedsInner" = React.component(({preferences}: readyProps) => {
  let header = useHeaderControls()
  let scrollRef = Bindings.Reanimated.useAnimatedRef()
  let scrollOffset = Bindings.Reanimated.useScrollOffset(scrollRef)
  let draftView = useDraftView(preferences)
  let (isDragging, setIsDragging) = Bindings.ReactState.useBoolState(false)
  React.jsx(
    \"SavedFeedsShared",
    {header, draftView, mode: Sortable({scrollRef, scrollOffset, isDragging, setIsDragging})},
  )
})

let \"SavedFeedsA11y" = React.component(({preferences}: readyProps) => {
  let header = useHeaderControls()
  let draftView = useDraftView(preferences)
  React.jsx(\"SavedFeedsShared", {header, draftView, mode: Accessible})
})

type screenState =
  | Waiting
  | SortableReady(ProfileListScreenUi.preferences)
  | AccessibleReady(ProfileListScreenUi.preferences)

type props = {}

let \"SavedFeeds" = React.component((_: props) => {
  let {data: preferences} = ProfileListScreenUi.usePreferencesQuery()
  let {screenReaderEnabled} = RescriptUi.useA11y()
  let state = switch preferences {
  | Nullable.Value(prefs) if Bindings.JsValue.isTruthy(prefs) =>
    screenReaderEnabled ? AccessibleReady(prefs) : SortableReady(prefs)
  | _ => Waiting
  }
  switch state {
  | Waiting => <Bindings.NativeView />
  | SortableReady(preferences) => React.jsx(\"SavedFeedsInner", {preferences: preferences})
  | AccessibleReady(preferences) => React.jsx(\"SavedFeedsA11y", {preferences: preferences})
  }
})

let make = \"SavedFeeds"
