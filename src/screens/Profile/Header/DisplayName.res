module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration

type props = {profile: Profile.view, moderation: Profile.decision}

let make = React.component(({profile, moderation}: props) => {
  let theme = RescriptUi.useTheme()
  let {gtMobile} = RescriptUi.useBreakpoints()
  let displayName = profile->Profile.displayName->Option.filter(Bindings.JsValue.isTruthy)
  let name = switch displayName {
  | Some(name) => name
  | None => Handles.sanitizeHandle(profile->Profile.handle, None, None)
  }
  <Bindings.NativeView>
    <RescriptUi.Text
      emoji=true
      testID="profileHeaderDisplayName"
      style={Style.Array([
        Style.Object(theme.atoms.text),
        gtMobile ? RescriptUi.text4xl : RescriptUi.text3xl,
        RescriptUi.selfStart,
        RescriptUi.fontBold,
        RescriptUi.leadingTight,
      ])}
    >
      {React.string(
        DisplayNames.sanitizeDisplayName(
          name,
          Nullable.make(moderation->Profile.ui("displayName")),
        ),
      )}
      <ProfileBadges
        profile size=#lg interactive=true inline=true style={Style.Array([RescriptUi.plXs])}
      />
      {React.string(" ")}
    </RescriptUi.Text>
  </Bindings.NativeView>
})

let \"ProfileHeaderDisplayName" = make
