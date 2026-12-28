type menu = [#share | #options]

type action = [
  | #copyLink
  | #share
  | #createPost
  | #sendViaChat
  | #showMore
  | #showLess
  | #viewExternal
  | #viewProfile
  | #report
]

type opened = {...AtmosphereMetricTypes.contentContext, menu: menu}
type actionPayload = {...opened, action: action}
type optionsPayload = {...actionPayload, reportCollection: option<string>}
type openedFields = {menu: menu}
type actionFields = {...openedFields, action: action}
type optionsFields = {...actionFields, reportCollection: option<string>}

@val @scope("Object")
external mergeOpened: (
  dict<unknown>,
  AtmosphereMetricTypes.contentContext,
  openedFields,
) => opened = "assign"

@val @scope("Object")
external mergeAction: (
  dict<unknown>,
  AtmosphereMetricTypes.contentContext,
  actionFields,
) => actionPayload = "assign"

@val @scope("Object")
external mergeOptions: (
  dict<unknown>,
  AtmosphereMetricTypes.contentContext,
  optionsFields,
) => optionsPayload = "assign"

@send
external opened: (PostUi.analytics, @as("atmosphere:menu:opened") _, opened) => unit = "metric"

@send
external acted: (PostUi.analytics, @as("atmosphere:menu:action") _, actionPayload) => unit =
  "metric"

@send
external actedOptions: (PostUi.analytics, @as("atmosphere:menu:action") _, optionsPayload) => unit =
  "metric"

let logShare = (analytics, content, menu, action) =>
  content->Option.forEach(content => acted(analytics, mergeAction(dict{}, content, {menu, action})))

let logOptions = (analytics, content, action, reportCollection) =>
  content->Option.forEach(content =>
    actedOptions(
      analytics,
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
          opened(analytics, mergeOpened(dict{}, content, {menu: menu}))
        )
        if options === Nullable.undefined {
          openNoArgs(control)
        } else {
          PostMenuAnchor.openRaw(control, options)->ignore
        }
      },
    },
  )
