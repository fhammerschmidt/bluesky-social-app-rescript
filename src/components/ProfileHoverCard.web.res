module Style = NativeStyle
module Ui = RescriptUi
module Profile = ProfileModeration

type props = {
  children: React.element,
  did: string,
  disable?: bool,
  inline?: bool,
  style?: Style.t,
}

let middlewares = [
  FloatingUi.offset(4.),
  FloatingUi.flip({padding: 16.}),
  FloatingUi.shift({padding: 16.}),
  FloatingUi.size({
    padding: 16.,
    apply: ({availableWidth, availableHeight, elements}) => {
      let style = FloatingUi.style(elements.floating)
      FloatingUi.setMaxWidth(style, `${Float.toString(availableWidth)}px`)
      FloatingUi.setMaxHeight(style, `${Float.toString(availableHeight)}px`)
    },
  }),
]

type reason = Target | Card
type state = Hidden | MightShow(reason) | Showing(reason) | MightHide | Hiding

type action =
  | Pressed
  | ScrolledWhileShowing
  | HoveredTarget
  | UnhoveredTarget
  | HoveredCard
  | UnhoveredCard
  | HoveredLongEnough
  | UnhoveredLongEnough
  | FinishedAnimatingHide

let reduce = (state, action) =>
  switch (state, action) {
  | (_, Pressed) => Hidden
  | (Hidden, HoveredTarget) => MightShow(Target)
  | (MightShow(_), UnhoveredTarget | UnhoveredCard) => Hidden
  | (MightShow(reason), HoveredLongEnough) => Showing(reason)
  | (Showing(_), UnhoveredTarget | UnhoveredCard) => MightHide
  | (Showing(Target), ScrolledWhileShowing) => Hiding
  | (MightHide, HoveredTarget) => Showing(Target)
  | (MightHide, HoveredCard) => Showing(Card)
  | (MightHide, UnhoveredLongEnough) => Hiding
  | (Hiding, FinishedAnimatingHide) => Hidden
  | _ => state
  }

let inlineStyle = inline =>
  switch inline {
  | Some(true) => Ui.inlineStyle
  | Some(false) => Style.False
  | None => Style.Undefined
  }

