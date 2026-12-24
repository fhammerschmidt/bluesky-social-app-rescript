module Profile = Bindings.ProfileModeration
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

let avatarSize = 30.
let avatarSizeSmall = 20.
let avatarBorder = 1.

// Count includes blocked users; the actual returned followers do not.
// Preserve the original short-circuit null/undefined return at the JS API.
let shouldShowKnownFollowers = knownFollowers =>
  switch knownFollowers {
  | Nullable.Value(knownFollowers) =>
    Nullable.make(knownFollowers->Profile.followers->Array.length > 0)
  | Null => Nullable.null
  | Undefined => Nullable.undefined
  }

type props = {
  profile: Profile.view,
  moderationOpts: Profile.options,
  onLinkPress?: KnownFollowersUi.onLinkPress,
  minimal?: bool,
  showIfEmpty?: bool,
}

type innerProps = {
  profile: Profile.view,
  moderationOpts: Profile.options,
  cachedKnownFollowers: Profile.knownFollowers,
  onLinkPress: option<KnownFollowersUi.onLinkPress>,
  minimal: option<bool>,
  showIfEmpty: option<bool>,
}

type row = {
  did: string,
  avatar: Nullable.t<string>,
  associated: option<Profile.associated>,
  displayName: string,
  moderation: Profile.decision,
}

module EmptyFallback = {
  type props = {show: option<bool>}

  let make = React.component(({show}: props) => {
    let t = RescriptUi.useTheme()
    if !Bindings.JsValue.isTruthy(show) {
      React.null
    } else {
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textSm,
          RescriptUi.leadingSnug,
          Style.Object(t.atoms.text_contrast_medium),
        ])}
      >
        {Lingui.trans(Lingui.msgTag`Not followed by anyone you’re following`)}
      </RescriptUi.Text>
    }
  })
}

let displayName = row => row.displayName

let profileName = (profile, moderation) => {
  let name = switch profile->Profile.displayName {
  | Some(name) if Bindings.JsValue.isTruthy(name) => name
  | _ => profile->Profile.handle
  }
  DisplayNames.sanitizeDisplayName(name, Nullable.make(moderation->Profile.ui("displayName")))
}

