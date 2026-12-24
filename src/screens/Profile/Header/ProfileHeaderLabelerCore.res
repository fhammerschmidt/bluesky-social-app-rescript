module Profile = Bindings.ProfileModeration
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui

type props = {
  profile: Profile.view,
  labeler: Profile.labeler,
  descriptionRT: Null.t<Bindings.RichText.t>,
  moderationOpts: Profile.options,
  hideBackButton?: bool,
  isPlaceholderProfile?: bool,
}

type buttonsProps = {profile: Profile.view}

let stringOr = (value, fallback) =>
  switch value {
  | Some(value) if Bindings.JsValue.isTruthy(value) => value
  | _ => fallback
  }

let useProfileLabelerCore = (
  {
    profile: unshadowed,
    labeler,
    descriptionRT,
    moderationOpts,
    ?hideBackButton,
    ?isPlaceholderProfile,
  }: props,
  buttons: React.component<buttonsProps>,
  toggleLiked: ProfileHeaderLabelerUi.toggleLiked,
) => {
  let profile = ProfileCardUi.useProfileShadow(unshadowed)
  let t = RescriptUi.useTheme()
  let ax = PostUi.useAnalytics()
  let l = Lingui.useLingui().translate
  let {?currentAccount, hasSession} = ProfileHeaderActionsUi.useSession()
  let haptics = ProfileHeaderActionsUi.useHaptics()
  let viewerDid =
    currentAccount->Nullable.fromOption->Nullable.toOption->Option.map(account => account.did)
  let isSelf = viewerDid === Some(profile->Profile.did)
  let moderation = React.useMemo2(
    () => Profile.moderate(profile, moderationOpts),
    (profile, moderationOpts),
  )
  let {mutateAsync: likeMod, isPending: isLikePending} = ProfileHeaderLabelerUi.useLikeMutation()
  let {
    mutateAsync: unlikeMod,
    isPending: isUnlikePending,
  } = ProfileHeaderLabelerUi.useUnlikeMutation()
  let initialLikeUri = switch labeler->Profile.labelerViewer {
  | Some(viewer) => stringOr(viewer->Profile.labelerLike, "")
  | None => ""
  }
  let (likeUri, setLikeUri) = Bindings.ReactState.useStringState(initialLikeUri)
  let (likeCount, setLikeCount) = Bindings.ReactState.useFloatUpdaterState(
    switch labeler->Profile.labelerLikeCount {
    | Nullable.Value(count) if Bindings.JsValue.isTruthy(count) => count
    | _ => 0.
    },
  )
  let onToggleLiked = React.useCallback7(
    () =>
      toggleLiked(ax, labeler, haptics, likeUri, unlikeMod, likeMod, setLikeCount, setLikeUri, l),
    (ax, labeler, haptics, likeUri, unlikeMod, likeMod, l),
  )
  let pointerEvents = ProfileHeaderActionsUi.isIos ? #auto : #"box-none"
  <ProfileHeaderShell
    profile
    moderation
    hideBackButton={hideBackButton->Option.getOr(false)}
    isPlaceholderProfile=?isPlaceholderProfile
  >
    <Bindings.NativeView
      style={Style.Array([RescriptUi.pxLg, RescriptUi.ptMd, RescriptUi.pbSm])} pointerEvents
    >
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.flexRow,
          RescriptUi.justifyEnd,
          RescriptUi.alignCenter,
          RescriptUi.gapXs,
          RescriptUi.pbLg,
        ])}
        pointerEvents
      >
        {React.jsx(buttons, {profile: profile})}
      </Bindings.NativeView>
      <Bindings.NativeView
        style={Style.Array([
          RescriptUi.flexCol,
          RescriptUi.gap2xs,
          RescriptUi.pt2xs,
          RescriptUi.pbMd,
        ])}
      >
        <DisplayName profile moderation />
        <Handle profile moderation />
      </Bindings.NativeView>
      {!Bindings.JsValue.isTruthy(isPlaceholderProfile)
        ? <Bindings.NativeView style={RescriptUi.gapMd}>
            {isSelf ? <ProfileHeaderMetrics profile /> : Bindings.ReactElements.falseNode}
            {switch descriptionRT {
            | Null.Value(value) if !(moderation->Profile.ui("profileView")->Profile.blur) =>
              <Bindings.NativeView pointerEvents=#auto>
                <ProfileHeaderActionsUi.Description
                  testID="profileHeaderDescription"
                  style={Style.Array([RescriptUi.textMd])}
                  numberOfLines=15
                  value
                  enableTags=true
                  authorHandle={profile->Profile.handle}
                  shouldProxyLinks=true
                />
              </Bindings.NativeView>
            | _ => Bindings.ReactElements.undefined
            }}
            {
              let hidden = Bindings.JsValue.isTruthy(
                moderation->Profile.ui("profileView")->Profile.blur,
              )
              let germButton = ProfileHeaderActionsUi.germButton(profile, viewerDid)
              <ProfileLinks profile hidden germButton=?germButton />
            }
            {!Moderation.isAppLabeler(Moderation.Did(profile->Profile.did))
              ? <Bindings.NativeView
                  style={Style.Array([
                    RescriptUi.flexRow,
                    RescriptUi.gapXs,
                    RescriptUi.alignCenter,
                  ])}
                >
                  <BadgeUi.SmallActionButton
                    testID="toggleLikeBtn"
                    size=#small
                    color=#secondary
                    shape=#round
                    label={l(Lingui.msgTag`Like this labeler`)}
                    disabled={!hasSession || isLikePending || isUnlikePending}
                    onPress=onToggleLiked
                  >
                    {Bindings.JsValue.isTruthy(likeUri)
                      ? React.jsx(
                          SvgIconHeart2.\"Heart2_Filled_Stroke2_Corner0_Rounded",
                          dict{
                            "fill": Bindings.JsValue.toUnknown(t.palette->RescriptUi.negative400),
                          },
                        )
                      : React.jsx(
                          SvgIconHeart2.\"Heart2_Stroke2_Corner0_Rounded",
                          dict{
                            "fill": Bindings.JsValue.toUnknown(
                              t.atoms.text_contrast_medium->RescriptUi.color,
                            ),
                          },
                        )}
                  </BadgeUi.SmallActionButton>
                  {typeof(likeCount) == #number
                    ? <ProfileHeaderLabelerUi.LikedByLink
                        to={{
                          screen: #ProfileLabelerLikedBy,
                          params: {
                            name: {
                              let creator = labeler->Profile.labelerCreator
                              let handle = creator->Profile.handle
                              Bindings.JsValue.isTruthy(handle) ? handle : creator->Profile.did
                            },
                          },
                        }}
                        size=#tiny
                        label={l(
                          Lingui.msgTag`Liked by ${Lingui.Text(
                            Lingui.pluralText(likeCount, {one: "# user", other: "# users"}),
                          )}`,
                        )}
                      >
                        {({hovered, focused, pressed}) =>
                          <RescriptUi.Text
                            style={Style.Array([
                              RescriptUi.fontSemiBold,
                              RescriptUi.textSm,
                              Style.Object(t.atoms.text_contrast_medium),
                              hovered || focused || pressed
                                ? Style.Object(t.atoms.text_contrast_high)
                                : Style.False,
                            ])}
                          >
                            {Lingui.trans(
                              Lingui.msgTag`Liked by ${Lingui.Text(
                                Lingui.pluralText(likeCount, {one: "# user", other: "# users"}),
                              )}`,
                            )}
                          </RescriptUi.Text>}
                      </ProfileHeaderLabelerUi.LikedByLink>
                    : Bindings.ReactElements.falseNode}
                </Bindings.NativeView>
              : Bindings.ReactElements.falseNode}
          </Bindings.NativeView>
        : Bindings.ReactElements.falseNode}
    </Bindings.NativeView>
  </ProfileHeaderShell>
}
