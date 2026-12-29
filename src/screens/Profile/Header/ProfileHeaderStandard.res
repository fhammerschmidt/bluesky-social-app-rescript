module Toast = RescriptUi.Toast

type log<'value> = {message: 'value}
@module("#/logger") @scope("logger") external logError: (string, log<'value>) => unit = "error"

let isAbortError = e =>
  switch e {
  | JsPromise.Null | Undefined => false
  | _ => JsPromise.rawName(e)->Nullable.toOption === Some("AbortError")
  }

let unblockProfileAccount = (queueUnblock, translate) =>
  NativeControl.createAwaitGuard(
    _ => queueUnblock(),
    () =>
      Toast.showDefault(
        React.string(translate(Lingui.msg({message: "Account unblocked", context: "toast"}))),
      ),
    e =>
      if !isAbortError(e) {
        logError("Failed to unblock account", {message: e})
        Toast.showText(
          translate(Lingui.msgTag`There was an issue! ${Lingui.Text(JsPromise.rawToString(e))}`),
          {kind: #error},
        )
      },
  )()

let followProfileAccount = (queueFollow, displayNameOrHandle, moderation, onFollow, translate) =>
  NativeControl.createAwaitGuard(
    _ => queueFollow(),
    () => {
      onFollow->Option.forEach(callback => callback())
      Toast.showDefault(
        React.string(
          translate(
            Lingui.msgTag`Following ${Lingui.Text(
              DisplayNames.sanitizeDisplayName(
                displayNameOrHandle,
                Nullable.make(ProfileModeration.ui(moderation, "displayName")),
              ),
            )}`,
          ),
        ),
      )
    },
    e =>
      if !isAbortError(e) {
        logError("Failed to follow", {message: JsValue.toString(e)})
        Toast.showText(
          translate(Lingui.msgTag`There was an issue! ${Lingui.Text(JsPromise.rawToString(e))}`),
          {kind: #error},
        )
      },
  )()

let unfollowProfileAccount = (
  queueUnfollow,
  displayNameOrHandle,
  moderation,
  onUnfollow,
  translate,
) =>
  NativeControl.createAwaitGuard(
    _ => queueUnfollow(),
    () => {
      onUnfollow->Option.forEach(callback => callback())
      Toast.showText(
        translate(
          Lingui.msgTag`No longer following ${Lingui.Text(
            DisplayNames.sanitizeDisplayName(
              displayNameOrHandle,
              Nullable.make(ProfileModeration.ui(moderation, "displayName")),
            ),
          )}`,
        ),
        {kind: #default},
      )
    },
    e =>
      if !isAbortError(e) {
        logError("Failed to unfollow", {message: JsValue.toString(e)})
        Toast.showText(
          translate(Lingui.msgTag`There was an issue! ${Lingui.Text(JsPromise.rawToString(e))}`),
          {kind: #error},
        )
      },
  )()

let actions: ProfileHeaderStandardButtons.actions = {
  follow: followProfileAccount,
  unfollow: unfollowProfileAccount,
  unblock: unblockProfileAccount,
}

module Buttons = {
  @react.componentWithProps
  let make = (props: ProfileHeaderStandardButtons.props) =>
    ProfileHeaderStandardButtons.useHeaderStandardButtonsCore(props, actions)
}

@react.componentWithProps
let make = (props: ProfileHeaderStandardCore.props) =>
  ProfileHeaderStandardCore.useProfileHeaderCore(props, Buttons.make, unblockProfileAccount)

let make = React.memo(make)
let \"ProfileHeaderStandard" = make
let \"HeaderStandardButtons" = Buttons.make