module CardBody = {
  @react.component
  let make = (~profile: Profile.view, ~moderationOpts: Profile.options, ~hide, ~onFollow=?) => {
    let theme = Ui.useTheme()
    let {translate, i18n} = Lingui.useLingui()
    let {currentAccount} = SessionContexts.useSession()
    let moderation = React.useMemo2(
      () => Profile.moderate(profile, moderationOpts),
      (profile, moderationOpts),
    )
    let (descriptionRT, _) = UseRichText.useRichText(profile->Profile.description->Option.getOr(""))
    let profileShadow = ProfileShadow.useProfileShadow(profile)
    let {follow, unfollow} = UseFollowMethods.useFollowMethods({
      profile: profileShadow,
      logContext: #ProfileHoverCard,
      ?onFollow,
    })
    let viewer = profile->Profile.viewer->Nullable.toOption
    let blocked =
      viewer
      ->Option.map(v =>
        JsValue.isTruthy(v->Profile.blocking) ||
        JsValue.isTruthy(v->Profile.blockedBy) ||
        JsValue.isTruthy(v->Profile.blockingByList)
      )
      ->Option.getOr(false)
    let following = Format.formatCount(
      i18n,
      profile
      ->Profile.followsCount
      ->Nullable.toOption
      ->Option.filter(JsValue.isTruthy)
      ->Option.getOr(0.),
    )
    let followers = Format.formatCount(
      i18n,
      profile
      ->Profile.followersCount
      ->Nullable.toOption
      ->Option.filter(JsValue.isTruthy)
      ->Option.getOr(0.),
    )
    let pluralizedFollowers = Lingui.pluralText(
      profile
      ->Profile.followersCount
      ->Nullable.toOption
      ->Option.filter(JsValue.isTruthy)
      ->Option.getOr(0.),
      {one: "follower", other: "followers"},
    )
    let pluralizedFollowings = Lingui.pluralText(
      profile
      ->Profile.followsCount
      ->Nullable.toOption
      ->Option.filter(JsValue.isTruthy)
      ->Option.getOr(0.),
      {one: "following", other: "following"},
    )
    let displayName = switch profile->Profile.displayName {
    | Some(name) if JsValue.isTruthy(name) => name
    | _ => Handles.sanitizeHandle(profile->Profile.handle, None, None)
    }
    let profileURL = AvatarPreviewUi.makeProfileLink({
      did: profile->Profile.did,
      handle: profile->Profile.handle,
    })
    let isMe = React.useMemo2(() =>
      currentAccount
      ->Option.map(account => account.did === profile->Profile.did)
      ->Option.getOr(false)
    , (currentAccount, profile))
    let isLabeler =
      profile
      ->Profile.associated
      ->Option.map(value => JsValue.isTruthy(value.labeler))
      ->Option.getOr(false)
    let followingProfile =
      profileShadow
      ->Profile.viewer
      ->Nullable.toOption
      ->Option.map(value => JsValue.isTruthy(value->Profile.following))
      ->Option.getOr(false)
    let onLinkPress = _ => {
      hide()
      NativeEvents.Void
    }
    <NativeView>
      <NativeView style={Style.Array([Ui.flexRow, Ui.justifyBetween, Ui.alignStart])}>
        <Link
          to={LinkBehavior.Path(profileURL)}
          label={translate(Lingui.msgTag`View profile`)}
          onPress=onLinkPress
        >
          <UserAvatar
            size=64.
            avatar=?{ReactElements.optionalNullProp(profile->Profile.avatar)}
            kind={isLabeler ? #labeler : #user}
            moderation={moderation->Profile.ui("avatar")}
          />
        </Link>
        {if isMe || isLabeler {
          React.null
        } else if blocked {
          <Link
            to={LinkBehavior.Path(profileURL)}
            label={translate(Lingui.msgTag`View blocked user's profile`)}
            onPress=onLinkPress
            size=#small
            color=#secondary
            variant=#solid
            style={Style.Array([Ui.roundedFull])}
          >
            <Button.Text>{React.string(translate(Lingui.msgTag`View profile`))}</Button.Text>
          </Link>
        } else {
          <Button
            size=#small
            color={followingProfile ? #secondary : #primary}
            variant=#solid
            label={followingProfile
              ? translate(Lingui.msgTag`Following`)
              : translate(Lingui.msgTag`Follow`)}
            style={Style.Array([Ui.roundedFull])}
            onPress={_ => (followingProfile ? unfollow : follow)()}
          >
            <Button.Icon
              position=#left
              icon={followingProfile
                ? SvgIconCheck.\"Check_Stroke2_Corner0_Rounded"
                : SvgIconPlus.\"PlusLarge_Stroke2_Corner0_Rounded"}
            />
            <Button.Text>
              {React.string(
                followingProfile
                  ? translate(Lingui.msgTag`Following`)
                  : translate(Lingui.msgTag`Follow`),
              )}
            </Button.Text>
          </Button>
        }}
      </NativeView>
      <Link
        to={LinkBehavior.Path(profileURL)}
        label={translate(Lingui.msgTag`View profile`)}
        onPress=onLinkPress
      >
        <NativeView style={Style.Array([Ui.pbSm, Ui.flex1])}>
          <NativeView style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.ptMd, Ui.pbXs])}>
            <Ui.Text
              numberOfLines=1.
              style={Style.Array([Ui.textLg, Ui.leadingSnug, Ui.fontSemiBold, Ui.selfStart])}
            >
              {React.string(
                DisplayNames.sanitizeDisplayName(
                  displayName,
                  Nullable.make(moderation->Profile.ui("displayName")),
                ),
              )}
            </Ui.Text>
            <ProfileBadges profile size=#md style={Style.Array([Ui.plXs])} />
          </NativeView>
          <Handle profile=profileShadow moderation disableTaps=true />
        </NativeView>
      </Link>
      {if blocked {
        <NativeView style={Style.Array([Ui.flexRow, Ui.flexWrap, Ui.gapXs])}>
          {moderation
          ->Profile.ui("profileView")
          ->Moderation.alerts
          ->Array.map(cause =>
            React.jsxKeyed(
              Pills.\"Label",
              {cause, size: #lg, disableDetailsDialog: true},
              ~key=Moderation.getModerationCauseKey(cause),
              (),
            )
          )
          ->React.array}
        </NativeView>
      } else {
        <>
          <NativeView style={Style.Array([Ui.flexRow, Ui.flexWrap, Ui.gapMd, Ui.ptXs])}>
            <Link.InlineText
              to={LinkBehavior.Path(KnownFollowersUi.makeProfileLink(profile, "followers"))}
              label={`${followers} ${pluralizedFollowers}`}
              style={Style.Array([Style.Object(theme.atoms.text)])}
              onPress=onLinkPress
            >
              <Ui.Text style={Style.Array([Ui.textMd, Ui.fontSemiBold])}>
                {React.string(followers ++ " ")}
              </Ui.Text>
              <Ui.Text style={Style.Object(theme.atoms.text_contrast_medium)}>
                {React.string(pluralizedFollowers)}
              </Ui.Text>
            </Link.InlineText>
            <Link.InlineText
              to={LinkBehavior.Path(KnownFollowersUi.makeProfileLink(profile, "follows"))}
              label={translate(Lingui.msgTag`${Lingui.Text(following)} following`)}
              style={Style.Array([Style.Object(theme.atoms.text)])}
              onPress=onLinkPress
            >
              <Ui.Text style={Style.Array([Ui.textMd, Ui.fontSemiBold])}>
                {React.string(following ++ " ")}
              </Ui.Text>
              <Ui.Text style={Style.Object(theme.atoms.text_contrast_medium)}>
                {React.string(pluralizedFollowings)}
              </Ui.Text>
            </Link.InlineText>
          </NativeView>
          {if (
            profile
            ->Profile.description
            ->Option.map(text => text->String.trim !== "")
            ->Option.getOr(false) && !(moderation->Profile.ui("profileView")->Profile.blur)
          ) {
            <NativeView style={Style.Array([Ui.ptMd])}>
              <RichText
                numberOfLines=8. value={SdkRichText.valueOfRichText(descriptionRT)} onLinkPress
              />
            </NativeView>
          } else {
            React.null
          }}
          {if (
            !isMe &&
            JsValue.isTruthy(
              KnownFollowers.shouldShowKnownFollowers(
                viewer->Option.map(Profile.knownFollowers)->Option.getOr(Nullable.undefined),
              ),
            )
          ) {
            <NativeView style={Style.Array([Ui.flexRow, Ui.alignCenter, Ui.gapSm, Ui.ptMd])}>
              <KnownFollowers
                profile
                moderationOpts
                onLinkPress={_ => {
                  hide()
                  KnownFollowersUi.Void
                }}
              />
            </NativeView>
          } else {
            React.null
          }}
        </>
      }}
    </NativeView>
  }
}

