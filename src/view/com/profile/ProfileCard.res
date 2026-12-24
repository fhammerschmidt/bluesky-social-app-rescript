module Style = Bindings.NativeStyle

type props = {
  profile: Bindings.ProfileModeration.view,
  noBorder?: bool,
  logContext?: [#ProfileCard | #StarterPackProfilesList],
  position?: float,
  contextProfileDid?: string,
  onPress?: RescriptUi.gestureEvent => unit,
}

let \"ProfileCardWithFollowBtn" = React.component((
  {profile, ?noBorder, ?logContext, ?position, ?contextProfileDid, ?onPress}: props,
) => {
  let t = RescriptUi.useTheme()
  let moderationOpts = PostUi.useModerationOpts()
  switch moderationOpts {
  | Nullable.Value(moderationOpts) =>
    <Bindings.NativeView
      style={Style.Array([
        RescriptUi.pyMd,
        RescriptUi.pxXl,
        noBorder->Option.getOr(false)
          ? Style.False
          : Style.Array([RescriptUi.borderT, Style.Object(t.atoms.border_contrast_low)]),
      ])}
    >
      <ProfileCardUi.Default
        profile
        moderationOpts
        logContext={logContext->Option.getOr(#ProfileCard)}
        position
        contextProfileDid
        onPress
      />
    </Bindings.NativeView>
  | _ => React.null
  }
})

let make = \"ProfileCardWithFollowBtn"