module Inner = {
  let make = React.component((
    {profile, moderationOpts, cachedKnownFollowers, onLinkPress, minimal, showIfEmpty}: innerProps,
  ) => {
    let t = RescriptUi.useTheme()
    let l = Lingui.useLingui().translate
    let textStyle = Style.Array([
      RescriptUi.textSm,
      RescriptUi.leadingSnug,
      Style.Object(t.atoms.text_contrast_medium),
    ])
    let slice =
      cachedKnownFollowers
      ->Profile.followers
      ->Array.slice(~start=0, ~end=3)
      ->Array.map(profile => {
        let moderation = Profile.moderate(profile, moderationOpts)
        // The former private object spread was only used to read the original
        // profile fields and the separately sanitized display name.
        {
          did: profile->Profile.did,
          avatar: profile->Profile.avatar,
          associated: profile->Profile.associated,
          displayName: profileName(profile, moderation),
          moderation,
        }
      })
    let serverCount = cachedKnownFollowers->Profile.knownFollowersCount
    if slice->Array.length === 0 {
      <EmptyFallback show=showIfEmpty />
    } else {
      let small = Bindings.JsValue.isTruthy(minimal)
      let size = small ? avatarSizeSmall : avatarSize
      let nameComponent = row =>
        <RescriptUi.Text emoji=true key=row.did style=textStyle>{React.null}</RescriptUi.Text>
      <KnownFollowersUi.Link
        label={l(Lingui.msgTag`Press to view followers of this account that you also follow`)}
        onPress=onLinkPress
        to={KnownFollowersUi.makeProfileLink(profile, "known-followers")}
        style={Style.Array([
          RescriptUi.maxWFull,
          RescriptUi.flexRow,
          small ? RescriptUi.gapSm : RescriptUi.gapMd,
          RescriptUi.alignCenter,
          Style.Object(dict{"marginLeft": Bindings.JsValue.toUnknown(-.avatarBorder)}),
        ])}
      >
        {({hovered, pressed}) => <>
          <Bindings.NativeView
            style={Style.Array([
              RescriptUi.flexRow,
              Style.Object(dict{"height": Bindings.JsValue.toUnknown(size)}),
              pressed
                ? Style.Object(dict{"opacity": Bindings.JsValue.toUnknown(0.5)})
                : Style.False,
            ])}
          >
            {React.array(
              slice->Array.mapWithIndex(({did, avatar, associated, moderation}, i) =>
                <Bindings.NativeView
                  key=did
                  style={Style.Array([
                    RescriptUi.roundedFull,
                    Style.Object(
                      dict{
                        "borderWidth": Bindings.JsValue.toUnknown(avatarBorder),
                        "borderColor": Bindings.JsValue.toUnknown(
                          t.atoms.bg->RescriptUi.backgroundColor,
                        ),
                        "width": Bindings.JsValue.toUnknown(size +. avatarBorder *. 2.),
                        "height": Bindings.JsValue.toUnknown(size +. avatarBorder *. 2.),
                        "zIndex": Bindings.JsValue.toUnknown(avatarBorder -. Int.toFloat(i)),
                        "marginLeft": Bindings.JsValue.toUnknown(i > 0 ? -8 : 0),
                      },
                    ),
                  ])}
                >
                  <ProfileCardUi.UserAvatar
                    size
                    avatar
                    moderation={moderation->Profile.ui("avatar")}
                    kind={switch associated {
                    | Some(associated) if Bindings.JsValue.isTruthy(associated.labeler) => #labeler
                    | _ => #user
                    }}
                    noBorder=true
                  />
                </Bindings.NativeView>
              ),
            )}
          </Bindings.NativeView>
          <RescriptUi.Text
            style={Style.Array([
              RescriptUi.flexShrink,
              textStyle,
              hovered
                ? Style.Object(
                    dict{
                      "textDecorationLine": Bindings.JsValue.toUnknown("underline"),
                      "textDecorationColor": Bindings.JsValue.toUnknown(
                        t.atoms.text_contrast_medium->RescriptUi.color,
                      ),
                    },
                  )
                : Style.False,
              pressed
                ? Style.Object(dict{"opacity": Bindings.JsValue.toUnknown(0.5)})
                : Style.False,
            ])}
            numberOfLines=2.
          >
            {if slice->Array.length >= 2 {
              if serverCount > 2. {
                Lingui.transWithComponents(
                  Lingui.msg({
                    message: Lingui.macroTemplate`Followed by <0>${Lingui.Text(
                      displayName(slice->Array.getUnsafe(0)),
                    )}</0>, <1>${Lingui.Text(
                      displayName(slice->Array.getUnsafe(1)),
                    )}</1>, and ${Lingui.Text(
                      Lingui.pluralText(serverCount -. 2., {one: "# other", other: "# others"}),
                    )}`,
                  }),
                  dict{
                    "0": nameComponent(slice->Array.getUnsafe(0)),
                    "1": nameComponent(slice->Array.getUnsafe(1)),
                  },
                )
              } else {
                Lingui.transWithComponents(
                  Lingui.msg({
                    message: Lingui.macroTemplate`Followed by <0>${Lingui.Text(
                      displayName(slice->Array.getUnsafe(0)),
                    )}</0> and <1>${Lingui.Text(displayName(slice->Array.getUnsafe(1)))}</1>`,
                  }),
                  dict{
                    "0": nameComponent(slice->Array.getUnsafe(0)),
                    "1": nameComponent(slice->Array.getUnsafe(1)),
                  },
                )
              }
            } else if serverCount > 1. {
              Lingui.transWithComponents(
                Lingui.msg({
                  message: Lingui.macroTemplate`Followed by <0>${Lingui.Text(
                    displayName(slice->Array.getUnsafe(0)),
                  )}</0> and ${Lingui.Text(
                    Lingui.pluralText(serverCount -. 1., {one: "# other", other: "# others"}),
                  )}`,
                }),
                dict{"0": nameComponent(slice->Array.getUnsafe(0))},
              )
            } else {
              Lingui.transWithComponents(
                Lingui.msg({
                  message: Lingui.macroTemplate`Followed by <0>${Lingui.Text(
                    displayName(slice->Array.getUnsafe(0)),
                  )}</0>`,
                }),
                dict{"0": nameComponent(slice->Array.getUnsafe(0))},
              )
            }}
          </RescriptUi.Text>
        </>}
      </KnownFollowersUi.Link>
    }
  })
}

let make = React.component((
  {profile, moderationOpts, ?onLinkPress, ?minimal, ?showIfEmpty}: props,
) => {
  let cache: React.ref<Map.t<string, Profile.knownFollowers>> = React.useRef(Map.make())
  // Keep the first known-follower result per DID while this screen is mounted:
  // server revalidation does not guarantee consistent ordering.
  let did = profile->Profile.did
  switch profile->Profile.viewer {
  | Nullable.Value(viewer) =>
    switch viewer->Profile.knownFollowers {
    | Nullable.Value(followers) if !(cache.current->Map.has(did)) =>
      cache.current->Map.set(did, followers)->ignore
    | _ => ()
    }
  | _ => ()
  }
  switch cache.current->Map.get(did) {
  | Some(cachedKnownFollowers)
    if Bindings.JsValue.isTruthy(shouldShowKnownFollowers(Nullable.make(cachedKnownFollowers))) =>
    <Inner profile cachedKnownFollowers moderationOpts onLinkPress minimal showIfEmpty />
  | _ => <EmptyFallback show=showIfEmpty />
  }
})

let \"KnownFollowers" = make
