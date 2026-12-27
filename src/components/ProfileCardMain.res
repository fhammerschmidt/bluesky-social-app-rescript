module Style = NativeStyle

type profile = ProfileModeration.view
type moderationOpts = ProfileModeration.options
type cardLogContext = [#ProfileCard | #StarterPackProfilesList]

type followLogContext = [
  | #RecommendedFollowsItem
  | #PostThreadItem
  | #ProfileCard
  | #ProfileHeader
  | #ProfileHeaderSuggestedFollows
  | #ProfileMenu
  | #ProfileHoverCard
  | #AvatarButton
  | #StarterPackProfilesList
  | #FeedInterstitial
  | #PostOnboardingFindFollows
  | #ImmersiveVideo
  | #ExploreSuggestedAccounts
  | #OnboardingSuggestedAccounts
  | #FindContacts
  | #GroupChat
  | #NotificationExpandedProfileCard
  | #NotificationFollowRow
  | #NotificationFollowersTabRow
  | #NotificationContactMatchRow
]

@module("#/lib/strings/constants") external nonBreakingSpace: string = "NON_BREAKING_SPACE"

let fallbackName = profile =>
  switch ProfileModeration.displayName(profile) {
  | Some(name) if JsValue.isTruthy(name) => name
  | _ => ProfileModeration.handle(profile)
  }

let nameForDisplay = (profile, moderation) => {
  let name = switch ProfileModeration.displayName(profile) {
  | Some(name) if JsValue.isTruthy(name) => name
  | _ => Handles.sanitizeHandle(ProfileModeration.handle(profile), None, None)
  }
  DisplayNames.sanitizeDisplayName(
    name,
    Nullable.Value(ProfileModeration.ui(moderation, "displayName")),
  )
}

let blocked = viewer =>
  JsValue.isTruthy(ProfileModeration.blockedBy(viewer)) ||
  JsValue.isTruthy(ProfileModeration.blocking(viewer)) ||
  JsValue.isTruthy(ProfileModeration.blockingByList(viewer))

module OuterView = {
  type props = {children: React.element}

  @react.componentWithProps
  let make = ({children}: props) =>
    <NativeView.Styled style={Style.Array([RescriptUi.wFull, RescriptUi.flex1, RescriptUi.gapXs])}>
      {children}
    </NativeView.Styled>
}

let \"Outer" = OuterView.make

module HeaderView = {
  type props = {children: React.element}

  @react.componentWithProps
  let make = ({children}: props) =>
    <NativeView.Styled
      style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapSm])}
    >
      {children}
    </NativeView.Styled>
}

let \"Header" = HeaderView.make

type routeIdentity = {did: string, handle: string}

@module("#/lib/routes/links")
external makeProfileIdentityLink: routeIdentity => string = "makeProfileLink"

let linkName = profile =>
  switch ProfileModeration.displayName(profile) {
  | Some(name) if JsValue.isTruthy(name) => name
  | _ => Handles.sanitizeHandle(ProfileModeration.handle(profile), None, None)
  }

module LinkView = {
  // The actual LinkProps rest can contain extra enumerable and Symbol fields,
  // and children may be a render function. Retain the open foreign shape.
  type props = {
    profile: profile,
    children: ReactElements.RenderChild.t<RescriptUi.interaction>,
    ref?: ReactRef.callback<unknown>,
    tabIndex?: int,
    onFocus?: unit => unit,
    style?: Style.t,
    testID?: string,
    onPress?: RescriptUi.gestureEvent => unit,
  }

