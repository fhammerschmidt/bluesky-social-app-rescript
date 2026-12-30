module Actions = DmMessageActionUi

type props = Actions.wrapperProps

module AccessibleView = NativeView.AccessibilityActions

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
              switch trigger {
              | ContextMenuTypes.Native({control}) =>
                <AccessibleView
                  accessible=true
                  accessibilityActions={[
                    {name: #activate, label: l(Lingui.msg({message: "Open message options"}))},
                  ]}
                  onAccessibilityAction={() => control.open_(#full)}
                >
                  {props.children}
                </AccessibleView>
              | Web(_) => React.null
              },
          },
        ),
    },
  )
}

let \"ActionsWrapper" = React.component(\"ActionsWrapper")
