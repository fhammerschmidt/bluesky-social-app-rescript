// Poll for the unread badge and refresh pill, and mark notifications seen.
module Types = NotificationQueryTypes
module Query = NotificationQueryUtil

let updateInterval = 30.0 * 1000.0

type broadcast
type broadcastData = {event: string}
type message = {data: broadcastData}
type listener = message => unit

@module("#/lib/broadcast") @new external createBroadcast: string => broadcast = "default"
@send external postMessage: (broadcast, broadcastData) => unit = "postMessage"
@send external addListener: (broadcast, @as("message") _, listener) => unit = "addEventListener"

@send
external removeListener: (broadcast, @as("message") _, listener) => unit = "removeEventListener"

@get external messageData: message => broadcastData = "data"
@get external messageEvent: broadcastData => string = "event"

let broadcast = createBroadcast("NOTIFS_BROADCAST_CHANNEL")

type markInput = {seenAt: Date.t}
type api = {markAllRead: markInput => promise<unit>}
type seenParams = {seenAt: string}

@module("#/lexicons") @scope(("app", "bsky", "notification"))
external updateSeen: RescriptAtproto.Client.method<seenParams, unit> = "updateSeen"

@module("#/lib/notifications/notifications")
external resetBadgeCount: unit => promise<unit> = "resetBadgeCount"

let stateContext = React.createContext("")
ReactState.setContextDisplayName(stateContext, "NotificationsUnreadStateContext")
let lastCheckContext = React.createContext(Nullable.undefined)
ReactState.setContextDisplayName(lastCheckContext, "NotificationsUnreadLastCheckContext")
let apiContext = React.createContext({markAllRead: async _ => ()})
ReactState.setContextDisplayName(apiContext, "NotificationsUnreadApiContext")

// A concrete record state can receive either the direct value or the native
// updater. The latter must run when React applies it, not when it is queued.
@unboxed
type lastCheckUpdate =
  | Set(Types.unreadCheck)
  | Modify(Nullable.t<Types.unreadCheck> => Nullable.t<Types.unreadCheck>)

@module("react")
external useLastCheckState: unit => (Nullable.t<Types.unreadCheck>, lastCheckUpdate => unit) =
  "useState"

type checkOptions = {isPoll?: bool}
type checkUnread = option<checkOptions> => promise<unit>
@get external isPoll: checkOptions => option<bool> = "isPoll"
@send external checkNow: React.ref<Nullable.t<checkUnread>> => promise<unit> = "current"
@get external responseNotifications: Query.response => array<Types.notification> = "notifications"
@get external seenAt: markInput => Date.t = "seenAt"

let countUnread = notifications =>
  JsArray.rawLength(
    JsArray.filter(notifications, notification =>
      !RescriptAtproto.Notification.notificationIsRead(notification)
    ),
  )

let countLabel = count =>
  if count >= 30.0 {
    "30+"
  } else if count === 0.0 {
    ""
  } else {
    JsValue.toString(count)
  }

type props = {children?: React.element}
@get external rawChildren: props => React.element = "children"