module CardView = {
  @react.component
  let make = (~did, ~hide, ~navigation, ~onFollow=?) => {
    let theme = Ui.useTheme()
    let data = ProfileQueries.useProfileQuery({did: Some(did)})->ReactQuery.fullData
    let moderationOpts = ModerationOptions.useModerationOpts()
    let status = LiveNowState.useActorStatus(Nullable.fromOption(data))
    let onPressOpenProfile = React.useCallback4(() => {
      switch (data, LiveStatusTypes.asActive(status)) {
      | (Some(profile), Some(_)) =>
        hide()
        ReactNavigation.push(navigation, "Profile", {"name": profile->Profile.handle})
      | _ => ()
      }
    }, (hide, navigation, status, data))
    <NativeView
      style={Style.Array([
        LiveStatusTypes.isActive(status) ? Style.False : Ui.pLg,
        Ui.border,
        Ui.roundedMd,
        Ui.overflowHidden,
        Style.Object(theme.atoms.bg),
        Style.Object(theme.atoms.border_contrast_low),
        Style.Object(theme.atoms.shadow_lg),
        Style.Object(
          dict{"width": JsValue.toUnknown(LiveStatusTypes.isActive(status) ? 350. : 300.)},
        ),
        Ui.maxWFull,
      ])}
    >
      {switch (data, moderationOpts, LiveStatusTypes.asActive(status)) {
      | (Some(profile), Some(_), Some(active)) =>
        React.jsx(
          LiveStatusDialog.\"LiveStatus",
          {
            status,
            profile,
            embed: LiveStatusTypes.activeEmbed(active),
            padding: #lg,
            onPressOpenProfile,
          },
        )
      | (Some(profile), Some(moderationOpts), None) =>
        <CardBody profile moderationOpts hide ?onFollow />
      | _ =>
        <NativeView
          style={Style.Array([
            Ui.justifyCenter,
            Ui.alignCenter,
            Style.Object(dict{"minHeight": JsValue.toUnknown(200.)}),
            Ui.wFull,
          ])}
        >
          {React.jsx(Loader.make, dict{"size": JsValue.toUnknown("xl")})}
        </NativeView>
      }}
    </NativeView>
  }

