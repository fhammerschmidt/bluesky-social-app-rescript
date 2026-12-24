module Profile = Bindings.ProfileModeration
module Style = Bindings.NativeStyle
module Lingui = Bindings.Lingui
module Animated = Bindings.Reanimated
module Navigation = Bindings.ReactNavigation

@module("#/env") external isIos: bool = "IS_IOS"

let labeler = profile =>
  switch profile->Profile.associated {
  | Some(associated) => associated.labeler
  | None => Nullable.undefined
  }

let labelerStyle = profile =>
  switch labeler(profile) {
  | Nullable.Value(true) => RescriptUi.roundedMd
  | Value(false) => Style.False
  | Null => Style.Null
  | Undefined => Style.Undefined
  }

type props = {
  profile: Profile.view,
  moderation: Profile.decision,
  hideBackButton?: bool,
  isPlaceholderProfile?: bool,
  children?: React.element,
}

let \"ProfileHeaderShell" = React.component((
  {?children, profile, moderation, ?hideBackButton, ?isPlaceholderProfile}: props,
) => {
  let hideBackButton = hideBackButton->Option.getOr(false)
  let theme = RescriptUi.useTheme()
  let {gtMobile} = RescriptUi.useBreakpoints()
  let ax = PostUi.useAnalytics()
  let {?currentAccount} = BadgeUi.useSession()
  let l = Lingui.useLingui().translate
  let {openLightbox} = ProfileHeaderShellUi.useLightboxControls()
  let navigation = Navigation.useNavigation()
  let {top: topInset} = Bindings.NativeSafeArea.useInsets()
  let haptics = ProfileHeaderShellUi.useHaptics()
  let liveStatusControl = BadgeUi.useDialogControl()
  let aviRef = Animated.useViewAnimatedRef()
  let bannerRef = Animated.useViewAnimatedRef()

  let onPressBack = React.useCallback1(() =>
    if navigation->Navigation.canGoBack {
      navigation->Navigation.goBack
    } else {
      navigation->Navigation.dispatch(
        ProfileHeaderShellUi.getHomeNavigationAction(navigation->Navigation.getState, #navigate),
      )
    }
  , [navigation])
  let openImage = React.useCallback1((uri, thumbRef, kind: ProfileHeaderShellUi.imageKind) =>
    openLightbox({
      images: [
        {
          uri,
          thumbUri: uri,
          thumbRect: Null.null,
          thumbRef,
          dimensions: kind == #image
            ? {width: 3000., height: 1000.}
            : {height: 1000., width: 1000.},
          thumbDimensions: Null.null,
          kind,
        },
      ],
      index: 0,
    })
  , [openLightbox])

  let isMe = React.useMemo2(
    () =>
      Some(profile->Profile.did) ===
        currentAccount->Nullable.fromOption->Nullable.toOption->Option.map(account => account.did),
    (currentAccount, profile),
  )
  let live = LiveNowState.useActorStatus(Nullable.make(profile))
  let isActive = live->LiveStatusTypes.isActive
  React.useEffect3(() => {
    if isActive {
      ax->PostUi.metric(
        "live:view:profile",
        dict{"subject": Bindings.JsValue.toUnknown(profile->Profile.did)},
      )
    }
    None
  }, (ax, isActive, profile->Profile.did))
  let onPressAvi = Bindings.ReactState.useCallback8(() => {
    if live->LiveStatusTypes.isActive {
      haptics.tap()
      ax->PostUi.metric(
        "live:card:open",
        dict{
          "subject": Bindings.JsValue.toUnknown(profile->Profile.did),
          "from": Bindings.JsValue.toUnknown("profile"),
        },
      )
      liveStatusControl->BadgeUi.openDialog
    } else {
      let modui = moderation->Profile.ui("avatar")
      let avatar = profile->Profile.avatar
      let kind: ProfileHeaderShellUi.imageKind = Bindings.JsValue.isTruthy(labeler(profile))
        ? #"rect-avi"
        : #"circle-avi"
      switch avatar {
      | Nullable.Value(avatar)
        if Bindings.JsValue.isTruthy(avatar) &&
        !(modui->Profile.blur && modui->Profile.noOverride) =>
        openImage(avatar, aviRef, kind)
      | _ => ()
      }
    }
  }, (ax, profile, moderation, openImage, aviRef, liveStatusControl, live, haptics))
  let onPressBanner = React.useCallback4(() => {
    let modui = moderation->Profile.ui("banner")
    switch profile->Profile.banner {
    | Nullable.Value(banner)
      if Bindings.JsValue.isTruthy(banner) && !(modui->Profile.blur && modui->Profile.noOverride) =>
      openImage(banner, bannerRef, #image)
    | _ => ()
    }
  }, (profile->Profile.banner, moderation, openImage, bannerRef))

  <Bindings.NativeView
    style={Style.Object(theme.atoms.bg)} pointerEvents={isIos ? #auto : #"box-none"}
  >
    <Bindings.NativeView
      pointerEvents={isIos ? #auto : #"box-none"}
      style={Style.Array([
        RescriptUi.relative,
        Style.Object(
          dict{"height": Bindings.JsValue.toUnknown(ProfileHeaderLayout.\"PROFILE_BANNER_HEIGHT")},
        ),
      ])}
    >
      {!gtMobile ? React.jsx(StatusBarShadow.make, dict{}) : Bindings.ReactElements.falseNode}
      <GrowableBanner
        testID={Bindings.JsValue.isTruthy(profile->Profile.banner)
          ? "userBannerImage"
          : "userBannerFallback"}
        label={Bindings.JsValue.isTruthy(profile->Profile.banner)
          ? l(Lingui.msgTag`View profile banner`)
          : l(Lingui.msgTag`Profile banner placeholder`)}
        onPress=?{Bindings.JsValue.isTruthy(isPlaceholderProfile) ? None : Some(onPressBanner)}
        bannerRef
        backButton={!hideBackButton
          ? <ProfileHeaderShellUi.BackButton
              testID="profileHeaderBackBtn"
              onPress=onPressBack
              hitSlop=ProfileHeaderShellUi.backHitslop
              label={l(Lingui.msgTag`Back`)}
              style={Style.Array([
                RescriptUi.absolute,
                RescriptUi.pointer,
                Style.Object(
                  dict{
                    "top": Bindings.JsValue.toUnknown(
                      RescriptUi.platformNumber({web: 10., default_: topInset}),
                    ),
                    "left": Bindings.JsValue.toUnknown(
                      RescriptUi.platformNumber({web: 18., default_: 12.}),
                    ),
                  },
                ),
              ])}
            >
              {({hovered}) =>
                <Bindings.NativeView
                  style={Style.Array([
                    RescriptUi.alignCenter,
                    RescriptUi.justifyCenter,
                    RescriptUi.roundedFull,
                    Style.Object(
                      dict{
                        "width": Bindings.JsValue.toUnknown(31),
                        "height": Bindings.JsValue.toUnknown(31),
                        "backgroundColor": Bindings.JsValue.toUnknown(
                          RescriptUi.alpha("#000", 0.5),
                        ),
                      },
                    ),
                    hovered
                      ? Style.Object(
                          dict{
                            "backgroundColor": Bindings.JsValue.toUnknown(
                              RescriptUi.alpha("#000", 0.75),
                            ),
                          },
                        )
                      : Style.False,
                  ])}
                >
                  {React.jsx(
                    SvgIconArrow.\"ArrowLeft_Stroke2_Corner0_Rounded",
                    dict{
                      "size": Bindings.JsValue.toUnknown("lg"),
                      "fill": Bindings.JsValue.toUnknown("white"),
                    },
                  )}
                </Bindings.NativeView>}
            </ProfileHeaderShellUi.BackButton>
          : Bindings.ReactElements.falseNode}
      >
        {Bindings.JsValue.isTruthy(isPlaceholderProfile)
          ? <LoadingPlaceholder
              width={Text("100%")}
              height={Text("100%")}
              style={Style.Object(dict{"borderRadius": Bindings.JsValue.toUnknown(0)})}
            />
          : <ProfileHeaderShellUi.UserBanner
              kind={Bindings.JsValue.isTruthy(labeler(profile)) ? #labeler : #default}
              banner={profile->Profile.banner}
              moderation={moderation->Profile.ui("banner")}
            />}
      </GrowableBanner>
    </Bindings.NativeView>
    {children->Option.getOr(Bindings.ReactElements.undefined)}
    {Bindings.JsValue.isTruthy(isPlaceholderProfile)
      ? Bindings.ReactElements.falseNode
      : {
          let style = Style.Array([
            RescriptUi.pxLg,
            RescriptUi.ptXs,
            RescriptUi.pbSm,
            isIos
              ? RescriptUi.pointerEventsAuto
              : Style.Object(dict{"pointerEvents": Bindings.JsValue.toUnknown("box-none")}),
          ])
          isMe
            ? <ProfileHeaderShellUi.LabelsOnMe labels={profile->Profile.labels} style />
            : <ProfileHeaderShellUi.HeaderAlerts moderation profile style />
        }}
    <GrowableAvatar
      style={Style.Array([
        RescriptUi.absolute,
        Style.Object(
          dict{"top": Bindings.JsValue.toUnknown(104), "left": Bindings.JsValue.toUnknown(10)},
        ),
      ])}
    >
      <Bindings.NativePressable.ImageAction
        testID="profileHeaderAviButton"
        onPress=onPressAvi
        accessibilityRole=#image
        accessibilityLabel={l(Lingui.msgTag`View ${Lingui.Text(profile->Profile.handle)}'s avatar`)}
        accessibilityHint=""
      >
        <Bindings.NativeView
          style={Style.Array([
            Style.Object(theme.atoms.bg),
            RescriptUi.roundedFull,
            Style.Object(
              dict{
                "width": Bindings.JsValue.toUnknown(94),
                "height": Bindings.JsValue.toUnknown(94),
                "borderWidth": Bindings.JsValue.toUnknown(isActive ? 3 : 2),
                "borderColor": Bindings.JsValue.toUnknown(
                  isActive
                    ? theme.palette->RescriptUi.negative500
                    : theme.atoms.bg->RescriptUi.backgroundColor,
                ),
              },
            ),
            labelerStyle(profile),
          ])}
        >
          <Animated.BareRefView ref=aviRef collapsable=false>
            <ProfileHeaderShellUi.UserAvatar
              kind={Bindings.JsValue.isTruthy(labeler(profile)) ? #labeler : #user}
              size={isActive ? 88. : 90.}
              avatar={profile->Profile.avatar}
              moderation={moderation->Profile.ui("avatar")}
              noBorder=true
            />
            {isActive ? <LiveIndicator size=#large /> : Bindings.ReactElements.falseNode}
          </Animated.BareRefView>
        </Bindings.NativeView>
      </Bindings.NativePressable.ImageAction>
    </GrowableAvatar>
    {switch live->LiveStatusTypes.asActive {
    | Some(active) =>
      let embed = active->LiveStatusTypes.activeEmbed
      isMe
        ? <EditLiveDialog control=liveStatusControl status=live embed />
        : <LiveStatusDialog control=liveStatusControl status=live embed profile />
    | None => Bindings.ReactElements.falseNode
    }}
  </Bindings.NativeView>
})

let \"ProfileHeaderShell" = React.memo(\"ProfileHeaderShell")
let make = \"ProfileHeaderShell"
