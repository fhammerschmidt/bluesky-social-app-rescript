module Lingui = Bindings.Lingui
module Actions = DmMessageActionUi

type props = Actions.wrapperProps

module SwipeToReply = {
  type props = {
    isFromSelf: bool,
    onReply: unit => unit,
    children: Actions.panGesture => React.element,
  }

  @module("#/components/dms/SwipeToReply") external make: React.component<props> = "SwipeToReply"
}

type accessibilityAction = {name: [#activate], label: string}

module AccessibleView = {
  type props = {
    accessible: bool,
    accessibilityActions: array<accessibilityAction>,
    onAccessibilityAction: unit => unit,
    children: React.element,
  }

  @module("react-native") external make: React.component<props> = "View"
}

let \"ActionsWrapper" = (props: props) => {
  let l = Lingui.useLingui().translate
  let {setReply} = MessageReplies.useMessageReplies()
  <SwipeToReply isFromSelf={props.isFromSelf} onReply={() => setReply(props.message)}>
    {swipeGesture =>
      React.jsx(
        MessageContextMenu.\"MessageContextMenu",
        {
          message: props.message,
          senderProfile: props.senderProfile,
          moderationOpts: props.moderationOpts,
          swipeGesture,
          children: trigger =>
            trigger.isNative
              ? <AccessibleView
                  accessible=true
                  accessibilityActions={[
                    {name: #activate, label: l(Lingui.msg({message: "Open message options"}))},
                  ]}
                  onAccessibilityAction={() => trigger.control->Actions.openNativeMenu(#full)}
                >
                  {props.children}
                </AccessibleView>
              : React.null,
        },
      )}
  </SwipeToReply>
}

let \"ActionsWrapper" = React.component(\"ActionsWrapper")
