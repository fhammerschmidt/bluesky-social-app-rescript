type props = {profile: Bindings.ProfileModeration.view, width: float, alwaysShow?: bool}

type buttonProps = {
  profile: Bindings.ProfileModeration.view,
  width: float,
  hitSlop: RescriptUi.hitSlop,
}

let isBotAccount: Bindings.ProfileModeration.view => bool
let \"BotBadge": React.component<props>
let \"BotBadgeButton": React.component<buttonProps>

let make: React.component<props>
