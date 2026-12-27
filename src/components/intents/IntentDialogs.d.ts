import {type DialogControlProps} from '#/components/Dialog'
interface Context {
  verifyEmailDialogControl: DialogControlProps
  verifyEmailState: {code: string} | undefined
  setVerifyEmailState: (state: {code: string} | undefined) => void
  groupChatJoinDialogControl: DialogControlProps
  groupChatJoinState: {code: string} | undefined
  setGroupChatJoinState: (state: {code: string} | undefined) => void
}
export function useIntentDialogs(): Context
export function Provider(props: {children: React.ReactNode}): React.ReactElement
