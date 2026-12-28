module Style = NativeStyle
module Like = UseAtmosphereLike

type icon = React.component<dict<unknown>>
type config = {icon: icon, activeIcon: icon, iconMotion: ActionButton.motion}
let easing = "cubic-bezier(0.4, 0, 0.2, 1)"

let favorite = {
  icon: SvgIconHeart2.\"Heart2_Stroke2_Corner0_Rounded",
  activeIcon: SvgIconHeart2.\"Heart2_Filled_Stroke2_Corner0_Rounded",
  iconMotion: {
    rest: Style.optionalProp(
      RescriptUi.web(
        Style.Object(
          dict{
            "transitionProperty": JsValue.toUnknown("transform"),
            "transitionDuration": JsValue.toUnknown("200ms"),
            "transitionTimingFunction": JsValue.toUnknown(easing),
          },
        ),
      ),
    ),
    hovered: Some(Style.Object(dict{"transform": JsValue.toUnknown([dict{"scale": 1.15}])})),
  },
}

let recommend = {
  icon: SvgIconSparkle.\"Sparkle_Stroke2_Corner0_Rounded",
  activeIcon: SvgIconSparkle.\"Sparkle_Stroke2_Corner0_Rounded_Filled",
  iconMotion: {
    rest: None,
    hovered: Style.optionalProp(
      RescriptUi.web(
        Style.Object(
          dict{
            "transform": JsValue.toUnknown([dict{"rotate": "360deg"}]),
            "transitionProperty": JsValue.toUnknown("transform"),
            "transitionDuration": JsValue.toUnknown("600ms"),
            "transitionTimingFunction": JsValue.toUnknown(easing),
          },
        ),
      ),
    ),
  },
}

