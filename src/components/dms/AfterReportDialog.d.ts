import {type DialogControlProps} from '#/components/Dialog'
export const AfterReportDialog: React.NamedExoticComponent<{
  control: DialogControlProps
  params: {convoId: string; did: string}
  currentScreen: 'list' | 'conversation'
  onClose?: () => void
}>
