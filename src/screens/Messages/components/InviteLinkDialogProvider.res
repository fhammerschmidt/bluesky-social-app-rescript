module Panel = DmInfoPanelUi
module Profile = ProfileModeration
let context: React.Context.t<Null.t<BadgeUi.dialogControl>> = React.createContext(Null.null)
let useInviteLinkDialog = () => React.useContext(context)

type groupProps = {convo: Util.convoWithDetails, children: React.element}

let \"GroupInviteLinkDialogProvider" = (props: groupProps) => {
  let {currentAccount} = Panel.useSession()
  let control = BadgeUi.useDialogControl()
  let moderationOpts = Panel.useModerationOpts()
  let owner = props.convo.primaryMember
  switch (owner, moderationOpts) {
  | (Some(owner), Nullable.Value(moderationOpts)) =>
    let isOwner =
      Some(owner->Profile.did) ===
        currentAccount->Nullable.toOption->Option.map(account => account.did)
    React.jsxs(
      context->React.Context.provider,
      {
        value: Null.make(control),
        children: React.array([
          props.children,
          React.jsx(
            InviteLinkDialog.\"InviteLinkDialog",
            {convo: props.convo, control, owner, isOwner, moderationOpts},
          ),
        ]),
      },
    )
  | _ => <>{props.children}</>
  }
}

let \"GroupInviteLinkDialogProvider" = React.component(\"GroupInviteLinkDialogProvider")

type props = {convo: option<Util.convoWithDetails>, children: React.element}

let \"InviteLinkDialogProvider" = (props: props) =>
  switch props.convo {
  | Some(convo) if convo.kind == #group =>
    React.jsx(\"GroupInviteLinkDialogProvider", {convo, children: props.children})
  | _ => <>{props.children}</>
  }

let \"InviteLinkDialogProvider" = React.component(\"InviteLinkDialogProvider")

let make = \"InviteLinkDialogProvider"
