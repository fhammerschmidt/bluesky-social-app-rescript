module Profile = Bindings.ProfileModeration
module JsValue = Bindings.JsValue
type meta = {isNoPwi: bool, allowOverride: bool}

type context = {
  isContentVisible: bool,
  setIsContentVisible: bool => unit,
  info: UseModerationCauseDescription.description,
  showInfoDialog: unit => unit,
  meta: meta,
}

// Preserve the original empty default object. The context is populated by
// Outer; consumers outside a provider see the same incomplete default.
type emptyContext = {}

@module("react")
external createEmptyContext: emptyContext => React.Context.t<context> = "createContext"

let context = createEmptyContext({})
Bindings.ReactState.setContextDisplayName(context, "HiderContext")
let useHider = () => React.useContext(context)

module ContextProvider = {
  let make = React.Context.provider(context)
}

type outerProps = {
  modui: Nullable.t<Profile.ui>,
  isContentVisibleInitialState?: bool,
  allowOverride?: bool,
  children?: React.element,
}

@get @return(nullable) external overrideOption: outerProps => option<bool> = "allowOverride"

@get
external rawDefinition: UseModerationCauseDescription.cause => UseLabelInfo.definition = "labelDef"

let \"Outer" = React.component((props: outerProps) => {
  let control = ModerationDetailsDialog.useModerationDetailsDialogControl()
  let modui = Nullable.toOption(props.modui)
  let blur = modui->Option.flatMap(Moderation.firstBlur)
  let (isContentVisible, setIsContentVisible) = Bindings.ReactState.useBoolState(
    JsValue.isTruthy(props.isContentVisibleInitialState) || !JsValue.isTruthy(blur),
  )
  let info = UseModerationCauseDescription.useModerationCauseDescription(Nullable.fromOption(blur))
  let meta = {
    isNoPwi: modui
    ->Option.flatMap(ui =>
      Moderation.blurs(ui)->Array.find(
        cause => cause.kind == "label" && rawDefinition(cause).identifier == "!no-unauthenticated",
      )
    )
    ->JsValue.isTruthy,
    allowOverride: switch overrideOption(props) {
    | Some(allow) => allow
    | None => !(modui->Option.map(Profile.noOverride)->Option.getOr(false))
    },
  }
  let showInfoDialog = () => BadgeUi.openDialog(control)
  let onSetContentVisible = show =>
    if meta.allowOverride {
      setIsContentVisible(show)
    }
  let ctx = {isContentVisible, setIsContentVisible: onSetContentVisible, showInfoDialog, info, meta}
  <ContextProvider value=ctx>
    {props.children->Option.getOr(Bindings.ReactElements.undefined)}
    <ModerationDetailsDialog control modcause=?blur />
  </ContextProvider>
})

type childrenProps = {children: React.element}

let \"Content" = React.component(({children}: childrenProps) => {
  let ctx = useHider()
  ctx.isContentVisible ? children : React.null
})

let \"Mask" = React.component(({children}: childrenProps) => {
  let ctx = useHider()
  ctx.isContentVisible ? React.null : children
})