  @react.componentWithProps
  let make = (props: props) => {
    let {profile, children, ?style} = props
    let rest = FormControlProps.omit(props, ["profile", "children", "style"])
    let {translate} = Lingui.useLingui()
    let profileURL = makeProfileIdentityLink({
      did: ProfileModeration.did(profile),
      handle: ProfileModeration.handle(profile),
    })
    let handle = ProfileModeration.handle(profile)
    let initial = dict{
      "testID": JsValue.toUnknown(`profileCard-${handle}-link`),
      "label": JsValue.toUnknown(
        translate(Lingui.msgTag`View ${Lingui.Text(linkName(profile))}’s profile`),
      ),
      "to": JsValue.toUnknown(profileURL),
      "style": JsValue.toUnknown(
        Style.Array([RescriptUi.flexCol, style->Option.getOr(Style.Undefined)]),
      ),
    }
    React.jsx(
      RescriptUi.rawLink,
      FormControlProps.merge(initial, rest, dict{"children": JsValue.toUnknown(children)}),
    )
  }
}

let \"Link" = LinkView.make

module PreviewableAvatar = {
  type props = {
    size: float,
    profile: profile,
    moderation: ProfileModeration.ui,
    onBeforePress?: unit => unit,
    disableLink?: bool,
    live: bool,
  }

  @module("#/view/com/util/UserAvatar")
  external make: React.component<props> = "PreviewableUserAvatar"
}

module AvatarView = {
  type props = {
    profile: profile,
    moderationOpts: moderationOpts,
    onPress?: unit => unit,
    disabledPreview?: bool,
    disableLink?: bool,
    liveOverride?: bool,
    size?: float,
  }

  @react.componentWithProps
  let make = (
    {
      profile,
      moderationOpts,
      ?onPress,
      ?disabledPreview,
      ?disableLink,
      ?liveOverride,
      ?size,
    }: props,
  ) => {
    let size = size->Option.getOr(40.)
    let moderation = ProfileModeration.moderate(profile, moderationOpts)
    let live = LiveNowState.useActorStatus(Nullable.Value(profile))->LiveStatusTypes.isActive
    let live = liveOverride->Option.getOr(live)
    if disabledPreview->Option.getOr(false) {
      let isLabeler =
        ProfileModeration.associated(profile)->Option.mapOr(false, value =>
          JsValue.isTruthy(value.labeler)
        )
      <UserAvatar
        size
        avatar=?{ReactElements.optionalNullProp(ProfileModeration.avatar(profile))}
        kind={isLabeler ? #labeler : #user}
        moderation={ProfileModeration.ui(moderation, "avatar")}
        live
      />
    } else {
      <PreviewableAvatar
        size
        profile
        moderation={ProfileModeration.ui(moderation, "avatar")}
        onBeforePress=?onPress
        ?disableLink
        live
      />
    }
  }
}

let \"Avatar" = AvatarView.make

module AvatarPlaceholderView = {
  type props = {size?: float}

  @react.componentWithProps
  let make = ({?size}: props) => {
    let size = size->Option.getOr(40.)
    let theme = RescriptUi.useTheme()
    <NativeView
      style={Style.Array([
        RescriptUi.roundedFull,
        Style.Object(RescriptUi.bgContrast50(theme.atoms)),
        Style.Object(dict{"width": JsValue.toUnknown(size), "height": JsValue.toUnknown(size)}),
      ])}
    />
  }
}

let \"AvatarPlaceholder" = AvatarPlaceholderView.make

module NameView = {
  type props = {
    profile: profile,
    moderationOpts: moderationOpts,
    style?: Style.t,
    textStyle?: Style.t,
  }

  @react.componentWithProps
  let make = ({profile, moderationOpts, ?style, ?textStyle}: props) => {
    let moderation = ProfileModeration.moderate(profile, moderationOpts)
    let name = nameForDisplay(profile, moderation)
    <NativeView.Styled
      style={Style.Array([
        RescriptUi.flexRow,
        RescriptUi.alignCenter,
        RescriptUi.maxWFull,
        style->Option.getOr(Style.Undefined),
      ])}
    >
      <RescriptUi.Text
        emoji=true
        style={Style.Array([
          RescriptUi.textMd,
          RescriptUi.fontSemiBold,
          RescriptUi.leadingSnug,
          RescriptUi.selfStart,
          RescriptUi.flexShrink,
          textStyle->Option.getOr(Style.Undefined),
        ])}
        numberOfLines=1.
      >
        {React.string(name)}
      </RescriptUi.Text>
      <ProfileBadges profile size=#md style={Style.Array([RescriptUi.plXs])} />
    </NativeView.Styled>
  }
}

let \"Name" = NameView.make

module HandleView = {
  type props = {profile: profile, textStyle?: Style.t}

