module DialogInner = {
  type props = {control: BadgeUi.dialogControl}

  @module("./InviteFriendsDialogInner")
  external make: React.component<props> = "InviteFriendsDialogInner"
}

let \"InviteFriendsDialog" = React.component(({control, ?onClose}: InviteFriendsUi.controlProps) =>
  <InviteFriendsUi.DialogOuter control onClose nativeOptions={{preventExpansion: true}}>
    <DialogInner control />
  </InviteFriendsUi.DialogOuter>
)

let make = \"InviteFriendsDialog"
