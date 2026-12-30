import {type AgeAssuranceRedirectDialogState} from '#/components/ageAssurance/AgeAssuranceRedirectDialog'
import {type AtmosphereFirstActionSubject} from '#/components/atmosphere/dialogs/AtmosphereFirstActionWelcomeDialog'
import {type DialogControlProps} from '#/components/Dialog/types'
import {type Screen} from '#/components/dialogs/EmailDialog/EmailDialogTypes'
import {
  type ReportDialogProps,
  type ReportSubject,
} from '#/components/moderation/ReportDialog/types'
export type StatefulControl<T> = {
  control: DialogControlProps
  open: (value: T) => void
  clear: () => void
  value: T | undefined
}
type ControlsContext = {
  mutedWordsDialogControl: DialogControlProps
  signinDialogControl: DialogControlProps
  inAppBrowserConsentControl: StatefulControl<string>
  emailDialogControl: StatefulControl<Screen>
  linkWarningDialogControl: StatefulControl<{
    href: string
    displayText: string
    share?: boolean
  }>
  ageAssuranceRedirectDialogControl: StatefulControl<AgeAssuranceRedirectDialogState>
  reportDialogControl: StatefulControl<{
    subject: ReportSubject
    onAfterSubmit?: ReportDialogProps['onAfterSubmit']
  }>
  atmosphereFirstActionWelcomeDialogControl: StatefulControl<AtmosphereFirstActionSubject>
}
export function useGlobalDialogsControlContext(): ControlsContext
export function useEmailDialogControl(): StatefulControl<Screen>
export function Provider(props: React.PropsWithChildren): React.ReactNode
export function useStatefulDialogControl<T>(
  initialValue?: T,
): StatefulControl<T>
