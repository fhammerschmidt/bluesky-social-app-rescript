import {type PropsWithChildren} from 'react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, renderHook, waitFor} from '@testing-library/react-native'

import {com} from '#/lexicons'
import {useUpdateActorDeclaration} from './actorDeclaration'

const mockCall = jest.fn()
const mockLog = jest.fn()
const mockAccount = {did: 'did:plc:a'}

jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
  usePdsClient: () => ({call: mockCall}),
}))
jest.mock('#/state/queries/profile', () => ({
  RQKEY: (did: string) => ['profile', did],
}))
jest.mock('#/alf', () => ({
  platform: ({default: value}: {default: string}) => value,
}))
jest.mock('#/logger', () => ({
  logger: {error: (error: unknown) => mockLog(error)},
}))

it('preserves independent chat preferences and aligns optimistic cache with the exact written record', async () => {
  const queryClient = new QueryClient()
  const key = ['profile', mockAccount.did]
  const profile = {
    did: mockAccount.did,
    associated: {labeler: false, chat: {allowIncoming: 'all', extra: 'kept'}},
  }
  queryClient.setQueryData(key, profile)
  const success = jest.fn()
  const error = jest.fn()
  const wrapper = ({children}: PropsWithChildren) => (
    <QueryClientProvider client={queryClient}>{children}</QueryClientProvider>
  )
  const hook = renderHook(
    () => useUpdateActorDeclaration({onSuccess: success, onError: error}),
    {wrapper},
  )
  const result = {uri: 'uri', cid: 'cid'}
  mockCall.mockResolvedValueOnce(result)
  try {
    await act(async () => {
      expect(
        await hook.result.current.mutateAsync({allowGroupInvites: 'none'}),
      ).toBe(result)
    })
    expect(mockCall).toHaveBeenLastCalledWith(com.atproto.repo.putRecord, {
      repo: mockAccount.did,
      collection: 'chat.bsky.actor.declaration',
      rkey: 'self',
      record: {
        $type: 'chat.bsky.actor.declaration',
        allowIncoming: 'all',
        allowGroupInvites: 'none',
      },
    })
    expect(queryClient.getQueryData(key)).toEqual({
      ...profile,
      associated: {
        ...profile.associated,
        chat: {...profile.associated.chat, allowGroupInvites: 'none'},
      },
    })
    expect(profile.associated.chat).toEqual({
      allowIncoming: 'all',
      extra: 'kept',
    })
    expect(success).toHaveBeenCalledTimes(1)
    const raw = new Error('test failure')
    mockCall.mockRejectedValueOnce(raw)
    await act(async () => {
      await expect(
        hook.result.current.mutateAsync({allowIncoming: 'following'}),
      ).rejects.toBe(raw)
    })
    await waitFor(() => {
      expect(mockLog).toHaveBeenCalledWith(raw)
      expect(error).toHaveBeenCalledWith(raw)
      expect(queryClient.getQueryState(key)?.isInvalidated).toBe(true)
    })
  } finally {
    hook.unmount()
    queryClient.clear()
  }
})