  @react.componentWithProps
  let make = ({profile, ?textStyle}: props) => {
    let theme = RescriptUi.useTheme()
    let handle = Handles.sanitizeHandle(ProfileModeration.handle(profile), Some("@"), None)
    <RescriptUi.Text
      emoji=true
      style={Style.Array([
        RescriptUi.leadingSnug,
        Style.Object(theme.atoms.text_contrast_medium),
        textStyle->Option.getOr(Style.Undefined),
      ])}
      numberOfLines=1.
    >
      {React.string(handle)}
    </RescriptUi.Text>
  }
}

let \"Handle" = HandleView.make

module InlineNameAndHandle = {
  type props = {profile: profile, moderationOpts: moderationOpts}

  @react.componentWithProps
  let make = ({profile, moderationOpts}: props) => {
    let theme = RescriptUi.useTheme()
    let moderation = ProfileModeration.moderate(profile, moderationOpts)
    let name = nameForDisplay(profile, moderation)
    let handle = Handles.sanitizeHandle(ProfileModeration.handle(profile), Some("@"), None)
    <NativeView.Styled
      style={Style.Array([RescriptUi.flexRow, RescriptUi.alignEnd, RescriptUi.flexShrink])}
    >
      <RescriptUi.Text
        emoji=true
        style={Style.Array([
          RescriptUi.fontSemiBold,
          RescriptUi.leadingTight,
          RescriptUi.flexShrink0,
          Style.Object(dict{"maxWidth": JsValue.toUnknown("70%")}),
          RescriptUi.web(
            Style.Object(
              dict{
                "direction": JsValue.toUnknown("ltr"),
                "unicodeBidi": JsValue.toUnknown("isolate"),
              },
            ),
          ),
        ])}
        numberOfLines=1.
      >
        {React.string(Bidi.forceLTR(name))}
      </RescriptUi.Text>
      <ProfileBadges
        profile size=#md style={Style.Array([RescriptUi.pl2xs, RescriptUi.selfCenter])}
      />
      <RescriptUi.Text
        emoji=true
        style={Style.Array([
          RescriptUi.leadingTight,
          Style.Object(theme.atoms.text_contrast_medium),
          Style.Object(dict{"flexShrink": JsValue.toUnknown(10)}),
        ])}
        numberOfLines=1.
      >
        {React.string(nonBreakingSpace ++ handle)}
      </RescriptUi.Text>
    </NativeView.Styled>
  }
}

module NameAndHandleView = {
  type props = {profile: profile, moderationOpts: moderationOpts, inline?: bool}

  @react.componentWithProps
  let make = ({profile, moderationOpts, ?inline}: props) =>
    if inline->Option.getOr(false) {
      <InlineNameAndHandle profile moderationOpts />
    } else {
      <NativeView.Styled style={Style.Array([RescriptUi.flex1])}>
        <NameView profile moderationOpts />
        <HandleView profile />
      </NativeView.Styled>
    }
}

let \"NameAndHandle" = NameAndHandleView.make

module NameAndHandlePlaceholderView = {
  type props = {}

