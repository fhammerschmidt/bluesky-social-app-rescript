module Style = NativeStyle
module Profile = ProfileModeration
module Pack = RescriptAtproto.StarterPackView

type pack = Pack.t<Profile.view>
type followLogContext = ProfileMutations.followLogContext

let pillHeight = 24.0

let getStarterPackName = (starterPack: pack) =>
  LexiconBindings.asType(LexiconBindings.starterPack, Pack.record(starterPack))
  ->Nullable.toOption
  ->Option.map(record => record.name)

module PillAction = {
  type props = {
    label: string,
    disabled?: bool,
    hitSlop: NativeEvents.hitSlop,
    onPress: NativeEvents.gestureResponderEvent => unit,
    onHoverIn: unit => unit,
    onHoverOut: unit => unit,
    style: Style.t,
    hoverStyle: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module PillButton = {
  @react.component
  let make = (~label, ~muted=false, ~disabled=?, ~onPress) => {
    let theme = RescriptUi.useTheme()
    let suppressHover = Hover.useSuppressHover()
    <PillAction
      label
      disabled=?disabled
      hitSlop=RescriptUi.hitSlop10
      onPress
      onHoverIn={() => suppressHover(true)}
      onHoverOut={() => suppressHover(false)}
      style={Style.Array([
        RescriptUi.roundedFull,
        Style.Object(
          dict{
            "height": JsValue.toUnknown(pillHeight),
            "paddingHorizontal": JsValue.toUnknown(10.0),
            "borderWidth": JsValue.toUnknown(1.0),
          },
        ),
        muted
          ? Style.Array([
              Style.Object(RescriptUi.bgContrast50(theme.atoms)),
              Style.Object(dict{"borderColor": JsValue.toUnknown("transparent")}),
            ])
          : Style.Object(dict{"borderColor": JsValue.toUnknown(theme.palette.primary_500)}),
        switch disabled {
        | Some(true) => Style.Object(dict{"opacity": JsValue.toUnknown(0.5)})
        | Some(false) => Style.False
        | None => Style.Undefined
        },
      ])}
      hoverStyle={muted
        ? Style.Object(theme.atoms.bg_contrast_100)
        : Style.Object(dict{"backgroundColor": JsValue.toUnknown(theme.palette.primary_50)})}
    >
      <RescriptUi.Text
        style={Style.Array([
          RescriptUi.textXs,
          RescriptUi.fontMedium,
          Style.Object(
            dict{
              "color": JsValue.toUnknown(
                muted ? RescriptUi.contrast300(theme.palette) : theme.palette.primary_600,
              ),
            },
          ),
        ])}
      >
        {React.string(label)}
      </RescriptUi.Text>
    </PillAction>
  }
}

let pillOverhang =
  (pillHeight - Math.round(RescriptUi.fontSizeMd * RescriptUi.lineHeightSnug)) / 2.0

module Headline = {
  @react.component
  let make = (~button, ~children) =>
    <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.alignStart, RescriptUi.gapLg])}>
      <NativeView style={Style.Array([RescriptUi.flex1])}>{children}</NativeView>
      <NativeView style={Style.Object(dict{"marginVertical": JsValue.toUnknown(-pillOverhang)})}>
        {button}
      </NativeView>
    </NativeView>
}

let \"HeadlineWithButton" = Headline.make

let useIsSelfOrSignedOut = profile => {
  let {currentAccount, hasSession} = SessionContexts.useSession()
  !hasSession ||
  switch currentAccount {
  | Some(account) => Profile.did(profile) === account.did
  | _ => false
  }
}

