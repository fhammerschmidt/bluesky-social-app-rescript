import {CurrentConvoIdProvider} from '#/state/messages/currentConvoId'
import {MessagesEventBusProvider} from '#/state/messages/events/messagesEventBusProvider'
import {ListConvosProvider} from '#/state/queries/messages/listConversations'
import {MessageDraftsProvider} from './message-drafts'

export function MessagesProvider({children}: {children: React.ReactNode}) {
  return (
    <CurrentConvoIdProvider>
      <MessageDraftsProvider>
        <MessagesEventBusProvider>
          <ListConvosProvider>{children}</ListConvosProvider>
        </MessagesEventBusProvider>
      </MessageDraftsProvider>
    </CurrentConvoIdProvider>
  )
}
