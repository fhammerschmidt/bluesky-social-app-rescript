module Profile = Bindings.ProfileModeration
module Lingui = Bindings.Lingui
module JsValue = Bindings.JsValue
module Lex = LexiconBindings
module Dm = DmLexicon

type action = {
  kind: [#profile | #inviteLink],
  profile?: Profile.view,
  displayName?: string,
}

type info = {@as("Icon") icon: TEMPLATE.icon, message: Lingui.descriptor, action?: action}
type options = {short: bool}
type relatedProfiles = Map.t<string, Profile.view>
type memberEvent = [#added | #removed | #joined | #left]

@get external displayName: action => string = "displayName"
@get external newName: Dm.editGroup => string = "newName"

let getProfileAction = (user: Dm.sender, profiles: relatedProfiles) =>
  profiles
  ->Map.get(user.did)
  ->Option.map(profile => {
    kind: #profile,
    profile,
    displayName: CreateSanitizedDisplayName.createSanitizedDisplayName(
      profile,
      None,
      Nullable.undefined,
    ),
  })

let memberEvent = data =>
  switch Lex.asType(Dm.addMember, data) {
  | Nullable.Value(data) => Some((#added, data.member))
  | _ =>
    switch Lex.asType(Dm.removeMember, data) {
    | Nullable.Value(data) => Some((#removed, data.member))
    | _ =>
      switch Lex.asType(Dm.memberJoin, data) {
      | Nullable.Value(data) => Some((#joined, data.member))
      | _ =>
        switch Lex.asType(Dm.memberLeave, data) {
        | Nullable.Value(data) => Some((#left, data.member))
        | _ => None
        }
      }
    }
  }

let memberMessage = (event: memberEvent, action, short) =>
  switch (event, action) {
  | (#added, Some(action)) =>
    short
      ? Lingui.msgTag`${Lingui.Text(action->displayName)} was added`
      : Lingui.msgTag`${Lingui.Text(action->displayName)} was added to the group`
  | (#added, None) =>
    short
      ? Lingui.msg({message: "Someone was added"})
      : Lingui.msg({message: "Someone was added to the group"})
  | (#removed, Some(action)) =>
    short
      ? Lingui.msgTag`${Lingui.Text(action->displayName)} was removed`
      : Lingui.msgTag`${Lingui.Text(action->displayName)} was removed from the group`
  | (#removed, None) =>
    short
      ? Lingui.msg({message: "Someone was removed"})
      : Lingui.msg({message: "Someone was removed from the group"})
  | (#joined, Some(action)) =>
    short
      ? Lingui.msgTag`${Lingui.Text(action->displayName)} joined`
      : Lingui.msgTag`${Lingui.Text(action->displayName)} joined the group`
  | (#joined, None) =>
    short
      ? Lingui.msg({message: "Someone joined"})
      : Lingui.msg({message: "Someone joined the group"})
  | (#left, Some(action)) =>
    short
      ? Lingui.msgTag`${Lingui.Text(action->displayName)} left`
      : Lingui.msgTag`${Lingui.Text(action->displayName)} left the group`
  | (#left, None) =>
    short ? Lingui.msg({message: "Someone left"}) : Lingui.msg({message: "Someone left the group"})
  }

let getSystemMessageInfo = (input, relatedProfiles, options) => {
  let opts = options->Option.getOr({short: false})
  switch memberEvent(input) {
  | Some((event, member)) =>
    let action = getProfileAction(member, relatedProfiles)
    Null.make({
      icon: switch event {
      | #added | #joined => SvgIconArrowBoxRight.\"ArrowBoxRight_Stroke2_Corner3_Rounded"
      | #removed | #left => SvgIconArrowBoxLeft.\"ArrowBoxLeft_Stroke2_Corner0_Rounded"
      },
      message: memberMessage(event, action, opts.short),
      ?action,
    })
  | None =>
    if Lex.isType(Dm.lockConvo, input) {
      Null.make({
        icon: SvgIconLock.\"Lock_Stroke2_Corner0_Rounded",
        message: Lingui.msg({message: "Chat locked"}),
      })
    } else if Lex.isType(Dm.unlockConvo, input) {
      Null.make({
        icon: SvgIconLock.\"Unlock_Stroke2_Corner2_Rounded",
        message: Lingui.msg({message: "Chat unlocked"}),
      })
    } else if Lex.isType(Dm.endConvo, input) {
      Null.make({
        icon: SvgIconLock.\"Lock_Stroke2_Corner0_Rounded",
        message: Lingui.msg({message: "Chat ended"}),
      })
    } else {
      switch Lex.asType(Dm.editGroup, input) {
      | Nullable.Value(data) =>
        Null.make({
          icon: SvgIconPencil.\"PencilLine_Stroke2_Corner0_Rounded",
          message: JsValue.isTruthy(data.newName) && !opts.short
            ? Lingui.msgTag`Chat title changed to ${Lingui.Text(data->newName)}`
            : Lingui.msg({message: "Chat title changed"}),
        })
      | _ =>
        let inviteLink = {kind: #inviteLink}
        let icon = SvgIconChainLink.\"ChainLink_Stroke2_Corner0_Rounded"
        if Lex.isType(Dm.createJoinLink, input) {
          Null.make({
            icon,
            message: Lingui.msg({message: "Invite link created"}),
            action: inviteLink,
          })
        } else if Lex.isType(Dm.editJoinLink, input) {
          Null.make({
            icon,
            message: Lingui.msg({message: "Invite link edited"}),
            action: inviteLink,
          })
        } else if Lex.isType(Dm.enableJoinLink, input) {
          Null.make({
            icon,
            message: Lingui.msg({message: "Invite link enabled"}),
            action: inviteLink,
          })
        } else if Lex.isType(Dm.disableJoinLink, input) {
          Null.make({
            icon: SvgIconChainLink.\"ChainLinkBroken_Stroke2_Corner0_Rounded",
            message: Lingui.msg({message: "Invite link disabled"}),
            action: inviteLink,
          })
        } else {
          Null.null
        }
      }
    }
  }
}
