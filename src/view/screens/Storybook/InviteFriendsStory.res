@react.component
let make = () => {
  let control = Dialog.useDialogControl()
  <>
    <Button
      color=#primary
      size=#large
      onPress={_ => DialogTypes.openControl(control)}
      label="Open invite friends sheet (APP-2142)"
    >
      <Button.Text>{React.string("Open invite friends sheet (APP-2142)")}</Button.Text>
    </Button>
    <InviteFriendsDialog control />
  </>
}

let default = make
