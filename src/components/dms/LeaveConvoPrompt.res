module Lingui = Bindings.Lingui

type props = {
  control: BadgeUi.dialogControl,
  convoId: string,
  currentScreen: [#list | #conversation],
  hasMessages?: bool,
}

type navigation
type state
type action
type actionParams = {animation: [#pop]}
@module("@react-navigation/native") external useNavigation: unit => navigation = "useNavigation"
@send external getState: navigation => state = "getState"
@send external dispatch: (navigation, action) => unit = "dispatch"

@module("#/lib/routes/navigation")
external getMessagesNavigationAction: (actionParams, state, [#replace]) => action =
  "getMessagesNavigationAction"

@module("#/lib/strings/errors") external isNetworkError: unknown => bool = "isNetworkError"
type method

@module("#/lexicons") @scope(("chat", "bsky", "convo"))
external leaveConvoMethod: method = "leaveConvo"

@module("#/lib/xrpc-error")
external matchError: (unknown, method) => option<[#InvalidConvo | #OwnerCannotLeave]> =
  "matchXrpcError"

type mutationOptions = {onMutate: unit => unit, onError: unknown => unit}
type mutation = {mutate: unit => unit}

@module("#/state/queries/messages/leave-conversation")
external useLeaveConvo: (string, mutationOptions) => mutation = "useLeaveConvo"

type toastOptions = {@as("type") kind: [#error]}
@module("#/components/Toast") external showToast: (string, toastOptions) => unit = "show"

module Basic = {
  type props = {
    control: BadgeUi.dialogControl,
    title: string,
    description: string,
    confirmButtonCta: string,
    confirmButtonColor: [#negative],
    onConfirm: unit => unit,
  }

  @module("#/components/Prompt") external make: React.component<props> = "Basic"
}

let \"LeaveConvoPrompt" = (props: props) => {
  let l = Lingui.useLingui().translate
  let navigation = useNavigation()
  let {mutate: leaveConvo} = useLeaveConvo(
    props.convoId,
    {
      onMutate: () => {
        if props.currentScreen == #conversation {
          navigation->dispatch(
            getMessagesNavigationAction({animation: #pop}, navigation->getState, #replace),
          )
        }
      },
      onError: error => {
        // Preserve the original eager translation before classification.
        let fallback = l(Lingui.msg({message: "Could not leave chat"}))
        let message = if isNetworkError(error) {
          l(
            Lingui.msg({
              message: "A network error occurred. Please check your internet connection.",
            }),
          )
        } else {
          switch matchError(error, leaveConvoMethod) {
          | Some(#InvalidConvo) => l(Lingui.msg({message: "Conversation not found."}))
          | Some(#OwnerCannotLeave) =>
            l(Lingui.msg({message: "Owner must lock the group before leaving."}))
          | _ => fallback
          }
        }
        showToast(message, {kind: #error})
      },
    },
  )
  <Basic
    control={props.control}
    title={l(Lingui.msg({message: "Leave conversation"}))}
    description={props.hasMessages->Option.getOr(true)
      ? l(
          Lingui.msg({
            message: "Are you sure you want to leave this conversation? Your messages will be deleted for you, but not for the other participants.",
          }),
        )
      : l(Lingui.msg({message: "Are you sure you want to leave this conversation?"}))}
    confirmButtonCta={l(Lingui.msg({message: "Leave"}))}
    confirmButtonColor=#negative
    onConfirm={() => leaveConvo()}
  />
}

let \"LeaveConvoPrompt" = React.component(\"LeaveConvoPrompt")
