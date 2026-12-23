type props = {
  convo: Util.convoWithDetails,
  profile: Bindings.ProfileModeration.view,
  control?: ConvoUi.menuControl,
  currentScreen: AfterReportUi.screen,
  showMarkAsRead?: bool,
  hideTrigger?: bool,
  blockInfo: ConvoUi.blockInfo,
  style?: Bindings.NativeStyle.t,
}

let \"ConvoMenu": React.component<props>
