module Types = GroupedNotificationTypes
module Queries = GroupedNotificationQueries
module Seen = NotificationSeenAt
module Ui = RescriptUi
module Style = NativeStyle
module Pager = NotificationPagerContext

type tab = {feed: Types.feed, label: string}
type reach = RelatedTabs | EveryTab
type marking = KeepUnread | MarkRead

let makeTabs = translate => [
  {
    feed: #all,
    label: translate(
      Lingui.msg({
        message: "All",
        context: "notifications tab",
        comment: "Tab label in Notifications that shows every notification. Space is tight, so keep it as short as possible.",
      }),
    ),
  },
  {
    feed: #"people-i-follow",
    label: translate(
      Lingui.msg({
        message: "People I follow",
        context: "notifications tab",
        comment: "Tab label in Notifications that shows only notifications from accounts you follow. Space is tight, so keep it as short as possible, ideally one or two words.",
      }),
    ),
  },
  {
    feed: #conversations,
    label: translate(
      Lingui.msg({
        message: "Replies",
        context: "notifications tab",
        comment: "Tab label in Notifications that shows replies, quotes and mentions. Space is tight, so keep it as short as possible.",
      }),
    ),
  },
  {
    feed: #followers,
    label: translate(
      Lingui.msg({
        message: "Follows",
        context: "notifications tab",
        comment: "Tab label in Notifications that shows people who followed you. Space is tight, so keep it as short as possible.",
      }),
    ),
  },
  {
    feed: #activity,
    label: translate(
      Lingui.msg({
        message: "Post alerts",
        context: "notifications tab",
        comment: "Tab label in Notifications that shows new posts from accounts you get activity notifications for. Space is tight, so keep it as short as possible.",
      }),
    ),
  },
]

@module("#/state/events") external emitSoftReset: unit => unit = "emitSoftReset"

