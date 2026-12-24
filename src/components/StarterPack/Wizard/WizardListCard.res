module Style = Bindings.NativeStyle
module Ui = RescriptUi
module Lingui = Bindings.Lingui
module View = Bindings.NativeView
module Profile = Bindings.ProfileModeration
type btnType = [#checkbox | #remove]

type cardProps = {
  @as("type") kind: [#user | #algo],
  btnType: btnType,
  displayName: string,
  subtitle: string,
  onPress: unit => unit,
  avatar: Nullable.t<string>,
  included: bool,
  disabled: bool,
  subjectOptedOut?: bool,
  moderationUi: Profile.ui,
}

module Card = {
  let make = React.component((
    {
      kind,
      btnType,
      displayName,
      subtitle,
      onPress,
      avatar,
      included,
      disabled,
      ?subjectOptedOut,
      moderationUi,
    }: cardProps,
  ) => {
    let t = Ui.useTheme()
    let l = Lingui.useLingui().translate
    <StarterPackWizardUi.ToggleItem
      name={kind === #user ? l(Lingui.msgTag`Person toggle`) : l(Lingui.msgTag`Feed toggle`)}
      label={included
        ? l(Lingui.msgTag`Remove ${Lingui.Text(displayName)} from Starter Pack`)
        : l(Lingui.msgTag`Add ${Lingui.Text(displayName)} to Starter Pack`)}
      value=included
      disabled={btnType === #remove || disabled}
      onChange=onPress
      style={Style.Array([
        Ui.flexRow,
        Ui.alignCenter,
        Ui.pxLg,
        Ui.pyMd,
        Ui.gapMd,
        Ui.borderB,
        Style.Object(t.atoms.border_contrast_low),
      ])}
    >
      <StarterPackWizardUi.CardAvatar size=45.0 avatar moderation=moderationUi kind />
      <View style={Style.Array([Ui.flex1, Ui.gap2xs])}>
        <Ui.Text
          emoji=true
          style={Style.Array([Ui.flex1, Ui.fontSemiBold, Ui.textMd, Ui.leadingTight, Ui.selfStart])}
          numberOfLines=1.
        >
          {React.string(displayName)}
        </Ui.Text>
        <Ui.Text
          style={Style.Array([
            Ui.flex1,
            Ui.leadingTight,
            Style.Object(t.atoms.text_contrast_medium),
          ])}
          numberOfLines=1.
        >
          {React.string(subtitle)}
        </Ui.Text>
        {subjectOptedOut->Option.getOr(false)
          ? <Ui.Text style={Style.Array([Ui.textSm, Style.Object(t.atoms.text_contrast_medium)])}>
              {Lingui.trans(Lingui.msgTag`Opted out`)}
            </Ui.Text>
          : React.null}
      </View>
      {if btnType === #checkbox {
        <SettingsScreenUi.Toggle.Checkbox />
      } else if !disabled {
        <ProfileStarterPacksUi.Button
          label={l(Lingui.msgTag`Remove`)}
          variant=#solid
          color=#secondary
          size=#small
          style={Style.Array([
            Ui.selfCenter,
            Style.Object(dict{"marginLeft": Bindings.JsValue.toUnknown("auto")}),
          ])}
          onPress
        >
          <BadgeUi.ButtonText>{Lingui.trans(Lingui.msgTag`Remove`)}</BadgeUi.ButtonText>
        </ProfileStarterPacksUi.Button>
      } else {
        React.null
      }}
    </StarterPackWizardUi.ToggleItem>
  })
}

type profileProps = {
  btnType: btnType,
  state: StarterPackWizardState.state,
  dispatch: StarterPackWizardState.action => unit,
  profile: Profile.view,
  moderationOpts: Profile.options,
  subjectOptedOut?: bool,
}

let \"WizardProfileCard" = React.component((
  {btnType, state, dispatch, profile, moderationOpts, ?subjectOptedOut}: profileProps,
) => {
  let ax = PostUi.useAnalytics()
  let {currentAccount} = ListQueryContext.useSession()
  let targetProfileDid = switch state.targetDid {
  | Some(did) if Bindings.JsValue.isTruthy(did) => Some(did)
  | _ => currentAccount->Nullable.toOption->Option.map(account => account.did)
  }
  let isTarget = Some(Profile.did(profile)) === targetProfileDid
  let included =
    isTarget || state.profiles->Array.some(p => Profile.did(p) === Profile.did(profile))
  let subjectOptedOut = subjectOptedOut->Option.getOr(false)
  let disabled =
    subjectOptedOut ||
    isTarget ||
    (!included && state.profiles->Array.length->Int.toFloat >= state.profileLimit)
  let moderationUi = Profile.moderate(profile, moderationOpts)->Profile.ui("avatar")
  let displayName = switch Profile.displayName(profile) {
  | Some(name) if Bindings.JsValue.isTruthy(name) =>
    DisplayNames.sanitizeDisplayName(name, Nullable.undefined)
  | _ => `@${Handles.sanitizeHandle(Profile.handle(profile), None, None)}`
  }
  let onPress = () => {
    if !disabled {
      Bindings.NativeApi.Keyboard.dismiss()
      if Some(Profile.did(profile)) !== targetProfileDid {
        if !included {
          PostUi.metric(ax, "starterPack:addUser", dict{})
          dispatch(AddProfile({profile: profile}))
        } else {
          PostUi.metric(ax, "starterPack:removeUser", dict{})
          dispatch(RemoveProfile({profileDid: Profile.did(profile)}))
        }
      }
    }
  }
  <Card
    kind=#user
    btnType
    displayName
    subtitle={`@${Handles.sanitizeHandle(Profile.handle(profile), None, None)}`}
    onPress
    avatar={Profile.avatar(profile)}
    included
    disabled
    subjectOptedOut
    moderationUi
  />
})

module ProfileCard = {
  let make = \"WizardProfileCard"
}

type feedProps = {
  btnType: btnType,
  generator: RescriptAtproto.FeedView.t,
  state: StarterPackWizardState.state,
  dispatch: StarterPackWizardState.action => unit,
  moderationOpts: Profile.options,
}

@module("#/lib/constants") external discoverFeedUri: string = "DISCOVER_FEED_URI"

let \"WizardFeedCard" = React.component((
  {btnType, generator, state, dispatch, moderationOpts}: feedProps,
) => {
  let isDiscover = RescriptAtproto.FeedView.uri(generator) === discoverFeedUri
  let included =
    isDiscover ||
    state.feeds->Array.some(feed =>
      RescriptAtproto.FeedView.uri(feed) === RescriptAtproto.FeedView.uri(generator)
    )
  let disabled = isDiscover || (!included && state.feeds->Array.length >= 3)
  let moderationUi =
    Profile.moderateFeedGenerator(generator, Nullable.make(moderationOpts))->Profile.ui("avatar")
  let onPress = () => {
    if !disabled {
      Bindings.NativeApi.Keyboard.dismiss()
      if included {
        dispatch(RemoveFeed({feedUri: RescriptAtproto.FeedView.uri(generator)}))
      } else {
        dispatch(AddFeed({feed: generator}))
      }
    }
  }
  <Card
    kind=#algo
    btnType
    displayName={DisplayNames.sanitizeDisplayName(
      RescriptAtproto.FeedView.displayName(generator),
      Nullable.undefined,
    )}
    subtitle={`Feed by @${Handles.sanitizeHandle(
        generator->RescriptAtproto.FeedView.creator->RescriptAtproto.FeedView.creatorHandle,
        None,
        None,
      )}`}
    onPress
    avatar={RescriptAtproto.FeedView.avatar(generator)}
    included
    disabled
    moderationUi
  />
})

module FeedCard = {
  let make = \"WizardFeedCard"
}
