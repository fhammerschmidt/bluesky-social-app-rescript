// Preserve the sequential original async turns and arbitrary rejection values.
// The second viewer-state read intentionally happens after the first await.
export async function unsubscribeHiddenList({
  setProcessing,
  isMuted,
  isBlocked,
  unmute,
  unblock,
  unmuteFailure,
  unblockFailure,
  success,
}: {
  setProcessing: (value: boolean) => void
  isMuted: () => boolean
  isBlocked: () => boolean
  unmute: () => Promise<unknown>
  unblock: () => Promise<unknown>
  unmuteFailure: (error: unknown) => void
  unblockFailure: (error: unknown) => void
  success: () => void
}) {
  setProcessing(true)
  if (isMuted()) {
    try {
      await unmute()
    } catch (error) {
      setProcessing(false)
      unmuteFailure(error)
      return
    }
  }
  if (isBlocked()) {
    try {
      await unblock()
    } catch (error) {
      setProcessing(false)
      unblockFailure(error)
      return
    }
  }
  success()
  setProcessing(false)
}
