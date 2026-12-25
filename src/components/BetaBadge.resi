type props = {profile: ProfileModeration.view, width: float, padding: float}

type buttonProps = {
  profile: ProfileModeration.view,
  width: float,
  padding: float,
  hitSlop: RescriptUi.hitSlop,
}

let useIsBetaBadgeVisible: ProfileModeration.view => bool
let \"BetaBadge": React.component<props>
let \"BetaBadgeButton": React.component<buttonProps>