module FollowButtonInner = {
  @react.component
  let make = (~profile: Profile.view, ~logContext: followLogContext) => {
    let {translate} = Lingui.useLingui()
    let profile = ProfileShadow.useProfileShadow(profile)
    let name = NotificationText.useDisplayName(profile)
    let (queueFollow, queueUnfollow) = ProfileMutations.useProfileFollowMutationQueue(
      profile,
      logContext,
      None,
      None,
    )
    switch Profile.viewer(profile) {
    | Nullable.Value(viewer)
      if !JsValue.isTruthy(Profile.blockedBy(viewer)) &&
      !JsValue.isTruthy(Profile.blocking(viewer)) &&
      !JsValue.isTruthy(Profile.blockingByList(viewer)) =>
      let isFollowing = JsValue.isTruthy(viewer.following)
      let onPress = event => {
        NativeEvents.preventGestureDefault(event)
        NativeEvents.stopGesturePropagation(event)
        NativeControl.createAwaitGuard(
          () => isFollowing ? queueUnfollow() : queueFollow(),
          () =>
            RescriptUi.Toast.showDefault(
              React.string(
                isFollowing
                  ? translate(Lingui.msgTag`No longer following ${Lingui.Text(name)}`)
                  : translate(Lingui.msgTag`Following ${Lingui.Text(name)}`),
              ),
            ),
          reason =>
            if (
              switch reason {
              | JsPromise.Null | Undefined => true
              | _ => JsPromise.rawName(reason) !== Nullable.make("AbortError")
              }
            ) {
              RescriptUi.Toast.showText(
                translate(Lingui.msgTag`An issue occurred, please try again.`),
                {kind: #error},
              )
            },
        )()->ignore
      }
      let label = if isFollowing {
        translate(
          Lingui.msg({
            message: "Following",
            comment: "User is following this account, click to unfollow",
          }),
        )
      } else if JsValue.isTruthy(Profile.followedBy(viewer)) {
        translate(
          Lingui.msg({
            message: "Follow back",
            comment: "User is not following this account, click to follow back",
          }),
        )
      } else {
        translate(
          Lingui.msg({
            message: "Follow",
            comment: "User is not following this account, click to follow",
          }),
        )
      }
      <PillButton label muted=isFollowing onPress />
    | _ => React.null
    }
  }
}

module FollowButtonView = {
  @react.component
  let make = (~profile: Profile.view, ~logContext: followLogContext) =>
    useIsSelfOrSignedOut(profile) ? React.null : <FollowButtonInner profile logContext />
}

let \"FollowButton" = FollowButtonView.make

module SayHelloInner = {
  @react.component
  let make = (~profile: Profile.view) => {
    let {translate} = Lingui.useLingui()
    let navigation = ReactNavigation.useNavigation()
    let requireEmail = DmEmailVerification.useRequireEmailVerification()
    let profile = ProfileShadow.useProfileShadow(profile)
    let {mutate: getConvoForMembers, isPending} = GetConvoForMembers.useGetConvoForMembers({
      onSuccess: ({convo}) =>
        ReactNavigation.navigateWithParams(
          navigation,
          "MessagesConversation",
          {ConversationScreenUi.conversation: convo.id},
        ),
      onError: _ =>
        RescriptUi.Toast.showText(
          translate(Lingui.msgTag`Failed to create conversation`),
          {kind: #error},
        ),
    })
    if !Util.canBeMessaged(profile) || BlockedAndMuted.isBlockedOrBlocking(profile) {
      React.null
    } else {
      let onPress = requireEmail(
        () => getConvoForMembers([Profile.did(profile)]),
        {
          instructions: [
            React.jsxKeyed(
              Lingui.transComponent,
              Lingui.msg({
                message: "Before you can message another user, you must first verify your email.",
              }),
              ~key="message",
              (),
            ),
          ],
        },
      )
      <PillButton
        label={translate(Lingui.msgTag`Say hello!`)} disabled=isPending onPress={_ => onPress()}
      />
    }
  }
}

module SayHelloView = {
  @react.component
  let make = (~profile: Profile.view) =>
    useIsSelfOrSignedOut(profile) ? React.null : <SayHelloInner profile />
}

let \"SayHelloButton" = SayHelloView.make

let knownFollowers = profile =>
  switch Profile.viewer(profile) {
  | Nullable.Value(viewer) => Profile.knownFollowers(viewer)->Nullable.toOption
  | _ => None
  }

let hasSocialProof = profile =>
  switch knownFollowers(profile) {
  | Some(followers) =>
    Profile.knownFollowersCount(followers) > 0.0 &&
      JsValue.isTruthy(KnownFollowers.shouldShowKnownFollowers(Nullable.make(followers)))
  | None => false
  }

module SocialProofView = {
  @react.component
  let make = (~profile: Profile.view, ~variant: [#long | #short]) => {
    let theme = RescriptUi.useTheme()
    switch knownFollowers(profile) {
    | Some(followers) if hasSocialProof(profile) =>
      let count = Profile.knownFollowersCount(followers)
      <NativeView
        style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.gapXs])}
      >
        <AvatarStack
          profiles={Profile.followers(followers)->Array.slice(~start=0, ~end=3)}
          size={variant === #long ? 18.0 : 16.0}
          overlap=4.0
          borderWidth=NativeApi.StyleSheet.value.hairlineWidth
          backgroundColor={RescriptUi.contrast25(theme.palette)}
        />
        <RescriptUi.Text
          numberOfLines=1.0
          style={Style.Array([
            RescriptUi.flexShrink,
            RescriptUi.textSm,
            RescriptUi.leadingSnug,
            Style.Object(theme.atoms.text_contrast_medium),
          ])}
        >
          {variant === #long
            ? Lingui.trans(
                Lingui.msg({
                  message: `${Lingui.pluralText(
                      count,
                      {one: "# mutual follower", other: "# mutual followers"},
                    )}`,
                  comment: "Number of people you follow who also follow this account",
                }),
              )
            : Lingui.trans(
                Lingui.msg({
                  message: `${Lingui.pluralText(count, {one: "# mutual", other: "# mutuals"})}`,
                  comment: "Short form of “mutual followers”: the number of people you follow who also follow this account",
                }),
              )}
        </RescriptUi.Text>
      </NativeView>
    | _ => React.null
    }
  }
}

let \"SocialProof" = SocialProofView.make

module StarterPackInlineLink = {
  type props = {
    to: string,
    label: string,
    onPress: unit => unit,
    onMouseEnter: unit => unit,
    disableUnderline: bool,
    emoji: bool,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "InlineLinkText"
}

module ViaStarterPackView = {
  @react.component
  let make = (~starterPack: pack) => {
    let theme = RescriptUi.useTheme()
    let link = StarterPackCard.useStarterPackLink({view: starterPack})
    switch getStarterPackName(starterPack) {
    | Some(name) if name !== "" =>
      <RescriptUi.Text
        emoji=true
        numberOfLines=1.0
        style={Style.Array([
          RescriptUi.textSm,
          RescriptUi.leadingSnug,
          Style.Object(theme.atoms.text_contrast_medium),
        ])}
      >
        {Lingui.transWithComponents(
          Lingui.msg({
            message: Lingui.macroTemplate`via starter pack <0/> <1>${Lingui.Text(name)}</1>`,
            comment: "When someone followed you through a starter pack, e.g. “via starter pack [icon] Science Pack”",
          }),
          dict{
            "0": React.jsx(
              SvgIconBrandsStarterPack.\"StarterPack_Stroke2_Corner0_Rounded",
              dict{
                "size": JsValue.toUnknown("xs"),
                "gradient": JsValue.toUnknown("sky"),
                "style": JsValue.toUnknown(
                  dict{
                    "transform": JsValue.toUnknown([dict{"translateY": JsValue.toUnknown(2.0)}]),
                  },
                ),
              },
            ),
            "1": <StarterPackInlineLink
              to=link.to
              label=link.label
              onPress=link.precache
              onMouseEnter=link.precache
              disableUnderline=true
              emoji=true
              style={Style.Array([
                RescriptUi.textSm,
                RescriptUi.fontMedium,
                RescriptUi.leadingSnug,
                Style.Object(theme.atoms.text),
              ])}
            >
              {React.null}
            </StarterPackInlineLink>,
          },
        )}
      </RescriptUi.Text>
    | _ => React.null
    }
  }
}

let \"ViaStarterPack" = ViaStarterPackView.make

module StarterPackLink = {
  type props = {
    to: string,
    label: string,
    onPress: unit => unit,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Link") external make: React.component<props> = "Link"
}

module StarterPackCardView = {
  @react.component
  let make = (~starterPack: pack) => {
    let theme = RescriptUi.useTheme()
    let link = StarterPackCard.useStarterPackLink({view: starterPack})
    switch getStarterPackName(starterPack) {
    | Some(name) if name !== "" =>
      let handle = Handles.sanitizeHandle(
        Profile.handle(Pack.creator(starterPack)),
        Some("@"),
        None,
      )
      <StarterPackLink to=link.to label=link.label onPress=link.precache>
        {({hovered}) =>
          <Media.CardView
            style={Style.Array([
              RescriptUi.flex1,
              hovered ? Style.Object(theme.atoms.bg_contrast_25) : Style.False,
            ])}
          >
            <RescriptUi.Text
              emoji=true
              numberOfLines=2.0
              style={Style.Array([
                RescriptUi.textMd,
                RescriptUi.fontSemiBold,
                RescriptUi.leadingSnug,
                Style.Object(theme.atoms.text),
              ])}
            >
              {React.string(name)}
            </RescriptUi.Text>
            <RescriptUi.Text
              emoji=true
              numberOfLines=1.0
              style={Style.Array([
                RescriptUi.textSm,
                RescriptUi.leadingSnug,
                Style.Object(theme.atoms.text_contrast_high),
              ])}
            >
              {Lingui.trans(Lingui.msgTag`Starter pack by ${Lingui.Text(handle)}`)}
            </RescriptUi.Text>
          </Media.CardView>}
      </StarterPackLink>
    | _ => React.null
    }
  }
}

let \"StarterPackCard" = StarterPackCardView.make

let rowFadeDuration = 150.0
let rowStagger = 25.0
let maxStaggeredRows = 8
let actorAvatarSize = 32.0

let actorListInset =
  Root.rowGutter + Avatar.avatarSize + Root.rowGap - actorAvatarSize - RescriptUi.spaceSm

module ActorListItemView = {
  @react.component
  let make = (~profile: Profile.view, ~starterPack: option<pack>=?) => {
    let theme = RescriptUi.useTheme()
    let {hover, hoverProps, setSuppressed} = Hover.useRowHover()
    let {translate} = Lingui.useLingui()
    let queryClient = ReactQuery.useQueryClient()
    let moderationOpts = ListQueryContext.useModerationOptsOption()
    let moderation = moderationOpts->Option.map(opts => Profile.moderate(profile, opts))
    let name = NotificationText.useDisplayName(profile)
    let {onPress} = Root.useLink({to: PostUi.makeProfileLink(profile, []), displayText: ""})
    let secondLine = if hasSocialProof(profile) {
      <SocialProofView profile variant=#short />
    } else {
      switch starterPack {
      | Some(starterPack)
        if getStarterPackName(starterPack)->Option.mapOr(false, name => name !== "") =>
        <ViaStarterPackView starterPack />
      | _ =>
        <RescriptUi.Text
          emoji=true
          numberOfLines=1.0
          style={Style.Array([
            RescriptUi.textSm,
            RescriptUi.leadingSnug,
            Style.Object(theme.atoms.text_contrast_medium),
          ])}
        >
          {React.string(Handles.sanitizeHandle(Profile.handle(profile), Some("@"), None))}
        </RescriptUi.Text>
      }
    }
    <Root.SuppressHoverProvider value=setSuppressed>
      <NativeView.Interactive
        onPointerEnter=hoverProps.onPointerEnter
        onPointerLeave=hoverProps.onPointerLeave
        style={Style.Array([
          RescriptUi.flexRow,
          RescriptUi.alignCenter,
          RescriptUi.gapSm,
          RescriptUi.pySm,
          Style.Object(
            dict{
              "paddingLeft": JsValue.toUnknown(actorListInset),
              "paddingRight": JsValue.toUnknown(Root.rowGutter),
            },
          ),
        ])}
      >
        <SubtleHover hover />
        <NativePressable.NavigationLink
          accessibilityRole=#link
          accessibilityLabel={translate(Lingui.msgTag`Go to ${Lingui.Text(name)}’s profile`)}
          accessibilityHint=""
          onPress={event => {
            UnstableProfileCache.unstableCacheProfileView(queryClient, profile)
            onPress(event)->ignore
          }}
          style={Style.Array([
            RescriptUi.flex1,
            RescriptUi.flexRow,
            RescriptUi.alignCenter,
            RescriptUi.gapSm,
          ])}
        >
          <Avatar.PreviewableAvatar
            size=actorAvatarSize
            profile
            moderation=?{moderation->Option.map(m => Profile.ui(m, "avatar"))}
            kind={PostUi.avatarKind(profile)}
            disableNavigation=true
            hideLiveBadge=true
          />
          <NativeView style={Style.Array([RescriptUi.flex1])}>
            <NativeView style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter])}>
              <RescriptUi.Text
                emoji=true
                numberOfLines=1.0
                style={Style.Array([
                  RescriptUi.flexShrink,
                  RescriptUi.textMd,
                  RescriptUi.fontSemiBold,
                  RescriptUi.leadingSnug,
                  Style.Object(theme.atoms.text),
                ])}
              >
                {React.string(name)}
              </RescriptUi.Text>
              <ProfileBadges profile size=#sm style={Style.Array([RescriptUi.pl2xs])} />
            </NativeView>
            {secondLine}
          </NativeView>
        </NativePressable.NavigationLink>
        <FollowButtonView profile logContext=#NotificationExpandedProfileCard />
      </NativeView.Interactive>
    </Root.SuppressHoverProvider>
  }
}

