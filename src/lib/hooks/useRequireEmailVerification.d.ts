import {
  type EmailDialogScreenID,
  type Screen,
} from '#/components/dialogs/EmailDialog'

type Config = Omit<Extract<Screen, {id: EmailDialogScreenID.Verify}>, 'id'>

// All actual application actions are zero- or one-argument callbacks returning void.
export function useRequireEmailVerification(): <Args extends [] | [unknown?]>(
  callback: (...args: Args) => void,
  config?: Config,
) => (...args: Args) => void
