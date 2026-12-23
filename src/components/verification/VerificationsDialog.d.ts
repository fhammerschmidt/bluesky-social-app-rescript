import type * as Dialog from '#/components/Dialog'
import {type FullVerificationState} from '#/components/verification/verificationState'
import type * as bsky from '#/types/bsky'
export {useDialogControl} from '#/components/Dialog'
export function VerificationsDialog(props: {
  control: Dialog.DialogControlProps
  profile: bsky.profile.AnyProfileView
  verificationState: FullVerificationState
}): React.ReactElement