let \"ActorListItem" = ActorListItemView.make

module ActorListView = {
  @react.component
  let make = (~actors: array<Profile.view>, ~starterPack: option<pack>=?, ~children=?) => {
    let reducedMotion = Reanimated.useReducedMotion()
    let length = Array.length(actors)
    let (prevLength, setPrevLength) = ReactState.useIntState(length)
    let (batchStart, setBatchStart) = ReactState.useIntState(0)
    if length !== prevLength {
      setPrevLength(length)
      setBatchStart(prevLength)
    }
    <NativeView>
      {actors
      ->Array.mapWithIndex((actor, index) => {
        let step = min(max(index - batchStart, 0), maxStaggeredRows)
        <Reanimated.EnteringOnlyChildrenView
          key={Profile.did(actor)}
          entering={reducedMotion
            ? Nullable.undefined
            : Nullable.make(
                Reanimated.fadeIn
                ->Reanimated.duration(rowFadeDuration)
                ->Reanimated.delay(Int.toFloat(step) * rowStagger),
              )}
        >
          <ActorListItemView profile=actor starterPack=?starterPack />
        </Reanimated.EnteringOnlyChildrenView>
      })
      ->React.array}
      {children->Option.getOr(ReactElements.undefined)}
    </NativeView>
  }
}

