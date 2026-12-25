type props = {
  convo: Util.convoWithDetails,
  profile: ProfileModeration.view,
  control?: ConvoUi.menuControl,
  currentScreen: AfterReportUi.screen,
  showMarkAsRead?: bool,
  hideTrigger?: bool,
  blockInfo: ConvoUi.blockInfo,
  style?: NativeStyle.t,
}

let \"ConvoMenu": React.component<props>