  @react.componentWithProps
  let make = (_: props) => {
    let theme = RescriptUi.useTheme()
    <NativeView.Styled style={Style.Array([RescriptUi.flex1, RescriptUi.gapXs])}>
      <NativeView
        style={Style.Array([
          RescriptUi.roundedXs,
          Style.Object(RescriptUi.bgContrast50(theme.atoms)),
          Style.Object(dict{"width": JsValue.toUnknown("60%"), "height": JsValue.toUnknown(14)}),
        ])}
      />
      <NativeView
        style={Style.Array([
          RescriptUi.roundedXs,
          Style.Object(RescriptUi.bgContrast50(theme.atoms)),
          Style.Object(dict{"width": JsValue.toUnknown("40%"), "height": JsValue.toUnknown(10)}),
        ])}
      />
    </NativeView.Styled>
  }
}

let \"NameAndHandlePlaceholder" = NameAndHandlePlaceholderView.make

module NamePlaceholderView = {
  type props = {style?: Style.t}

  @react.componentWithProps
  let make = ({?style}: props) => {
    let theme = RescriptUi.useTheme()
    <NativeView
      style={Style.Array([
        RescriptUi.roundedXs,
        Style.Object(RescriptUi.bgContrast50(theme.atoms)),
        Style.Object(dict{"width": JsValue.toUnknown("60%"), "height": JsValue.toUnknown(14)}),
        style->Option.getOr(Style.Undefined),
      ])}
    />
  }
}

let \"NamePlaceholder" = NamePlaceholderView.make

module DescriptionView = {
  type props = {profile: profile, numberOfLines?: float, style?: Style.t}

  @react.componentWithProps
  let make = ({profile: unshadowed, ?numberOfLines, ?style}: props) => {
    let profile = ProfileShadow.useProfileShadow(unshadowed)
    let rt = React.useMemo1(() => {
      if JsObject.hasProperty(profile, "description") {
        let description = switch ProfileModeration.description(profile) {
        | Some(text) if JsValue.isTruthy(text) => text
        | _ => ""
        }
        let rt = SdkRichText.TextInput.make({text: TextValue(description)})
        SdkRichText.detectFacetsWithoutResolution(rt)
        Some(rt)
      } else {
        None
      }
    }, [profile])
    switch rt {
    | Some(rt)
      if !(ProfileModeration.viewer(profile)->Nullable.toOption->Option.mapOr(false, blocked)) =>
      <NativeView.Styled style={Style.Array([RescriptUi.ptXs])}>
        <RichText
          value={SdkRichText.valueOfRichText(rt)}
          ?style
          numberOfLines={numberOfLines->Option.getOr(3.)}
          disableLinks=true
        />
      </NativeView.Styled>
    | _ => React.null
    }
  }
}

let \"Description" = DescriptionView.make

module DescriptionPlaceholderView = {
  type props = {numberOfLines?: float}

