let useInviteThemeKey = () => {
  let (stored, setThemeKey) = InviteFriendsUi.useThemeStorage(
    InviteFriendsUi.device,
    ["inviteFriendsThemeKey"],
  )
  let themeKey = switch stored {
  | Nullable.Value(stored)
    if Bindings.JsValue.isTruthy(stored) &&
    Bindings.JsObject.hasProperty(Themes.\"INVITE_THEMES", stored :> string) => stored
  | _ => #day
  }
  (themeKey, setThemeKey)
}