module NotificationsScreenInner = {
  @react.component
  let make = () => {
    let {translate} = Lingui.useLingui()
    let analytics = PostUi.useAnalytics()
    let navigation = ReactNavigation.useNavigation()
    let headerMode = HomePagerUi.useHomeHeaderMode()
    let initialHeaderOffset = FeedDefaultsUi.useHeaderOffset()
    let (headerOffset, setHeaderOffset) = ReactState.useFloatState(initialHeaderOffset)
    // Only the title height hides on scroll, not the shell’s shared full height.
    let {height: titleHeight, onLayout: onTitleLayout} = ShellLayout.useShellHeaderLayout()
    let tabs = makeTabs(translate)
    let pillTabs = Array.map(tabs, ({feed, label}) => {TabPills.key: (feed :> string), label})
    let (seenAt, onFirstLoad, refresh) = Seen.useSessionSeenAt()
    let activeFeed = React.useRef(#all)
    let scrolledDownFeeds = React.useRef(Set.make())
    let queryClient = ReactQuery.useQueryClient()
    let client = SessionContexts.useAppviewClient()
    // Never-opened tabs load fresh rather than being marked stale or peeked.
    let isLoaded = feed =>
      Queries.getGroupedNotificationsTop(queryClient, feed)->Nullable.toOption->Option.isSome
    let (peeks, setPeeks) = React.useState(() => Map.make())
    let peekingFeeds = React.useRef(Set.make())
    // Keep at most one peek per feed; a failed peek is left to the next return.
    let peekLatest = async feed => {
      if isLoaded(feed) && !(peekingFeeds.current->Set.has(feed)) {
        peekingFeeds.current->Set.add(feed)->ignore
        try {
          let peek = await Queries.peekGroupedNotifications(client, feed)
          setPeeks(current => {
            let next = current->Map.asIterable->Map.fromIterable
            next->Map.set(feed, peek)->ignore
            next
          })
        } catch {
        | _ => ()
        }
        peekingFeeds.current->Set.delete(feed)->ignore
      }
    }
    let staleFeeds = React.useRef(Set.make())
    // Other loaded tabs refresh when next viewed, except All when marking read.
    // Leave tabs scrolled down alone, so their content does not jump.
    let bringAlong = (feed, reach, marking) => {
      for tab of Array.asIterable(tabs) {
        let other = tab.feed
        if (
          other !== feed &&
          isLoaded(other) &&
          !(scrolledDownFeeds.current->Set.has(other)) &&
          (reach === EveryTab || feed === #all || other === #all)
        ) {
          if other === #all && marking === MarkRead {
            staleFeeds.current->Set.delete(other)->ignore
            refresh(other, Seen.Behind)->ignore
          } else {
            staleFeeds.current->Set.add(other)->ignore
          }
        }
      }
    }
    // Apply the viewed feed before All marks its data as seen.
    let refreshTab = async (feed, reach) => {
      staleFeeds.current->Set.delete(feed)->ignore
      if await refresh(feed, Seen.User) {
        bringAlong(feed, reach, MarkRead)
      }
    }
    let checkLatest = (
      feed,
      reason: ReturnToScreen.reason,
      options: option<ReturnToScreen.options>,
    ) => {
      let reach = switch reason {
      | #significantReturn | #pushOpened => EveryTab
      | #focus => RelatedTabs
      }
      if !isLoaded(feed) {
        if reach === EveryTab {
          bringAlong(feed, reach, KeepUnread)
        }
      } else {
        let scrolledDown = switch options->Option.flatMap(o => o.isScrolledDown) {
        | Some(value) => value
        | None => scrolledDownFeeds.current->Set.has(feed)
        }
        if !scrolledDown {
          PostUi.metric(
            analytics,
            "notifications:refresh",
            dict{"tab": JsValue.toUnknown(feed), "reason": JsValue.toUnknown(reason)},
          )
          refreshTab(feed, reach)->ignore
        } else {
          peekLatest(feed)->ignore
          if reach === EveryTab {
            bringAlong(feed, reach, KeepUnread)
          }
        }
      }
    }
    ReturnToScreen.useReturnToScreen({
      activeFeed,
      checkLatest,
      peekLatest: feed => peekLatest(feed)->ignore,
      scrolledDownFeeds,
    })
    // All being empty removes the tab bar and disables swiping.
    let (hasNoNotifications, setHasNoNotifications) = ReactState.useBoolState(false)
    let (loadingLatestPages, setLoadingLatestPages) = React.useState(() => Set.make())
    let withSpring = Reanimated.withSpringAnimatableValue
    let springDefaults = Reanimated.springDefaults
    let showHeader = React.useCallback1(
      @directive("'worklet'") () =>
        Reanimated.set(
          headerMode,
          withSpring(0.0, dict{...springDefaults, "overshootClamping": JsValue.toUnknown(true)}),
        ),
      [headerMode],
    )
    ReactNavigation.useFocusEffectCleanup(
      React.useCallback1(() => () => showHeader(), [showHeader]),
    )
    let logTabDisplayed = (page, reason) =>
      PostUi.metric(
        analytics,
        "notifications:tabDisplayed",
        dict{
          "tab": JsValue.toUnknown((tabs[page]->Option.getOrThrow).feed),
          "index": JsValue.toUnknown(page),
          "reason": JsValue.toUnknown(reason),
        },
      )
    ReactNavigation.useFocusEffect(
      FeedRootUi.useNonReactiveCallback(() =>
        logTabDisplayed(Array.findIndex(tabs, tab => tab.feed === activeFeed.current), #focus)
      ),
    )
    let (tabTaps, _) = React.useState(TabTaps.createTabTaps)
    <Pager.RootView
      onPageSelected={page => {
        let feed = (tabs[page]->Option.getOrThrow).feed
        let isTap = tabTaps.take(page, None)
        if feed !== activeFeed.current {
          activeFeed.current = feed
          logTabDisplayed(page, isTap ? #tap : #swipe)

          // A stale tab catches up once; otherwise we only peek without shifting rows.
          if staleFeeds.current->Set.delete(feed) {
            refresh(feed, Seen.Behind)
            ->JsPromise.thenDo(didLoad => {
              if !didLoad {
                staleFeeds.current->Set.add(feed)->ignore
              }
            })
            ->ignore
          } else {
            peekLatest(feed)->ignore
          }
        }
      }}
      onTabPressed={_ => showHeader()}
      onPageScrollStateChanged={@directive("'worklet'") state => {
        if state === #dragging {
          showHeader()
        }
      }}
    >
      <NotificationsHeader
        titleHeight onTitleLayout onHeightChange=setHeaderOffset loadingLatestPages
      >
        {!hasNoNotifications
          ? <Pager.TabBarView>
              {({selectedPage, selectPage, dragProgress}) =>
                <TabPills
                  tabs=pillTabs
                  selectedTab={(pillTabs[selectedPage]->Option.getOrThrow).key}
                  dragProgress
                  onSelectTab={tab => {
                    let page = Array.findIndex(pillTabs, candidate => candidate.key === tab)

                    // Re-pressing the selected tab scrolls it to the top.
                    if page === selectedPage {
                      emitSoftReset()
                    } else {
                      tabTaps.tap(page, None)
                    }
                    selectPage(page)
                  }}
                  contentContainerStyle={AppEnv.isWeb ? Ui.pbSm : Ui.pySm}
                />}
            </Pager.TabBarView>
          : ReactElements.falseNode}
      </NotificationsHeader>
      <NotificationPagerContent
        manageDrawerGesture=true scrollEnabled={!hasNoNotifications} testID="notificationsPagerView"
      >
        {React.array(
          Array.mapWithIndex(tabs, ({feed}, pageIndex) =>
            <PageList
              key={feed :> string}
              feed
              pageIndex={Int.toFloat(pageIndex)}
              headerOffset
              titleHeight
              seenAt=?seenAt
              onFirstLoad
              refresh={feed => refreshTab(feed, RelatedTabs)}
              peek=?{peeks->Map.get(feed)}
              onLoadingLatestChange={isLoading =>
                setLoadingLatestPages(pages => {
                  let next = Set.fromArray(Set.toArray(pages))
                  if isLoading {
                    next->Set.add(pageIndex)->ignore
                  } else {
                    next->Set.delete(pageIndex)->ignore
                  }
                  next
                })}
              onScrolledDownChange={isScrolledDown => {
                // Hidden web screens report scroll changes; keep the last visible state.
                if ReactNavigation.isFocused(navigation) {
                  if isScrolledDown {
                    scrolledDownFeeds.current->Set.add(feed)->ignore
                  } else {
                    scrolledDownFeeds.current->Set.delete(feed)->ignore
                  }
                }
              }}
              onEmptyChange=?{feed === #all ? Some(setHasNoNotifications) : None}
            />
          ),
        )}
      </NotificationPagerContent>
    </Pager.RootView>
  }
}

@react.component
let make = () => {
  let {translate} = Lingui.useLingui()
  let theme = Ui.useTheme()
  let {openComposer} = ProfileListScreenUi.useOpenComposer()
  <LayoutHeaderUi.Screen testID="notificationsScreen" noInsetTop=AppEnv.isNative>
    <HomeScreenUi.HeaderModeProvider>
      <NotificationsScreenInner />
    </HomeScreenUi.HeaderModeProvider>
    <ProfileListScreenUi.Fab
      testID="composeFAB"
      onPress={() => openComposer({logContext: #Fab})}
      icon={React.jsx(
        SvgIconEditBig.\"EditBig_Stroke2_Corner2_Rounded",
        dict{"size": JsValue.toUnknown("lg"), "fill": JsValue.toUnknown(Ui.white(theme.palette))},
      )}
      accessibilityRole=#button
      accessibilityLabel={translate(Lingui.msg({message: "New post", context: "action"}))}
      accessibilityHint=""
    />
  </LayoutHeaderUi.Screen>
}

let \"NotificationsScreen" = make
