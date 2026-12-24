module Lingui = Bindings.Lingui

type props = {
  profile: Bindings.ProfileModeration.view,
  control: BadgeUi.dialogControl,
  onUpdate?: unit => unit,
}

module Outer = {
  type nativeOptions = {preventDismiss: bool, fullHeight: bool}
  type webOptions = {onBackgroundPress: unit => unit}

  type props = {
    control: BadgeUi.dialogControl,
    nativeOptions: nativeOptions,
    webOptions: webOptions,
    testID: string,
    children: React.element,
  }

  @module("#/components/Dialog") external make: React.component<props> = "Outer"
}

module NativeInner = {
  type props = {
    profile: Bindings.ProfileModeration.view,
    onUpdate: option<unit => unit>,
    setDirty: bool => unit,
    onPressCancel: unit => unit,
  }

  @module("./EditProfileDialogNative") external make: React.component<props> = "DialogInner"
}

let \"EditProfileDialog" = React.component(({profile, control, ?onUpdate}: props) => {
  let l = Lingui.useLingui().translate
  let cancelControl = BadgeUi.useDialogControl()
  let (dirty, setDirty) = Bindings.ReactState.useBoolState(false)
  let onPressCancel = React.useCallback3(() =>
    if dirty {
      cancelControl->BadgeUi.openDialog
    } else {
      control->BadgeUi.close
    }
  , (dirty, control, cancelControl))
  let onBackgroundPress = React.useCallback3(() =>
    if dirty {
      cancelControl->BadgeUi.openDialog
    } else {
      control->BadgeUi.close
    }
  , (dirty, control, cancelControl))
  <Outer
    control
    nativeOptions={{preventDismiss: dirty, fullHeight: true}}
    webOptions={{Outer.onBackgroundPress: onBackgroundPress}}
    testID="editProfileModal"
  >
    <NativeInner profile onUpdate setDirty onPressCancel />
    <DraftUi.Prompt.Basic
      control=cancelControl
      title={l(Lingui.msgTag`Discard changes?`)}
      description={l(Lingui.msgTag`Are you sure you want to discard your changes?`)}
      onConfirm={() => control->BadgeUi.close}
      confirmButtonCta={l(Lingui.msgTag`Discard`)}
      confirmButtonColor=#negative
    />
  </Outer>
})

let make = \"EditProfileDialog"
