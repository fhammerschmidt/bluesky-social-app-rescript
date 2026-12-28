module Types = GroupedNotificationTypes
module Select = GroupedNotificationSelect
module Queries = GroupedNotificationQueries
module Policy = NotificationUnreadPolicy

type refreshMode = User | Behind

let load = (feed, page: Select.loadedPage): Policy.load => {
  feed,
  requestedAt: page.requestedAt,
  newestAt: Nullable.fromOption(page.newestAt),
  seenAt: Nullable.fromOption(page.seenAt),
}

let useSessionSeenAt = () => {
  let queryClient = ReactQuery.useQueryClient()
  let unreadApi = Unread.useUnreadNotificationsApi()
  let (seenAt, setSeenAt) = ReactState.useOptionalDispatchState()
  let (mountedAt, _) = React.useState(() => Date.now())
  // Only fresh first loads take the shared snapshot; an explicit refresh takes over a feed.
  let handledFeeds = React.useRef(Set.make())
  // A newer refresh overtakes an older one without applying its result.
  let latestRefreshes = React.useRef(Map.make())
  let applyLoad = (load, isRefresh) => {
    ReactState.dispatchUpdate(setSeenAt)(snapshot => Some(
      Policy.nextSeenAt({load, isRefresh, snapshot: Nullable.fromOption(snapshot)}),
    ))
    Policy.getMarkReadAt(load)->Option.forEach(seenAt =>
      unreadApi.markAllRead({seenAt: seenAt})->ignore
    )
  }
  let onFirstLoad = (feed, page: Select.loadedPage) => {
    if !(handledFeeds.current->Set.has(feed)) && !(page.requestedAt < mountedAt) {
      handledFeeds.current->Set.add(feed)->ignore
      applyLoad(load(feed, page), false)
    }
  }
  let refresh = async (feed, mode) => {
    // Do not cancel a user refresh to start a background refresh.
    if mode === Behind && latestRefreshes.current->Map.has(feed) {
      false
    } else {
      handledFeeds.current->Set.add(feed)->ignore
      let request = ref()
      latestRefreshes.current->Map.set(feed, request)->ignore
      let startedAt = Date.now()
      await Queries.refreshGroupedNotifications(queryClient, feed)
      switch latestRefreshes.current->Map.get(feed) {
      | Some(latest) if latest === request =>
        latestRefreshes.current->Map.delete(feed)->ignore
        switch Queries.getGroupedNotificationsTop(queryClient, feed) {
        | Nullable.Value(page) if !(page.requestedAt < startedAt) =>
          applyLoad(load(feed, page), mode === User)
          true
        | _ => false
        }
      | _ => false
      }
    }
  }
  (seenAt, onFirstLoad, refresh)
}
