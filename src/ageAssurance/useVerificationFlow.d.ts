import {type DialogControlProps} from '#/components/Dialog'

export function useAgeAssuranceVerificationFlow(input: {
  initDialogControl: DialogControlProps
}): {
  onPressVerify: () => Promise<void>
  openInitDialog: () => void
  isVerifying: boolean
  verifyCta: string
  deviceSignalsFailed: boolean
}
