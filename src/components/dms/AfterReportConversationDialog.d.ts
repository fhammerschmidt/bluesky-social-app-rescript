import {type DialogControlProps} from '#/components/Dialog'
export const AfterReportConversationDialog: React.NamedExoticComponent<{
  control: DialogControlProps
  params: {convoId: string; did: string}
  currentScreen: 'list' | 'conversation'
}>
