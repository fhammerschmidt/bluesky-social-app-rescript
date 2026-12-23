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

let useChatInvite: unit => context
let \"ChatInviteProvider": React.component<React.Context.props<Null.t<context>>>
@send external press: action => unit = "onPress"