module Tooltip = {
  type props = {label: string, color: [#subtle], children: React.element}
  @module("#/components/HoverTooltip") external make: React.component<props> = "HoverTooltip"
}

let useKnownLikers = (view: Like.view, leadingProfiles) => {
  let moderationOpts = ListQueryContext.useModerationOptsOption()
  let currentAccount = BadgeUi.currentAccount(BadgeUi.useSession())
  let did = currentAccount->Option.map(account => account.did)
  let seen = Set.make()
  let known = view.viewer->Nullable.toOption->Option.flatMap(v => v.knownLikers)->Option.getOr([])
  let moderated = known->Array.filter(profile =>
    switch moderationOpts {
    | Some(opts) => !AtmosphereModeration.isActorHidden(profile, opts)
    | None => false
    }
  )
  Array.concat(leadingProfiles, moderated)->Array.filter(profile => {
    let profileDid = ProfileModeration.did(profile)
    if did === Some(profileDid) || seen->Set.has(profileDid) {
      false
    } else {
      seen->Set.add(profileDid)
      true
    }
  })
}

type labels = {countLabel: string, action: string, tooltip: string}

@inline(never)
let labels = (l, kind, isLiked, likeCount, count): labels =>
  switch kind {
  | #favorite =>
    let tooltip = if isLiked {
      l(
        Lingui.msg({
          message: "Un-favorite",
          context: "tooltip",
          comment: "Tooltip shown when hovering the heart button on a photo gallery the viewer already favorited. Un-favoriting is like unliking a post. Keep it short; it names the action, not its state.",
        }),
      )
    } else {
      l(
        Lingui.msg({
          message: "Favorite",
          context: "tooltip",
          comment: "Tooltip shown when hovering the heart button on a photo gallery. Favoriting is like liking a post. Keep it short; it names the action, not its state.",
        }),
      )
    }
    let countLabel = l(
      Lingui.msg({
        message: Lingui.pluralText(
          likeCount,
          {one: `${count} favorite`, other: `${count} favorites`},
        ),
        comment: "Number of people who favorited (liked) a photo gallery, read out by screen readers. {count} is already formatted.",
      }),
    )
    let action = if isLiked {
      l(
        Lingui.msg({
          message: "Remove your favorite",
          comment: "Accessibility label for a button that unfavorites (unlikes) a photo gallery",
        }),
      )
    } else {
      l(Lingui.msg({message: "Favorite", comment: "Button that favorites (likes) a photo gallery"}))
    }
    {tooltip, countLabel, action}
  | #recommend =>
    let tooltip = if isLiked {
      l(
        Lingui.msg({
          message: "Un-recommend",
          context: "tooltip",
          comment: "Tooltip shown when hovering the sparkle button on an article the viewer already recommended. Un-recommending is like unliking a post. Keep it short; it names the action, not its state.",
        }),
      )
    } else {
      l(
        Lingui.msg({
          message: "Recommend",
          context: "tooltip",
          comment: "Tooltip shown when hovering the sparkle button on an article. Recommending is like liking a post. Keep it short; it names the action, not its state.",
        }),
      )
    }
    let countLabel = l(
      Lingui.msg({
        message: Lingui.pluralText(
          likeCount,
          {one: `${count} recommendation`, other: `${count} recommendations`},
        ),
        comment: "Number of people who recommended (liked) an article, read out by screen readers. {count} is already formatted.",
      }),
    )
    let action = isLiked
      ? l(Lingui.msgTag`Remove your recommendation`)
      : l(Lingui.msg({message: "Recommend", comment: "Button that recommends (likes) an article"}))
    {tooltip, countLabel, action}
  }

@tag("kind")
type props =
  | @as("recommend")
  Recommend({
      view: AtmosphereContent.articleView,
      testID?: string,
      leadingProfiles?: array<ProfileModeration.view>,
    })
  | @as("favorite")
  Favorite({
      view: AtmosphereContent.galleryView,
      testID?: string,
      leadingProfiles?: array<ProfileModeration.view>,
    })

@react.componentWithProps
let make = (props: props) => {
  let {translate, i18n} = Lingui.useLingui()
  let (view, kind, subject, testID, leadingProfiles, config) = switch props {
  | Recommend({view, ?testID, ?leadingProfiles}) => (
      Like.articleView(view),
      #recommend,
      AtmosphereWelcomeState.Recommend({view: view}),
      testID,
      leadingProfiles,
      recommend,
    )
  | Favorite({view, ?testID, ?leadingProfiles}) => (
      Like.galleryView(view),
      #favorite,
      AtmosphereWelcomeState.Favorite({view: view}),
      testID,
      leadingProfiles,
      favorite,
    )
  }
  let {canLike, isLiked, likeCount, toggle} = Like.useAtmosphereLike(
    view,
    kind :> Like.kind,
    #card,
    {subject: Some(subject)},
  )
  let knownLikers = useKnownLikers(view, leadingProfiles->Option.getOr([]))
  let count = Format.formatCount(i18n, likeCount)
  let {countLabel, action, tooltip} = labels(translate, kind, isLiked, likeCount, count)
  let pill =
    <>
      <ActionButton.IconView
        icon={isLiked ? config.activeIcon : config.icon} motion=config.iconMotion
      />
      {likeCount > 0.0
        ? <ActionButton.CountView>{count}</ActionButton.CountView>
        : ReactElements.falseNode}
      <ActionButton.Faces
        profiles=knownLikers
        count=?{view.viewer->Nullable.toOption->Option.flatMap(v => v.knownLikerCount)}
      />
    </>
  if !canLike {
    <ActionButton.RootView label=countLabel active=isLiked>{pill}</ActionButton.RootView>
  } else {
    <Tooltip label=tooltip color=#subtle>
      <ActionButton.RootView
        testID=?testID
        label={translate(
          Lingui.msg({
            message: `${action}, ${countLabel}`,
            comment: "Accessibility label for a like button, e.g. “Favorite, 3 favorites” or “Recommend, 3 recommendations”. Both parts are already translated.",
          }),
        )}
        active=isLiked
        onPress={_ => toggle()}
        style={Style.Object(dict{"marginLeft": JsValue.toUnknown(-3.0)})}
      >
        {pill}
      </ActionButton.RootView>
    </Tooltip>
  }
}

let \"LikeButton" = make
