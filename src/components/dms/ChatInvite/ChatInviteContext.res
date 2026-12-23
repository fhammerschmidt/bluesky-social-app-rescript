type status = [#loading | #error | #unavailable | #available]

type action = {
  label: string,
  accessibilityHint: string,
  icon: TEMPLATE.icon,
  color: [#primary | #secondary],
  disabled: bool,
  onPress: unit => unit,
  side: [#left | #right],
}

type preview = unknown

type context = {
  code: string,
  status: status,
  preview: option<preview>,
  action: option<action>,
  hasFixedHeight: bool,
}

let chatInviteContext: React.Context.t<Null.t<context>> = React.createContext(Null.null)

let useChatInvite = () =>
  switch React.useContext(chatInviteContext) {
  | Null.Value(ctx) => ctx
  | Null.Null => JsError.throwWithMessage("useChatInvite must be used within a ChatInvite.Root")
  }

let \"ChatInviteProvider" = chatInviteContext->React.Context.provider
@send external press: action => unit = "onPress"
