let \"InviteFriendsDialog" = React.component(({control, ?onClose}: InviteFriendsUi.controlProps) =>
  <InviteFriendsUi.DialogOuter control onClose nativeOptions={{preventExpansion: true}}>
    <InviteFriendsDialogInner control />
  </InviteFriendsUi.DialogOuter>
)

let make = \"InviteFriendsDialog"