  @react.componentWithProps
  let make = ({?numberOfLines}: props) => {
    let theme = RescriptUi.useTheme()
    let numberOfLines = numberOfLines->Option.getOr(3.)
    let placeholders = JsArray.sparseWithLength(numberOfLines)
    placeholders->Array.fill(0)
    <NativeView.Styled
      style={Style.Array([RescriptUi.pt2xs, Style.Object(dict{"gap": JsValue.toUnknown(6)})])}
    >
      {placeholders
      ->Array.mapWithIndex((_, index) =>
        <NativeView
          key={Int.toString(index)}
          style={Style.Array([
            RescriptUi.roundedXs,
            RescriptUi.wFull,
            Style.Object(RescriptUi.bgContrast50(theme.atoms)),
            Style.Object(
              dict{
                "height": JsValue.toUnknown(12),
                "width": JsValue.toUnknown(
                  Int.toFloat(index + 1) === numberOfLines ? "60%" : "100%",
                ),
              },
            ),
          ])}
        />
      )
      ->React.array}
    </NativeView.Styled>
  }
}

let \"DescriptionPlaceholder" = DescriptionPlaceholderView.make

type followProps = {
  profile: profile,
  moderationOpts: moderationOpts,
  logContext: followLogContext,
  onPress?: RescriptUi.gestureEvent => unit,
  onFollow?: unit => unit,
  colorInverted?: bool,
  withIcon?: bool,
  position?: float,
  contextProfileDid?: string,
  style?: Style.t,
  shape?: [#round | #square | #rectangular | #default],
}

@module("#/state/queries/profile")
external useProfileFollowMutationQueue: (
  profile,
  followLogContext,
  option<float>,
  option<string>,
) => (unit => promise<unknown>, unit => promise<unknown>) = "useProfileFollowMutationQueue"

module FollowIcon = {
  type props = {icon: TEMPLATE.icon, position?: [#left]}
  @module("#/components/Button") external make: React.component<props> = "ButtonIcon"
}

module FollowText = {
  type props = {children: React.element}
  @module("#/components/Button") external make: React.component<props> = "ButtonText"
}

let isAbortError = reason =>
  switch reason {
  | JsPromise.Null | Undefined => false
  | _ => Nullable.toOption(JsPromise.rawName(reason)) === Some("AbortError")
  }

module FollowButtonInnerView = {
  type props = followProps

  @react.componentWithProps
  let make = (props: props) => {
    let {
      profile: unshadowed,
      moderationOpts,
      logContext,
      onPress: ?onPressProp,
      ?onFollow,
      ?colorInverted,
      ?withIcon,
      ?position,
      ?contextProfileDid,
    } = props
    let rest = FormControlProps.omit(
      props,
      [
        "profile",
        "moderationOpts",
        "logContext",
        "onPress",
        "onFollow",
        "colorInverted",
        "withIcon",
        "position",
        "contextProfileDid",
      ],
    )
    let {translate} = Lingui.useLingui()
    let profile = ProfileShadow.useProfileShadow(unshadowed)
    // The original React Compiler keeps this decision and both queued handlers stable.
    let moderation = React.useMemo2(
      () => ProfileModeration.moderate(profile, moderationOpts),
      (profile, moderationOpts),
    )
    let (queueFollow, queueUnfollow) = useProfileFollowMutationQueue(
      profile,
      logContext,
      position,
      contextProfileDid,
    )
    let isRound = rest->Dict.get("shape") === Some(JsValue.toUnknown("round"))
    let withIcon = withIcon->Option.getOr(true)
    let showError = reason =>
      if !isAbortError(reason) {
        RescriptUi.Toast.showText(
          translate(Lingui.msgTag`An issue occurred, please try again.`),
          {kind: #error},
        )
      }
    let displayNameForToast = name =>
      DisplayNames.sanitizeDisplayName(
        name,
        Nullable.Value(ProfileModeration.ui(moderation, "displayName")),
      )
    let onPressFollow = React.useMemo7(() =>
      NativeControl.createSelectedAwaitGuard(event => {
        event->BadgeUi.preventDefault
        event->RescriptUi.stopPropagation
        let displayNameOrHandle = fallbackName(profile)
        Some(
          (
            {
              start: queueFollow,
              onSuccess: () => {
                RescriptUi.Toast.showDefault(
                  React.string(
                    translate(
                      Lingui.msgTag`Following ${Lingui.Text(
                        displayNameForToast(displayNameOrHandle),
                      )}`,
                    ),
                  ),
                )
                onPressProp->Option.forEach(callback => callback(event))
                onFollow->Option.forEach(callback => callback())
              },
              onFailure: showError,
            }: NativeControl.awaitSelection<unknown>
          ),
        )
      })
    , (
      translate,
      moderation,
      onFollow,
      onPressProp,
      ProfileModeration.displayName(profile),
      ProfileModeration.handle(profile),
      queueFollow,
    ))
    let onPressUnfollow = React.useMemo6(() =>
      NativeControl.createSelectedAwaitGuard(event => {
        event->BadgeUi.preventDefault
        event->RescriptUi.stopPropagation
        let displayNameOrHandle = fallbackName(profile)
        Some(
          (
            {
              start: queueUnfollow,
              onSuccess: () => {
                RescriptUi.Toast.showDefault(
                  React.string(
                    translate(
                      Lingui.msgTag`No longer following ${Lingui.Text(
                        displayNameForToast(displayNameOrHandle),
                      )}`,
                    ),
                  ),
                )
                onPressProp->Option.forEach(callback => callback(event))
              },
              onFailure: showError,
            }: NativeControl.awaitSelection<unknown>
          ),
        )
      })
    , (
      translate,
      moderation,
      onPressProp,
      ProfileModeration.displayName(profile),
      ProfileModeration.handle(profile),
      queueUnfollow,
    ))
    let unfollowLabel = translate(
      Lingui.msg({
        message: "Following",
        comment: "User is following this account, click to unfollow",
      }),
    )
    let viewer = ProfileModeration.viewer(profile)->Nullable.toOption
    let followLabel =
      viewer->Option.mapOr(false, viewer => JsValue.isTruthy(ProfileModeration.followedBy(viewer)))
        ? translate(
            Lingui.msg({
              message: "Follow back",
              comment: "User is not following this account, click to follow back",
            }),
          )
        : translate(
            Lingui.msg({
              message: "Follow",
              comment: "User is not following this account, click to follow",
            }),
          )
    let isFollowing = viewer->Option.mapOr(false, viewer => JsValue.isTruthy(viewer.following))
    let onPress = React.useCallback3(event => {
      if isFollowing {
        onPressUnfollow(event)->ignore
      } else {
        onPressFollow(event)->ignore
      }
    }, (isFollowing, onPressFollow, onPressUnfollow))
    switch viewer {
    | Some(viewer) if !blocked(viewer) =>
      let label = isFollowing ? unfollowLabel : followLabel
      let color = isFollowing
        ? "secondary"
        : colorInverted->Option.getOr(false)
        ? "secondary_inverted"
        : "primary"
      let icon = isFollowing
        ? SvgIconCheck.\"Check_Stroke2_Corner0_Rounded"
        : SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded"
      let initial = dict{
        "label": JsValue.toUnknown(label),
        "size": JsValue.toUnknown("small"),
        "variant": JsValue.toUnknown("solid"),
        "color": JsValue.toUnknown(color),
      }
      let children = React.array([
        withIcon ? <FollowIcon icon position=?{isRound ? None : Some(#left)} /> : React.null,
        isRound ? React.null : <FollowText>{React.string(label)}</FollowText>,
      ])
      <NativeView>
        {React.jsx(
          RescriptUi.rawButton,
          FormControlProps.merge(
            initial,
            rest,
            dict{
              "onPress": JsValue.toUnknown(onPress),
              "children": JsValue.toUnknown(children),
            },
          ),
        )}
      </NativeView>
    | _ => React.null
    }
  }
}

let \"FollowButtonInner" = FollowButtonInnerView.make

module FollowButtonView = {
  type props = followProps
  external fromCopiedProps: dict<unknown> => props = "%identity"

  @react.componentWithProps
  let make = (props: props) => {
    let {currentAccount, hasSession} = SessionAccount.useSession()
    let isMe =
      Some(ProfileModeration.did(props.profile)) ===
        currentAccount->Option.map(account => account.SessionAccount.did)
    if hasSession && !isMe {
      // The public Partial<ButtonProps> rest must still forward own data/Symbol
      // fields to the native button, not reconstruct only the known fields.
      let copied = if AppEnv.isWeb {
        let copy = dict{}
        JsObject.copyOwnEnumerableTo(copy, props)
        fromCopiedProps(copy)
      } else {
        JsObject.copy(props)
      }
      React.jsx(FollowButtonInnerView.make, copied)
    } else {
      React.null
    }
  }
}

let \"FollowButton" = FollowButtonView.make

module FollowButtonPlaceholderView = {
  type props = {style?: Style.t}

  @react.componentWithProps
  let make = ({?style}: props) => {
    let theme = RescriptUi.useTheme()
    <NativeView
      style={Style.Array([
        RescriptUi.roundedFull,
        Style.Object(RescriptUi.bgContrast50(theme.atoms)),
        RescriptUi.wFull,
        Style.Object(dict{"height": JsValue.toUnknown(33)}),
        style->Option.getOr(Style.Undefined),
      ])}
    />
  }
}

let \"FollowButtonPlaceholder" = FollowButtonPlaceholderView.make

module LabelRow = {
  let make = Pills.\"Row"
}

module FollowedByPill = {
  let make = Pills.\"FollowsYou"
}

module MutedPill = {
  let make = Pills.\"MutedOnlyReposts"
}

module ModerationPill = {
  let make = Pills.\"Label"
}

module LabelsView = {
  type props = {profile: profile, moderationOpts: moderationOpts}

  @react.componentWithProps
  let make = ({profile, moderationOpts}: props) => {
    let moderation = ProfileModeration.moderate(profile, moderationOpts)
    let modui = ProfileModeration.ui(moderation, "profileList")
    let viewer = ProfileModeration.viewer(profile)->Nullable.toOption
    let followedBy =
      viewer->Option.mapOr(false, viewer => JsValue.isTruthy(ProfileModeration.followedBy(viewer)))
    let mutedOnlyReposts =
      viewer->Option.mapOr(false, viewer =>
        JsValue.isTruthy(ProfileModeration.mutedOnlyReposts(viewer))
      )
    if (
      !followedBy &&
      !mutedOnlyReposts &&
      !Moderation.inform(modui) &&
      !JsValue.isTruthy(ProfileModeration.alert(modui))
    ) {
      React.null
    } else {
      <LabelRow style={Style.Array([RescriptUi.ptXs])}>
        {followedBy ? <FollowedByPill /> : React.null}
        {Moderation.alerts(modui)
        ->Array.map(cause => <ModerationPill key={Moderation.getModerationCauseKey(cause)} cause />)
        ->React.array}
        {Moderation.informs(modui)
        ->Array.map(cause => <ModerationPill key={Moderation.getModerationCauseKey(cause)} cause />)
        ->React.array}
        {mutedOnlyReposts ? <MutedPill /> : React.null}
      </LabelRow>
    }
  }
}

let \"Labels" = LabelsView.make

module CardView = {
  type props = {
    profile: profile,
    moderationOpts: moderationOpts,
    logContext?: cardLogContext,
    position?: float,
    contextProfileDid?: string,
  }

  @react.componentWithProps
  let make = ({profile, moderationOpts, ?logContext, ?position, ?contextProfileDid}: props) => {
    let logContext = logContext->Option.getOr(#ProfileCard)
    <OuterView>
      <HeaderView>
        <AvatarView profile moderationOpts />
        <NameAndHandleView profile moderationOpts />
        <FollowButtonView
          profile
          moderationOpts
          logContext={logContext :> followLogContext}
          ?position
          ?contextProfileDid
        />
      </HeaderView>
      <LabelsView profile moderationOpts />
      <DescriptionView profile />
    </OuterView>
  }
}

let \"Card" = CardView.make

module DefaultView = {
  type props = {
    profile: profile,
    moderationOpts: moderationOpts,
    logContext?: cardLogContext,
    testID?: string,
    position?: float,
    contextProfileDid?: string,
    onPress?: RescriptUi.gestureEvent => unit,
  }

  @react.componentWithProps
  let make = (
    {profile, moderationOpts, ?logContext, ?testID, ?position, ?contextProfileDid, ?onPress}: props,
  ) =>
    <LinkView
      profile
      ?testID
      ?onPress
      children={ReactElements.RenderChild.node(
        <CardView profile moderationOpts ?logContext ?position ?contextProfileDid />,
      )}
    />
}

let \"Default" = DefaultView.make
