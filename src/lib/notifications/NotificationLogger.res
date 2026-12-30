@module("#/logger") @scope(("Logger", "Context")) external notifications: string = "Notifications"
@module("#/logger") @scope("Logger") external create: string => PostUi.logger = "create"
let logger = create(notifications)

type context
@get external context: PostUi.logger => context = "Context"
@get external notificationsContext: context => string = "Notifications"
@send external useChild: (PostUi.logger, string) => PostUi.logger = "useChild"
@send external debug: (PostUi.logger, string, 'data) => unit = "debug"
@send external debugMessage: (PostUi.logger, string) => unit = "debug"
@send external error: (PostUi.logger, string, 'data) => unit = "error"

let useNotificationsChild = analytics => {
  let logger = PostUi.logger(analytics)
  useChild(logger, notificationsContext(context(logger)))
}

@send external warn: (PostUi.logger, string, 'data) => unit = "warn"
