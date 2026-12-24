module Profile = Bindings.ProfileModeration
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type props = {profile: Profile.view}

let count = value =>
  switch value {
  | Nullable.Value(n) if Bindings.JsValue.isTruthy(n) => n
  | _ => 0.
  }

let make = React.component(({profile}: props) => {
  let theme = RescriptUi.useTheme()
  let {translate: l, i18n} = Lingui.useLingui()
  let following = TopicPickerUi.formatCount(i18n, count(profile->Profile.followsCount))
  let followers = TopicPickerUi.formatCount(i18n, count(profile->Profile.followersCount))
  // Retain original unnamed ICU interpolation keys by passing the actual
  // count expression, rather than a new named placeholder.
  let pluralizedFollowers = Lingui.pluralText(
    count(profile->Profile.followersCount),
    {one: "follower", other: "followers"},
  )
  let pluralizedFollowings = Lingui.pluralText(
    count(profile->Profile.followsCount),
    {one: "following", other: "following"},
  )
  <Bindings.NativeView
    style={Style.Array([
      RescriptUi.flexRow,
      RescriptUi.alignCenter,
      Style.Object(dict{"gap": Bindings.JsValue.toUnknown(10)}),
    ])}
    pointerEvents=#"box-none"
  >
    <RescriptUi.InlineLinkText
      testID="profileHeaderFollowersButton"
      style={Style.Array([RescriptUi.flexRow, Style.Object(theme.atoms.text)])}
      to={PostUi.makeProfileLink(profile, ["followers"])}
      label={Bindings.JsValue.toString(count(profile->Profile.followersCount)) ++
      " " ++
      pluralizedFollowers}
    >
      <RescriptUi.Text style={Style.Array([RescriptUi.fontSemiBold, RescriptUi.textMd])}>
        {React.string(followers)}
        {React.string(" ")}
      </RescriptUi.Text>
      <RescriptUi.Text
        style={Style.Array([Style.Object(theme.atoms.text_contrast_medium), RescriptUi.textMd])}
      >
        {React.string(pluralizedFollowers)}
      </RescriptUi.Text>
    </RescriptUi.InlineLinkText>
    <RescriptUi.InlineLinkText
      testID="profileHeaderFollowsButton"
      style={Style.Array([RescriptUi.flexRow, Style.Object(theme.atoms.text)])}
      to={PostUi.makeProfileLink(profile, ["follows"])}
      label={l(Lingui.msgTag`${Lingui.Number(count(profile->Profile.followsCount))} following`)}
    >
      <RescriptUi.Text style={Style.Array([RescriptUi.fontSemiBold, RescriptUi.textMd])}>
        {React.string(following)}
        {React.string(" ")}
      </RescriptUi.Text>
      <RescriptUi.Text
        style={Style.Array([Style.Object(theme.atoms.text_contrast_medium), RescriptUi.textMd])}
      >
        {React.string(pluralizedFollowings)}
      </RescriptUi.Text>
    </RescriptUi.InlineLinkText>
    <RescriptUi.Text
      style={Style.Array([
        RescriptUi.fontSemiBold,
        Style.Object(theme.atoms.text),
        RescriptUi.textMd,
      ])}
    >
      {React.string(TopicPickerUi.formatCount(i18n, count(profile->Profile.postsCount)))}
      {React.string(" ")}
      <RescriptUi.Text
        style={Style.Array([
          Style.Object(theme.atoms.text_contrast_medium),
          RescriptUi.fontNormal,
          RescriptUi.textMd,
        ])}
      >
        {React.string(
          Lingui.pluralText(count(profile->Profile.postsCount), {one: "post", other: "posts"}),
        )}
      </RescriptUi.Text>
    </RescriptUi.Text>
  </Bindings.NativeView>
})

let \"ProfileHeaderMetrics" = make
