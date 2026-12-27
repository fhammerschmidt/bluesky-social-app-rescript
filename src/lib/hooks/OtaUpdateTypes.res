type api = {
  tryApplyUpdate: (string, Nullable.t<string>) => promise<unit>,
  checkForUpdates: unit => promise<unit>,
  restoreDefaultChannel: unit => promise<unit>,
  isCurrentlyRunningPullRequestDeployment: option<bool>,
  isCurrentlyRunningNonStandardChannel: bool,
  currentChannel: option<string>,
  defaultChannel: string,
  pending: bool,
}
