module Lingui = Bindings.Lingui
module Actions = DmMessageActionUi

type props = Actions.wrapperProps

module AccessibleView = Bindings.NativeView.AccessibilityActions

let \"ActionsWrapper" = (props: props) => {
  let l = Lingui.useLingui().translate
  let {setReply} = MessageReplies.useMessageReplies()
  React.jsx(
    SwipeToReply.\"SwipeToReply",
    {
      isFromSelf: props.isFromSelf,
      onReply: () => setReply(props.message),
      children: swipeGesture =>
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
        ),
    },
  )
}

let \"ActionsWrapper" = React.component(\"ActionsWrapper")
