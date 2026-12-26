import {type PropsWithChildren} from 'react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, renderHook, waitFor} from '@testing-library/react-native'

import {app, chat} from '#/lexicons'
import {
  useChatNotificationSettingsQuery,
  useNotificationSettingsQuery,
  useNotificationSettingsUpdateMutation,
} from '../notificationSettingsQuery'

const mockApp = {call: jest.fn()}
const mockChat = {call: jest.fn()}

jest.mock('#/state/session', () => ({
  useAppviewClient: () => mockApp,
  useChatClient: () => mockChat,
}))
jest.mock('#/components/Toast', () => ({show: jest.fn()}))
jest.mock('#/logger', () => ({logger: {error: jest.fn()}}))

it('fetches app and chat independently and splits combined optimistic updates', async () => {
  const client = new QueryClient({defaultOptions: {queries: {retry: false}}})
  const preference = {push: true, list: false, include: 'all' as const}
  const appPreferences = {
    like: preference,
    chat: {push: false, include: 'all'},
    extension: 'kept',
  }
  const chatPreferences = {
    chat: {push: true, include: 'all'},
    chatRequest: {push: false, include: 'all'},
    extension: 'ignored',
  }
  let finishUpdate!: () => void
  mockApp.call
    .mockResolvedValueOnce({preferences: appPreferences})
    .mockImplementationOnce(
      () =>
        new Promise<void>(resolve => {
          finishUpdate = resolve
        }),
    )
  mockChat.call
    .mockResolvedValueOnce({preferences: chatPreferences})
    .mockResolvedValueOnce(undefined)
  const wrapper = ({children}: PropsWithChildren) => (
    <QueryClientProvider client={client}>{children}</QueryClientProvider>
  )
  const hook = renderHook(
    () => ({
      app: useNotificationSettingsQuery(),
      chat: useChatNotificationSettingsQuery(),
      update: useNotificationSettingsUpdateMutation(),
    }),
    {wrapper},
  )
  try {
    await waitFor(() => {
      expect(hook.result.current.app.isSuccess).toBe(true)
      expect(hook.result.current.chat.isSuccess).toBe(true)
    })
    expect(mockApp.call).toHaveBeenNthCalledWith(
      1,
      app.bsky.notification.getPreferences,
    )
    expect(mockChat.call).toHaveBeenNthCalledWith(
      1,
      chat.bsky.notification.getPreferences,
    )
    expect(hook.result.current.app.data).toEqual({
      like: preference,
      extension: 'kept',
    })
    expect(hook.result.current.chat.data).toEqual({
      chat: chatPreferences.chat,
      chatRequest: chatPreferences.chatRequest,
    })
    let pending!: Promise<void>
    await act(async () => {
      pending = hook.result.current.update.mutateAsync({
        like: {...preference, list: true},
        chat: {push: false, include: 'all'},
      })
      await Promise.resolve()
    })
    await waitFor(() => {
      expect(mockApp.call).toHaveBeenNthCalledWith(
        2,
        app.bsky.notification.putPreferencesV2,
        {like: {...preference, list: true}},
      )
      expect(mockChat.call).toHaveBeenNthCalledWith(
        2,
        chat.bsky.notification.putPreferences,
        {chat: {push: false, include: 'all'}},
      )
      expect(client.getQueryData(['notification-settings', 'app'])).toEqual({
        like: {...preference, list: true},
        extension: 'kept',
      })
      expect(client.getQueryData(['notification-settings', 'chat'])).toEqual({
        chat: {push: false, include: 'all'},
        chatRequest: chatPreferences.chatRequest,
      })
    })
    await act(async () => {
      finishUpdate()
      await pending
    })
  } finally {
    hook.unmount()
    client.clear()
  }
})
