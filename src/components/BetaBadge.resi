type props = {profile: Bindings.ProfileModeration.view, width: float, padding: float}

type buttonProps = {
  profile: Bindings.ProfileModeration.view,
  width: float,
  padding: float,
  hitSlop: RescriptUi.hitSlop,
}

let useIsBetaBadgeVisible: Bindings.ProfileModeration.view => bool
let \"BetaBadge": React.component<props>
let \"BetaBadgeButton": React.component<buttonProps>