let \"ActorList" = ActorListView.make

module ShowMoreAction = {
  type props = {
    label: string,
    accessibilityHint: string,
    @as("aria-busy") ariaBusy: bool,
    disabled: bool,
    hitSlop: NativeEvents.hitSlop,
    onPress: unit => unit,
    style: Style.t,
    children: RescriptUi.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Loader = {
  type props = {size: [#xs], style: Style.t}
  @module("#/components/Loader") external make: React.component<props> = "Loader"
}

module ShowMoreActorsView = {
  @react.component
  let make = (~isLoading, ~onPress) => {
    let theme = RescriptUi.useTheme()
    let {translate} = Lingui.useLingui()
    <ShowMoreAction
      label={translate(Lingui.msgTag`Show more`)}
      accessibilityHint={translate(Lingui.msgTag`Loads more people into this list`)}
      ariaBusy=isLoading
      disabled=isLoading
      hitSlop=RescriptUi.hitSlop10
      onPress
      style={Style.Array([
        RescriptUi.selfStart,
        RescriptUi.gapXs,
        RescriptUi.ptXs,
        RescriptUi.mbSm,
        Style.Object(dict{"marginLeft": JsValue.toUnknown(actorListInset)}),
      ])}
    >
      {({hovered, pressed}) => <>
        {isLoading
          ? <Loader
              size=#xs style={Style.Array([Style.Object(theme.atoms.text_contrast_medium)])}
            />
          : ReactElements.falseNode}
        <RescriptUi.Text
          style={Style.Array([
            RescriptUi.textMd,
            RescriptUi.fontSemiBold,
            RescriptUi.leadingSnug,
            Style.Object(isLoading ? theme.atoms.text_contrast_medium : theme.atoms.text_link),
            (hovered || pressed) && !isLoading ? RescriptUi.underline : Style.False,
          ])}
        >
          {Lingui.trans(Lingui.msgTag`Show more`)}
        </RescriptUi.Text>
      </>}
    </ShowMoreAction>
  }
}

let \"ShowMoreActorsButton" = ShowMoreActorsView.make
