import {createElement, type ReactNode} from 'react'
import {Linking} from 'react-native'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {renderHook, waitFor} from '@testing-library/react-native'

import {useInstalledSharePlatforms} from './useInstalledSharePlatforms'

jest.mock('#/env', () => ({IS_IOS: true, IS_ANDROID: false}))
jest.mock('@bsky.app/expo-bluesky-swiss-army', () => ({
  Share: {getInstalledPackages: jest.fn()},
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: {did: 'did:plc:owner'}}),
}))
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfileQuery: () => ({
    data: {
      associated: {
        germ: {messageMeUrl: 'https://example.test/germ', showButtonTo: 'none'},
      },
    },
  }),
}))

test('installed-app discovery is enabled on demand and the actual query cache drops its result when the sheet unmounts', async () => {
  const canOpen = jest
    .spyOn(Linking, 'canOpenURL')
    .mockImplementation(url => Promise.resolve(url === 'sms://'))
  const client = new QueryClient({defaultOptions: {queries: {retry: false}}})
  const wrapper = ({children}: {children: ReactNode}) =>
    createElement(QueryClientProvider, {client}, children)
  const query = renderHook(
    (enabled: boolean) => useInstalledSharePlatforms({enabled}),
    {initialProps: false, wrapper},
  )
  expect(query.result.current).toBeUndefined()
  expect(canOpen).not.toHaveBeenCalled()
  query.rerender(true)
  await waitFor(() =>
    expect(query.result.current).toEqual(['messages', 'germ']),
  )
  expect(client.getQueryCache().getAll()).toHaveLength(1)
  query.unmount()
  await waitFor(() => expect(client.getQueryCache().getAll()).toHaveLength(0))
  client.clear()
  canOpen.mockRestore()
})
