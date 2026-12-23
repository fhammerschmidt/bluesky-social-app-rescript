module Context = ChatInviteContext
module Style = Bindings.NativeStyle
module Invite = ChatInviteUi
module Ui = RescriptUi

type props = {onPress?: unit => unit, style?: Style.t}

let \"JoinButton" = (props: props) => {
  let {action, hasFixedHeight} = Context.useChatInvite()
  switch action {
  | Some(action) =>
    <Invite.Button
      testID="joinButton"
      onPress={() => {
        props.onPress->Option.forEach(f => f())
        action->Context.press
      }}
      label=action.label
      accessibilityHint=action.accessibilityHint
      size=#medium
      color=action.color
      disabled=action.disabled
      style={Style.Array([Ui.wFull, props.style->Option.getOr(Style.Undefined)])}
    >
      {action.side == #left ? <Invite.ButtonIcon icon=action.icon /> : React.null}
      <Invite.ButtonText allowFontScaling={!hasFixedHeight}>
        {React.string(action.label)}
      </Invite.ButtonText>
      {action.side == #right ? <Invite.ButtonIcon icon=action.icon /> : React.null}
    </Invite.Button>
  | None => React.null
  }
}

let \"JoinButton" = React.component(\"JoinButton")
