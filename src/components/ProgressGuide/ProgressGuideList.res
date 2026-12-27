module Style = NativeStyle

let totalAvatars = 10
type followsPage = {follows: array<ProfileModeration.view>}
type followsOptions = {limit: float}

@module("#/state/queries/profile-follows")
external useProfileFollowsQuery: (
  option<string>,
  followsOptions,
) => ReactQuery.infiniteQueryResult<followsPage> = "useProfileFollowsQuery"

module DismissButton = {
  type props = {
    variant: [#ghost],
    size: [#tiny],
    color: [#secondary],
    shape: [#round],
    label: string,
    onPress: unit => unit,
    style: Style.t,
    children: React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module StackedAvatars = {
  type props = {follows?: array<ProfileModeration.view>}

  @react.componentWithProps
  let make = ({?follows}: props) => {
    let theme = RescriptUi.useTheme()
    let (containerWidth, setContainerWidth) = ReactState.useFloatState(0.)
    let onLayout = (event: NativeEvents.sizeEvent) =>
      setContainerWidth(event.nativeEvent["layout"].width)
    let overlapRatio = 0.22
    let total = Int.toFloat(totalAvatars)
    let visiblePortions = total - overlapRatio * (total - 1.)
    let avatarSize = containerWidth > 0. ? containerWidth / visiblePortions : 0.
    let overlap = avatarSize * overlapRatio
    let iconSize = avatarSize * 0.5
    let followedAvatars =
      follows->Option.mapOr([], avatars => avatars->Array.slice(~start=0, ~end=totalAvatars))
    let remainingSlots = totalAvatars - followedAvatars->Array.length
    <NativeView.LayoutWithStyle
      style={Style.Array([RescriptUi.flexRow, RescriptUi.flex1])} onLayout
    >
      {if containerWidth > 0. {
        <>
          {followedAvatars
          ->Array.mapWithIndex((profile, index) =>
            <NativeView.Styled
              key={ProfileModeration.did(profile)}
              style={Style.Array([
                RescriptUi.roundedFull,
                RescriptUi.border,
                Style.Object(theme.atoms.border_contrast_low),
                Style.Object(
                  dict{
                    "marginLeft": JsValue.toUnknown(index === 0 ? 0. : -overlap),
                    "zIndex": JsValue.toUnknown(totalAvatars - index),
                  },
                ),
              ])}
            >
              <UserAvatar
                kind=#user
                size={avatarSize - 2.}
                avatar=?{ReactElements.optionalNullProp(ProfileModeration.avatar(profile))}
                noBorder=true
              />
            </NativeView.Styled>
          )
          ->React.array}
          {JsArray.fromLengthWithIndex({length: Int.toFloat(remainingSlots)}, (_, index) =>
            <NativeView.Styled
              key={`placeholder-${Int.toString(index)}`}
              style={Style.Array([
                RescriptUi.alignCenter,
                RescriptUi.justifyCenter,
                RescriptUi.roundedFull,
                Style.Object(RescriptUi.bgContrast300(theme.atoms)),
                RescriptUi.border,
                Style.Object(theme.atoms.border_contrast_low),
                Style.Object(
                  dict{
                    "width": JsValue.toUnknown(avatarSize),
                    "height": JsValue.toUnknown(avatarSize),
                    "marginLeft": JsValue.toUnknown(
                      followedAvatars->Array.length === 0 && index === 0 ? 0. : -overlap,
                    ),
                    "zIndex": JsValue.toUnknown(
                      totalAvatars - followedAvatars->Array.length - index,
                    ),
                  },
                ),
              ])}
            >
              {React.jsx(
                SvgIconPerson.\"Person_Filled_Corner2_Rounded",
                dict{
                  "width": JsValue.toUnknown(iconSize),
                  "height": JsValue.toUnknown(iconSize),
                  "fill": JsValue.toUnknown(
                    RescriptUi.backgroundColor(RescriptUi.bgContrast50(theme.atoms)),
                  ),
                },
              )}
            </NativeView.Styled>
          )->React.array}
        </>
      } else {
        React.null
      }}
    </NativeView.LayoutWithStyle>
  }
}

type props = {style?: Style.t}

@react.componentWithProps
let make = ({?style}: props) => {
  let theme = RescriptUi.useTheme()
  let {translate} = Lingui.useLingui()
  let {gtPhone} = RescriptUi.useBreakpoints()
  let {rightNavVisible} = LiveEventBannerUi.useLayoutBreakpoints()
  let {currentAccount} = SessionAccount.useSession()
  let followGuide = ProgressGuide.useProgressGuide(#"follow-10")
  let followAndLikeGuide = ProgressGuide.useProgressGuide(#"like-10-and-follow-7")
  let guide = switch followGuide {
  | Some(_) => followGuide
  | None => followAndLikeGuide
  }
  let {endProgressGuide} = ProgressGuide.useProgressGuideControls()
  let {data: follows} = useProfileFollowsQuery(
    currentAccount->Option.map(account => account.SessionAccount.did),
    {limit: totalAvatars->Int.toFloat},
  )
  let followedProfiles = {
    let? Some(data) = Nullable.toOption(follows)
    let? Some(page) = data.pages->Array.get(0)
    Some(page.follows)
  }
  let actualFollowsCount = followedProfiles->Option.mapOr(0, Array.length)
  let shouldEndGuide = followGuide->Option.isSome && actualFollowsCount >= totalAvatars
  React.useEffect2(() => {
    if shouldEndGuide {
      endProgressGuide()
    }
    None
  }, (shouldEndGuide, endProgressGuide))
  let inlineLayout = gtPhone && !rightNavVisible
  switch guide {
  | Some(guide) if !shouldEndGuide =>
    <NativeView.Styled
      style={Style.Array([
        RescriptUi.flexCol,
        RescriptUi.gapMd,
        RescriptUi.roundedMd,
        Style.Object(RescriptUi.bgContrast50(theme.atoms)),
        RescriptUi.pLg,
        style->Option.getOr(Style.Undefined),
      ])}
    >
      <NativeView.Styled
        style={Style.Array([RescriptUi.flexRow, RescriptUi.alignCenter, RescriptUi.justifyBetween])}
      >
        <RescriptUi.Text
          style={Style.Array([
            Style.Object(theme.atoms.text),
            RescriptUi.fontSemiBold,
            RescriptUi.textMd,
          ])}
        >
          {Lingui.trans(Lingui.msgTag`Follow 10 people to get started`)}
        </RescriptUi.Text>
        <DismissButton
          variant=#ghost
          size=#tiny
          color=#secondary
          shape=#round
          label={translate(Lingui.msgTag`Dismiss getting started guide`)}
          onPress=endProgressGuide
          style={Style.Array([
            RescriptUi.bgTransparent,
            Style.Object(
              dict{"marginTop": JsValue.toUnknown(-6), "marginRight": JsValue.toUnknown(-6)},
            ),
          ])}
        >
          <BadgeUi.SizedButtonIcon
            icon={SvgIconTimes.\"TimesLarge_Stroke2_Corner0_Rounded"} size=#xs
          />
        </DismissButton>
      </NativeView.Styled>
      {switch ProgressGuide.kind(guide) {
      | FollowOnly =>
        <NativeView.Styled
          style={Style.Array([
            inlineLayout
              ? Style.Array([
                  RescriptUi.flexRow,
                  RescriptUi.flexWrap,
                  RescriptUi.alignCenter,
                  RescriptUi.justifyBetween,
                  RescriptUi.gapSm,
                ])
              : Style.Array([RescriptUi.flexCol, RescriptUi.gapMd]),
          ])}
        >
          <StackedAvatars follows=?followedProfiles />
          <FollowDialog guide showArrow=inlineLayout />
        </NativeView.Styled>
      | LikeAndFollow =>
        <>
          <Task
            current={ProgressGuide.numLikes(guide) + 1.}
            total=11.
            title={translate(Lingui.msgTag`Like 10 posts`)}
            subtitle={translate(Lingui.msgTag`Teach our algorithm what you like`)}
          />
          <Task
            current={ProgressGuide.numFollows(guide) + 1.}
            total=8.
            title={translate(Lingui.msgTag`Follow 7 accounts`)}
            subtitle={translate(Lingui.msgTag`Bluesky is better with friends!`)}
          />
        </>
      | Other => React.null
      }}
    </NativeView.Styled>
  | _ => React.null
  }
}

let \"ProgressGuideList" = make
