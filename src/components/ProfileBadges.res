module Ui = RescriptUi
module Style = Bindings.NativeStyle
module JsValue = Bindings.JsValue
module Profile = Bindings.ProfileModeration

type size = [#xs | #sm | #md | #lg | #xl]

type props = {
  profile: Profile.view,
  interactive?: bool,
  inline?: bool,
  size: size,
  style: Style.t,
  allowFontScaling?: bool,
}

type verification = {role: [#default | #verifier], showBadge: bool}
type verificationProps = {profile: Profile.view}

@module("#/state/cache/profile-shadow")
external useProfileShadow: Profile.view => Profile.view = "useProfileShadow"

@module("#/components/verification")
external useSimpleVerificationState: verificationProps => verification =
  "useSimpleVerificationState"

@module("#/alf/util/dimensions") external useNativeFontScale: unit => float = "useNativeFontScale"
type fonts = {scaleMultiplier: float}
type alf = {fonts: fonts}
@module("#/alf") external useAlf: unit => alf = "useAlf"

type iconSizes = {verification: float, bot: float, beta: float, padding: float}

let sizes = size =>
  switch size {
  | #xs => {verification: 10.0, bot: 11.0, beta: 8.0, padding: 1.0}
  | #sm => {verification: 12.0, bot: 13.0, beta: 8.0, padding: 2.0}
  | #md => {verification: 14.0, bot: 15.0, beta: 8.0, padding: 3.0}
  | #lg => {verification: 18.0, bot: 19.0, beta: 10.0, padding: 4.0}
  | #xl => {verification: 22.0, bot: 23.0, beta: 12.0, padding: 5.0}
  }

// Inside a Text, nudge the badges 0.75pt down to center on name cap height.
let inlineOffset = 0.75

module VerificationCheck = {
  type props = {verifier: bool, width: float}

  @module("#/components/verification/VerificationCheck")
  external make: React.component<props> = "VerificationCheck"
}

module VerificationCheckButton = {
  type props = {profile: Profile.view, width: float, hitSlop: Ui.hitSlop}

  @module("#/components/verification/VerificationCheckButton")
  external make: React.component<props> = "VerificationCheckButton"
}

let \"ProfileBadges" = React.component((props: props) => {
  let shadowed = useProfileShadow(props.profile)
  let verification = useSimpleVerificationState({profile: props.profile})
  let badgeVisibility = [
    verification.showBadge,
    BetaBadge.useIsBetaBadgeVisible(props.profile),
    BotBadge.isBotAccount(shadowed),
  ]
  let badgeCount = badgeVisibility->Array.filter(v => v)->Array.length
  let nativeScaleMultiplier = useNativeFontScale()
  let {fonts: {scaleMultiplier: alfScaleMultiplier}} = useAlf()
  if badgeCount < 1 {
    React.null
  } else {
    let small = props.size == #xs || props.size == #sm
    let scaleMultiplier =
      props.allowFontScaling->Option.getOr(true) ? nativeScaleMultiplier *. alfScaleMultiplier : 1.0
    let {verification: verificationSize, bot, beta, padding} = sizes(props.size)
    let verificationIconWidth = verificationSize *. scaleMultiplier
    let botIconWidth = bot *. scaleMultiplier
    let betaIconWidth = beta *. scaleMultiplier
    let betaBadgeScaledPadding = padding *. scaleMultiplier
    let gap = small ? Ui.gap2xs : Ui.gapXs
    let padding = gap->Ui.gapValue /. 2.0
    let visibleBadgeIndex = ref(0)
    let hitSlops = badgeVisibility->Array.map(isVisible => {
      if !isVisible {
        Ui.hitSlop20
      } else {
        let index = visibleBadgeIndex.contents
        visibleBadgeIndex := index + 1
        {
          ...Ui.hitSlop20,
          left: index == 0 ? Ui.hitSlop20.left : padding,
          right: index == badgeCount - 1 ? Ui.hitSlop20.right : padding,
        }
      }
    })
    <Bindings.NativeView
      style={Style.Array([
        Ui.flexRow,
        Ui.alignCenter,
        gap,
        props.inline->Option.getOr(false)
          ? Style.Array([
              Ui.px2xs,
              Style.Object(
                dict{
                  "transform": JsValue.toUnknown([{"translateY": inlineOffset *. scaleMultiplier}]),
                },
              ),
            ])
          : Style.False,
        props.style,
      ])}
    >
      {props.interactive->Option.getOr(false)
        ? <>
            <VerificationCheckButton
              profile=shadowed width=verificationIconWidth hitSlop={hitSlops->Array.getUnsafe(0)}
            />
            {React.jsx(
              BetaBadge.\"BetaBadgeButton",
              {
                profile: shadowed,
                width: betaIconWidth,
                padding: betaBadgeScaledPadding,
                hitSlop: hitSlops->Array.getUnsafe(1),
              },
            )}
            {React.jsx(
              BotBadge.\"BotBadgeButton",
              {profile: shadowed, width: botIconWidth, hitSlop: hitSlops->Array.getUnsafe(2)},
            )}
          </>
        : <>
            {verification.showBadge
              ? <VerificationCheck
                  verifier={verification.role == #verifier} width=verificationIconWidth
                />
              : React.null}
            {React.jsx(
              BetaBadge.\"BetaBadge",
              {profile: shadowed, width: betaIconWidth, padding: betaBadgeScaledPadding},
            )}
            {React.jsx(BotBadge.\"BotBadge", {profile: shadowed, width: botIconWidth})}
          </>}
    </Bindings.NativeView>
  }
})

let make = \"ProfileBadges"
