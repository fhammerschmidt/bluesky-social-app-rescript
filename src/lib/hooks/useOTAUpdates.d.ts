export function useOTAUpdates(): void
export function useOTAUpdateRecovery(): void
export function useApplyPullRequestOTAUpdate(): {
  tryApplyUpdate(
    channel: string,
    declaredAppVersion?: string | null,
  ): Promise<void>
  checkForUpdates(): Promise<void>
  restoreDefaultChannel(): Promise<void>
  isCurrentlyRunningPullRequestDeployment: boolean | undefined
  isCurrentlyRunningNonStandardChannel: boolean
  currentChannel: string | undefined
  defaultChannel: string
  pending: boolean
}
