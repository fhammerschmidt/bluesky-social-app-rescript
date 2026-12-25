type props = {profile: ProfileModeration.view, width: float, alwaysShow?: bool}

type buttonProps = {
  profile: ProfileModeration.view,
  width: float,
  hitSlop: RescriptUi.hitSlop,
}

let isBotAccount: ProfileModeration.view => bool
let \"BotBadge": React.component<props>
let \"BotBadgeButton": React.component<buttonProps>

let make: React.component<props>
