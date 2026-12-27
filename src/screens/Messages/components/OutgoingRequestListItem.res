module Style = NativeStyle
module Ui = RescriptUi
module S = DmRequestListUi
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
module View = NativeView
type props = {convo: S.outgoing}

let \"OutgoingRequestListItem" = ({convo: convoView}: props) => {
  let t = Ui.useTheme()
  let l = Lingui.useLingui().translate
  let prompt = DmReactionUi.usePromptControl()
  let {mutate: withdrawRequest, isPending: isWithdrawPending} = GroupChatJoinUi.useWithdraw(
    Some({
      onSuccess: _ => GroupChatJoinUi.toast(l(Lingui.msg({message: "Join request rescinded."}))),
      onError: reason => {
        let error = JsValue.toUnknown(reason)
        let errorMessage = l(
          Lingui.msg({message: "Failed to rescind your request. Please try again."}),
        )
        let errorMessage = if GroupChatJoinUi.isNetworkError(error) {
          l(
            Lingui.msg({
              message: "There was a problem with your internet connection, please try again",
            }),
          )
        } else if (
          GroupChatJoinUi.matchError(error, GroupChatJoinUi.withdrawJoinRequest) ==
            Some("InvalidJoinRequest")
        ) {
          l(Lingui.msg({message: "Invalid rescind request."}))
        } else {
          errorMessage
        }
        GroupChatJoinUi.toast(errorMessage)
      },
    }),
  )
  <>
    {React.jsx(
      S.rawLink,
      dict{
        "label": JsValue.toUnknown(l(Lingui.msg({message: "Rescind request to join group chat"}))),
        ...DmStatusUi.createStaticClick(() => prompt->BadgeUi.openDialog),
        "children": JsValue.toUnknown(({hovered, pressed, focused}: Ui.interaction) =>
          <View
            style={Style.Array([
              Ui.flexRow,
              Ui.alignCenter,
              Ui.flex1,
              S.pxLg,
              S.pyMd,
              Ui.gapMd,
              hovered || pressed || focused ? Style.Object(t.atoms.bg_contrast_25) : Style.False,
            ])}
          >
            <AvatarBubbles profiles={[convoView.owner]} count=convoView.memberCount size=48. />
            <View style={Style.Array([Ui.flex1])}>
              <View style={Style.Array([Ui.wFull, Ui.flexRow, Ui.alignCenter, Ui.gapXs, S.pb2xs])}>
                <View style={Style.Array([Ui.flexShrink])}>
                  <Ui.Text
                    emoji=true numberOfLines=1. style={Style.Array([Ui.textMd, Ui.fontSemiBold])}
                  >
                    {React.string(convoView.name)}
                  </Ui.Text>
                </View>
                {switch convoView.viewer
                ->Nullable.toOption
                ->Option.flatMap(viewer => viewer.requestedAt->Nullable.toOption) {
                | Some(timestamp) if timestamp !== "" =>
                  React.jsx(
                    TimeElapsed.\"TimeElapsed",
                    {
                      timestamp,
                      children: ({timeElapsed}) =>
                        <Ui.Text
                          style={Style.Array([
                            Ui.textSm,
                            Style.Object(t.atoms.text_contrast_medium),
                            Ui.web(
                              Style.Object(
                                dict{"whiteSpace": JsValue.toUnknown("preserve nowrap")},
                              ),
                            ),
                          ])}
                        >
                          {React.string(timeElapsed)}
                        </Ui.Text>,
                    },
                  )
                | _ => React.null
                }}
              </View>
              <Ui.Text
                numberOfLines=1.
                style={Style.Array([Ui.textSm, Style.Object(t.atoms.text_contrast_high)])}
              >
                {Lingui.trans(
                  Lingui.msg({
                    message: "You requested to join",
                    comment: "Displayed when the user has requested to join a group chat.",
                  }),
                )}
              </Ui.Text>
            </View>
          </View>
        ),
      },
    )}
    <S.Basic
      control=prompt
      title={l(Lingui.msg({message: "Rescind request"}))}
      description={l(
        Lingui.msgTag`Are you sure you want to rescind your request to join ${Lingui.Text(
          convoView.name,
        )}?`,
      )}
      confirmButtonCta={l(Lingui.msg({message: "Rescind request"}))}
      onConfirm={() =>
        prompt->BadgeUi.closeThen(() => {
          if !isWithdrawPending {
            withdrawRequest({convoId: convoView.convoId})
          }
        })}
    />
  </>
}

let \"OutgoingRequestListItem" = React.component(\"OutgoingRequestListItem")

let make = \"OutgoingRequestListItem"
