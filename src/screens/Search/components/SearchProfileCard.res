module U = SearchResultsUi
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module Profile = Bindings.ProfileModeration
module View = Bindings.NativeView
module Lingui = Bindings.Lingui

type props = {profile: Profile.view, moderationOpts: Profile.options, onPress: option<unit => unit>}

let \"SearchProfileCard" = React.component((props: props) => {
  let {profile, moderationOpts, onPress: onPressInner} = props
  let t = Ui.useTheme()
  let {translate: l} = Lingui.useLingui()
  let qc = Bindings.ReactQuery.useQueryClient()
  let onPress = React.useCallback3(() => {
    U.cacheProfile(qc, profile)
    onPressInner->Option.forEach(f => f())
  }, (qc, profile, onPressInner))
  <U.ProfileLink
    testID={"searchAutoCompleteResult-" ++ Profile.handle(profile)}
    to={ConvoHeaderUi.makeProfileLink(profile)}
    label={l(Lingui.msgTag`View ${Lingui.Text(Profile.handle(profile))}'s profile`)}
    onPress
  >
    {state =>
      <View
        style={Style.Array([
          Ui.flex1,
          Ui.pxMd,
          Ui.pySm,
          state.hovered || state.pressed ? Style.Object(t.atoms.bg_contrast_25) : Style.False,
        ])}
      >
        <U.Outer>
          <U.Header>
            <U.Avatar profile moderationOpts />
            <U.NameAndHandle profile moderationOpts />
          </U.Header>
        </U.Outer>
      </View>}
  </U.ProfileLink>
})