@react.componentWithProps
let make =
  @directive("'use no memo'") (props: props) => {
    let children = rawChildren(props)
    let hasSession = ListQueryContext.sessionHasSession(ListQueryContext.useSession())
    let client = ListQueryContext.useAppviewClient()
    let moderationOpts = ListQueryContext.useModerationOptsOption()

    let unreadState = ReactState.useStringState("")
    let numUnread = JsArray.pairFirst(unreadState)
    let setNumUnread = JsArray.pairSecond(unreadState)
    let checkState = useLastCheckState()
    let lastCheck = JsArray.pairFirst(checkState)
    let setLastCheck = JsArray.pairSecond(checkState)

    let checkUnreadRef: React.ref<Nullable.t<checkUnread>> = React.useRef(Nullable.null)
    let unreadCountRef = React.useRef(0.0)

    React.useEffect1(() => {
      if !hasSession || !JsValue.isTruthy(checkUnreadRef.current) {
        None
      } else {
        checkNow(checkUnreadRef)->ignore
        let interval = Timer.setIntervalReturning(() =>
          switch checkUnreadRef.current {
          | Nullable.Value(check) =>
            Nullable.make(JsValue.applyOne(check, checkUnreadRef, [Some({isPoll: true})]))
          | _ => Nullable.undefined
          }
        , updateInterval)
        Some(() => Timer.clearInterval(interval))
      }
    }, [hasSession])

    React.useEffect1(() => {
      let listener = event => {
        let data = messageData(event)
        unreadCountRef.current = if messageEvent(data) === "30+" {
          30.0
        } else if messageEvent(data) === "" {
          0.0
        } else {
          let count = JsString.parseIntRadix(messageEvent(data), 10)
          JsValue.isTruthy(count) ? count : 1.0
        }
        setNumUnread(messageEvent(data))
      }
      broadcast->addListener(listener)
      Some(() => broadcast->removeListener(listener))
    }, [setNumUnread])

    let isFetchingRef = React.useRef(false)
    let lastMarkedReadAt = React.useRef(0.0)
    let cleanup = () => isFetchingRef.current = false

    let checkUnread = NativeControl.createSelectedAwaitFinallyGuard(input => {
      // Default parameter destructuring happens before the original try/finally.
      let options: checkOptions = switch input {
      | None => {}
      | Some(options) => options
      }
      let polling = JsValue.isTruthy(isPoll(options))
      // The original finally also runs on synchronous failure and early return.
      NativeControl.tryCatchSync(
        () => {
          if (
            !hasSession ||
            NativeApi.AppState.currentState !== Nullable.make(#active) ||
            polling &&
            unreadCountRef.current !== 0.0 &&
            (unreadCountRef.current >= 30.0 || Math.random() >= 0.5) ||
            isFetchingRef.current
          ) {
            cleanup()
            None
          } else {
            isFetchingRef.current = true
            let requestedAt = Date.now()
            Some({
              NativeControl.start: () =>
                Query.fetchUnreadCheckPage({client, limit: 40.0, moderationOpts}),
              onSuccess: response => {
                let notifications = responseNotifications(response)

                // A check asked before a completed mark-read may be stale.
                if !(requestedAt < lastMarkedReadAt.current) {
                  let unreadCount = countUnread(notifications)
                  let unreadCountStr = countLabel(unreadCount)
                  unreadCountRef.current = unreadCount
                  setNumUnread(unreadCountStr)
                  setLastCheck(Set(Query.summarizeUnreadCheck(notifications, requestedAt)))
                  broadcast->postMessage({event: unreadCountStr})
                }
              },
              onFailure: reason => JsExn.throw(reason),
              onFinally: cleanup,
            })
          }
        },
        reason => {
          cleanup()
          JsExn.throw(reason)
        },
      )
    })
    checkUnreadRef.current = Nullable.make(checkUnread)

    let api = React.useMemo1(() => {
      markAllRead: async input => {
        let seenAt = seenAt(input)
        let _ = await RescriptAtproto.Client.call(
          client,
          updateSeen,
          {seenAt: Date.toISOString(seenAt)},
        )
        lastMarkedReadAt.current = Date.now()
        unreadCountRef.current = 0.0
        setNumUnread("")
        setLastCheck(Modify(check => Query.markUnreadCheckSeen(check, Date.getTime(seenAt))))
        broadcast->postMessage({event: ""})
        resetBadgeCount()->ignore
      },
    }, [client])

    React.jsx(
      stateContext->React.Context.provider,
      {
        value: numUnread,
        children: React.jsx(
          lastCheckContext->React.Context.provider,
          {
            value: lastCheck,
            children: React.jsx(apiContext->React.Context.provider, {value: api, children}),
          },
        ),
      },
    )
  }

let \"Provider" = make
let useUnreadNotifications = () => React.useContext(stateContext)
let useLastUnreadCheck = () => React.useContext(lastCheckContext)
let useUnreadNotificationsApi = () => React.useContext(apiContext)