  let make = React.memo(make)
}

module HoverTarget = {
  @react.componentWithProps
  let make = ({did, children, ?inline}: props) => {
    let navigation = ReactNavigation.useNavigation()
    let feedItem = FeedFeedback.useFeedItemFeedback()
    let onFollow = switch feedItem.item {
    | Nullable.Value(item) if item.authorDid === did =>
      Some(() => feedItem.send(Nullable.make("app.bsky.feed.defs#interactionFollow")))
    | _ => None
    }
    let (state, dispatch) = React.useReducer(reduce, Hidden)
    React.useEffect1(() => {
      let later = (action, delay) => {
        let timer = Timer.setTimeout(() => dispatch(action), delay)
        Some(() => Timer.clearTimeout(timer))
      }
      switch state {
      | Hidden => None
      | MightShow(_) => later(HoveredLongEnough, 500.)
      | Showing(_) =>
        let scroll = _ => dispatch(ScrolledWhileShowing)
        BrowserNavigation.addWindowScrollDefault(scroll)
        Some(() => BrowserNavigation.removeWindowScroll(scroll))
      | MightHide => later(UnhoveredLongEnough, 150.)
      | Hiding => later(FinishedAnimatingHide, 200.)
      }
    }, [state])
    let prefetch = ProfileQueries.usePrefetchProfileQuery()
    let prefetched = React.useRef(false)
    let prefetchIfNeeded = React.useCallback2(async () => {
      if !prefetched.current {
        prefetched.current = true
        prefetch(did)->ignore
      }
    }, (prefetch, did))
    let didFireHover = React.useRef(false)
    let onPointerMove = React.useCallback2(() => {
      prefetchIfNeeded()->ignore
      if !didFireHover.current {
        didFireHover.current = true
        dispatch(HoveredTarget)
      }
    }, (prefetchIfNeeded, dispatch))
    let onPointerLeave = React.useCallback1(() => {
      didFireHover.current = false
      dispatch(UnhoveredTarget)
    }, [dispatch])
    let onPointerEnterCard = React.useCallback1(_ => dispatch(HoveredCard), [dispatch])
    let onPointerLeaveCard = React.useCallback1(_ => dispatch(UnhoveredCard), [dispatch])
    let hide = React.useCallback1(() => dispatch(Pressed), [dispatch])
    let visible = switch state {
    | Showing(_) | MightHide | Hiding => true
    | _ => false
    }
    let {refs, floatingStyles, isPositioned} = FloatingUi.useFloating({
      open_: visible,
      middleware: middlewares,
      whileElementsMounted: FloatingUi.autoUpdate,
    })
    <NativeView.WebPointer
      ref=refs.setReference
      onPointerMove
      onPointerLeave
      onMouseUp=hide
      style={Style.Array([Ui.flexShrink, inlineStyle(inline)])}
    >
      {children}
      {if visible {
        <Portal>
          <div
            ref={ReactDOM.Ref.callbackDomRef(refs.setFloating)}
            style={ReactDOM.Style.unsafeAddStyle(
              floatingStyles,
              {"visibility": isPositioned ? "visible" : "hidden"},
            )}
            onPointerEnter=onPointerEnterCard
            onPointerLeave=onPointerLeaveCard
          >
            <div
              style={ReactDOM.Style.unsafeAddStyle(
                {},
                {
                  "willChange": "transform",
                  "animation": state === Hiding ? "fadeOut 200ms both" : "fadeIn 300ms both",
                },
              )}
            >
              <CardView did hide navigation ?onFollow />
            </div>
          </div>
        </Portal>
      } else {
        React.null
      }}
    </NativeView.WebPointer>
  }
}

@react.componentWithProps
let make = ({did, children, ?disable, ?inline, ?style}: props) => {
  let prefetch = ProfileQueries.usePrefetchProfileQuery()
  let prefetched = React.useRef(false)
  let onPointerMove = () => {
    if !prefetched.current {
      prefetched.current = true
      prefetch(did)->ignore
    }
  }
  if disable->Option.getOr(false) || AvatarPreviewUi.isWebTouchDevice {
    children
  } else {
    <NativeView.WebPointer
      onPointerMove
      style={Style.Array([
        Ui.flexShrink,
        inlineStyle(inline),
        style->Option.getOr(Style.Undefined),
      ])}
    >
      <HoverTarget did ?inline>{children}</HoverTarget>
    </NativeView.WebPointer>
  }
}

let \"ProfileHoverCard" = make
