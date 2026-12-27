let useOTAUpdates = () => ()
let useOTAUpdateRecovery = () => ()

let useApplyPullRequestOTAUpdate = (): OtaUpdateTypes.api => {
  tryApplyUpdate: async (_channel, _declaredAppVersion) => (),
  checkForUpdates: async () => (),
  restoreDefaultChannel: async () => (),
  isCurrentlyRunningPullRequestDeployment: Some(false),
  isCurrentlyRunningNonStandardChannel: false,
  currentChannel: Some("web-build"),
  defaultChannel: "web-build",
  pending: false,
}
