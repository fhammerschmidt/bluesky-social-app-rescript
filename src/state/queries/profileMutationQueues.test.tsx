import {type PropsWithChildren} from 'react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, renderHook} from '@testing-library/react-native'

import {castAsShadow} from '#/state/cache/types'
import type * as bsky from '#/types/bsky'
import {
  useProfileBlockMutationQueue,
  useProfileFollowMutationQueue,
  useProfileMuteMutationQueue,
} from './ProfileMutations'

const mockShadow = jest.fn(
  (_client: QueryClient, _did: string, _patch: Record<string, unknown>) => {},
)
const mockSdkCall = jest.fn()
const rawFailure = {message: 'mock mutation failure'}

jest.mock('#/state/cache/profileShadow', () => ({
  updateProfileShadow: (
    client: QueryClient,
    did: string,
    patch: Record<string, unknown>,
  ) => mockShadow(client, did, patch),
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: undefined}),
  usePdsClient: () => ({call: mockSdkCall}),
  useAppviewClient: () => ({call: mockSdkCall}),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => ({metric: jest.fn()})}))
jest.mock('#/analytics/metrics', () => ({toClout: jest.fn()}))
jest.mock('#/state/shell/progressGuide', () => ({
  useProgressGuideControls: () => ({captureAction: jest.fn()}),
}))
jest.mock('#/state/queries/profile-follows', () => ({RQKEY: jest.fn()}))
jest.mock('#/state/queries/post-feed', () => ({
  resetProfilePostsQueries: jest.fn(),
}))
jest.mock('#/state/queries/messages/listConversations', () => ({
  RQKEY_ROOT: 'listConversations',
}))
jest.mock('#/state/queries/myBlockedAccounts', () => ({
  RQKEY: () => ['my-blocked-accounts'],
}))
jest.mock('#/state/queries/myMutedAccounts', () => ({
  RQKEY: () => ['my-muted-accounts'],
}))

const profile = castAsShadow<bsky.profile.AnyProfileView>({
  did: 'did:plc:abcdefghijklmnopqrstuvwx',
  handle: 'example.test',
})

test('queue rollback and clears retain an own undefined shadow field, not a boxed option', async () => {
  const client = new QueryClient({defaultOptions: {mutations: {retry: false}}})
  mockSdkCall.mockRejectedValue(rawFailure)
  const wrapper = ({children}: PropsWithChildren) => (
    <QueryClientProvider client={client}>{children}</QueryClientProvider>
  )
  const hook = renderHook(
    () => ({
      follow: useProfileFollowMutationQueue(profile, 'ProfileCard'),
      block: useProfileBlockMutationQueue(profile),
      mute: useProfileMuteMutationQueue(profile),
    }),
    {wrapper},
  )
  try {
    await act(async () => {
      await hook.result.current.follow[1]()
      await hook.result.current.block[1]()
      await expect(hook.result.current.mute[0]()).rejects.toBe(rawFailure)
    })
    const patches = mockShadow.mock.calls.map(([, , patch]) => patch)
    for (const key of ['followingUri', 'blockingUri', 'muted']) {
      const final = patches
        .filter((patch: object) => Object.hasOwn(patch, key))
        .at(-1)
      expect(final).toBeDefined()
      expect(Object.keys(final!)).toContain(key)
      expect(final![key]).toBeUndefined()
    }
  } finally {
    hook.unmount()
    client.clear()
  }
})
