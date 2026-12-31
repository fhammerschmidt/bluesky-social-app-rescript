type menu = AtmosphereMetricTypes.menu
type action = AtmosphereMetricTypes.menuAction

type openedFields = {menu: menu}
type actionFields = {...openedFields, action: action}
type optionsFields = {...actionFields, reportCollection: option<string>}

@val @scope("Object")
external mergeOpened: (
  dict<unknown>,
  AtmosphereMetricTypes.contentContext,
  openedFields,
) => AtmosphereMetricTypes.menuOpened = "assign"

@val @scope("Object")
external mergeAction: (
  dict<unknown>,
  AtmosphereMetricTypes.contentContext,
  actionFields,
) => AtmosphereMetricTypes.menuActionPayload = "assign"

@val @scope("Object")
external mergeOptions: (
  dict<unknown>,
  AtmosphereMetricTypes.contentContext,
  optionsFields,
) => AtmosphereMetricTypes.menuActionPayload = "assign"

let logShare = (analytics, content, menu, action) =>
  content->Option.forEach(content =>
    PostUi.metricEvent(
      analytics,
      MetricEvent.atmosphereMenuAction,
      mergeAction(dict{}, content, {menu, action}),
    )
  )

let logOptions = (analytics, content, action, reportCollection) =>
  content->Option.forEach(content =>
    PostUi.metricEvent(
      analytics,
      MetricEvent.atmosphereMenuAction,
      mergeOptions(dict{}, content, {menu: #options, action, reportCollection}),
    )
  )

@send external openNoArgs: ConvoUi.menuControl => unit = "open"
type openOverride = {@as("open") openMenu: Nullable.t<PostMenuAnchor.openOptions> => unit}

let loggedControl = (control, analytics, content, menu) =>
  JsObject.copyWithOverrides(
    control,
    {
      openMenu: options => {
        content->Option.forEach(content =>
          PostUi.metricEvent(
            analytics,
            MetricEvent.atmosphereMenuOpened,
            mergeOpened(dict{}, content, {menu: menu}),
          )
        )
        if options === Nullable.undefined {
          openNoArgs(control)
        } else {
          PostMenuAnchor.openRaw(control, options)->ignore
        }
      },
    },
  )
