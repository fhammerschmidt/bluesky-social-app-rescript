module Actions = DmMessageActionUi
module ReactionUi = DmReactionUi
module Lingui = Bindings.Lingui
module Profile = Bindings.ProfileModeration

type context = {
  openDeleteMessage: DmLexicon.message => unit,
  openReportMessage: (DmLexicon.message, option<Profile.view>) => unit,
  openReactions: DmLexicon.message => unit,
}

type props = {children: React.element}
type reportTarget = {message: DmLexicon.message, senderProfile: option<Profile.view>}
type subject = {view: [#message], convoId: string, message: DmLexicon.message}
type reportParams = {convoId: string, did: string}
type item = {@as("type") kind: string, message: DmLexicon.message}
@get external items: Util.convoState => array<item> = "items"
@get external messageSender: DmLexicon.message => DmLexicon.sender = "sender"
type queryClient
@module("@tanstack/react-query") external useQueryClient: unit => queryClient = "useQueryClient"

@module("#/state/queries/unstable-profile-cache")
external cacheProfile: (queryClient, Profile.view) => unit = "unstableCacheProfileView"

module ReportDialog = {
  type props = {
    control: BadgeUi.dialogControl,
    subject: option<subject>,
    onAfterSubmit: unit => unit,
    onClose: unit => unit,
  }

  @module("#/components/moderation/ReportDialog")
  external make: React.component<props> = "ReportDialog"
}

module AfterReportDialog = {
  type props = {
    control: BadgeUi.dialogControl,
    currentScreen: [#conversation],
    params: reportParams,
    onClose: unit => unit,
  }

  @module("#/components/dms/AfterReportDialog")
  external make: React.component<props> = "AfterReportDialog"
}

module DeletePrompt = {
  type props = {
    control: BadgeUi.dialogControl,
    title: string,
    description: string,
    confirmButtonCta: string,
    confirmButtonColor: [#negative],
    onConfirm: unit => unit,
    onClose: unit => unit,
  }

  @module("#/components/Prompt") external make: React.component<props> = "Basic"
}

let context = React.createContext(Null.null)

let useMessageDialogs = () =>
  switch React.useContext(context) {
  | Null.Value(ctx) => ctx
  | Null.Null => JsError.throwWithMessage("useMessageDialogs must be used within a MessageOverlays")
  }

let \"MessageOverlays" = (props: props) => {
  let l = Lingui.useLingui().translate
  let queryClient = useQueryClient()
  let convo = Actions.useConvoActive()
  let deleteControl = ReactionUi.usePromptControl()
  let reportControl = ReactionUi.usePromptControl()
  let afterReportControl = ReactionUi.usePromptControl()
  let reactionsControl = BadgeUi.useDialogControl()
  let (deleteTarget, setDeleteTarget) = ReactionUi.useNullState(Null.null)
  let (reportTarget, setReportTarget) = ReactionUi.useNullState(Null.null)
  let (afterReportTarget, setAfterReportTarget) = ReactionUi.useNullState(Null.null)
  let (reactionsTarget, setReactionsTarget) = ReactionUi.useNullState(Null.null)
  let openDeleteMessage = React.useCallback1(message => {
    setDeleteTarget(Null.make(message))
    deleteControl->BadgeUi.openDialog
  }, [deleteControl])
  let openReportMessage = React.useCallback1((message, senderProfile) => {
    setReportTarget(Null.make({message, senderProfile}))
    reportControl->BadgeUi.openDialog
  }, [reportControl])
  let openReactions = React.useCallback0(message => setReactionsTarget(Null.make(message)))
  // Open conditionally mounted dialogs only after their control refs are attached.
  React.useEffect2(() => {
    if reactionsTarget !== Null.null {
      reactionsControl->BadgeUi.openDialog
    }
    None
  }, (reactionsTarget, reactionsControl))
  React.useEffect2(() => {
    if afterReportTarget !== Null.null {
      afterReportControl->BadgeUi.openDialog
    }
    None
  }, (afterReportTarget, afterReportControl))
  let onConfirmDelete = React.useCallback3(() =>
    switch deleteTarget {
    | Null.Value(target) =>
      ReactionUi.configureNext(ReactionUi.easeInEaseOut)
      convo
      ->ReactionUi.deleteMessage(target->Actions.messageId)
      ->ReactionUi.thenDelete(() =>
        Actions.toast(l(Lingui.msg({message: "Message deleted", context: "toast"})))
      )
      ->Actions.catchReaction(() =>
        Actions.toast(l(Lingui.msg({message: "Failed to delete message"})))
      )
      ->ignore
    | Null.Null => ()
    }
  , (l, convo, deleteTarget))
  let onAfterReportSubmit = React.useCallback2(() =>
    switch reportTarget {
    | Null.Value(target) =>
      target.senderProfile->Option.forEach(profile => cacheProfile(queryClient, profile))
      setAfterReportTarget(Null.make(target.message))
    | Null.Null => ()
    }
  , (queryClient, reportTarget))
  let ctx = React.useMemo3(
    () => {openDeleteMessage, openReportMessage, openReactions},
    (openDeleteMessage, openReportMessage, openReactions),
  )
  // Read the live message so optimistic changes appear without closing the dialog.
  let reactionsMessage = React.useMemo2(() =>
    switch reactionsTarget {
    | Null.Null => Null.null
    | Null.Value(target) =>
      switch convo
      ->items
      ->Array.find(item =>
        (item.kind == "message" || item.kind == "pending-message") &&
          item.message->Actions.messageId == target->Actions.messageId
      ) {
      | Some(item) => Null.make(item.message)
      | None => reactionsTarget
      }
    }
  , (convo->items, reactionsTarget))
  let reportSubject = switch reportTarget {
  | Null.Value(target) =>
    Some({view: #message, convoId: (convo->Actions.activeDetails).view.id, message: target.message})
  | Null.Null => None
  }
  React.jsxs(
    context->React.Context.provider,
    {
      value: Null.make(ctx),
      children: React.array([
        props.children,
        <ReportDialog
          control=reportControl
          subject=reportSubject
          onAfterSubmit=onAfterReportSubmit
          onClose={() => setReportTarget(Null.null)}
        />,
        switch afterReportTarget {
        | Null.Value(target) =>
          <AfterReportDialog
            control=afterReportControl
            currentScreen=#conversation
            params={{
              convoId: (convo->Actions.activeDetails).view.id,
              did: (target->messageSender).did,
            }}
            onClose={() => setAfterReportTarget(Null.null)}
          />
        | Null.Null => React.null
        },
        switch reactionsMessage {
        | Null.Value(message) =>
          React.jsx(
            ReactionsDialog.\"ReactionsDialog",
            {
              control: reactionsControl,
              relatedProfiles: convo->ReactionUi.relatedProfiles,
              message,
              onClose: () => setReactionsTarget(Null.null),
            },
          )
        | Null.Null => React.null
        },
        <DeletePrompt
          control=deleteControl
          title={l(Lingui.msg({message: "Delete message"}))}
          description={l(
            Lingui.msg({
              message: "Are you sure you want to delete this message? The message will be deleted for you, but not for the other participants.",
            }),
          )}
          confirmButtonCta={l(Lingui.msg({message: "Delete"}))}
          confirmButtonColor=#negative
          onConfirm=onConfirmDelete
          onClose={() => setDeleteTarget(Null.null)}
        />,
      ]),
    },
  )
}

let \"MessageOverlays" = React.component(\"MessageOverlays")
