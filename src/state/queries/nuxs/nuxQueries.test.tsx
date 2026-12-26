import {type PropsWithChildren} from 'react'
import {removeNuxs, upsertNux} from '@bsky/sdk'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, renderHook} from '@testing-library/react-native'

import {preferencesQueryKey} from '#/state/queries/preferences'
import {Nux, useNux, useNuxs, useResetNuxs, useSaveNux} from './nuxQueries'
import {parseAppNux, serializeAppNux} from './nuxUtil'

const mockCall = jest.fn()
const mockClient = {call: mockCall}
let mockPreferences: {
  data?: {bskyAppState: {nuxs: {id: string; completed: boolean}[]}}
  isSuccess: boolean
  isError: boolean
}
jest.mock('#/state/session', () => ({usePdsClient: () => mockClient}))
jest.mock('#/state/queries/preferences', () => ({
  preferencesQueryKey: ['getPreferences', {}, 1],
  usePreferencesQuery: () => mockPreferences,
}))

it('preserves accepted NUX entries and open own fields', () => {
  const symbol = Symbol('extension')
  const original = {
    id: Nux.NeueTypography,
    completed: true,
    data: '{}',
    [symbol]: 1,
  }
  expect(parseAppNux({...original, id: 'unknown'})).toBeUndefined()
  const parsed = parseAppNux(original)
  expect(parsed).toEqual({...original, data: undefined})
  expect(serializeAppNux(parsed!)).toEqual({...original, data: undefined})
})

it('preserves ready/loading/error results and invalidates after save/reset', async () => {
  const client = new QueryClient()
  const invalidate = jest.spyOn(client, 'invalidateQueries')
  const wrapper = ({children}: PropsWithChildren) => (
    <QueryClientProvider client={client}>{children}</QueryClientProvider>
  )
  const item = {id: Nux.NeueTypography, completed: true, data: undefined}
  mockPreferences = {isSuccess: false, isError: false}
  mockCall.mockResolvedValue(undefined)
  const hook = renderHook(
    () => ({
      all: useNuxs(),
      item: useNux(Nux.NeueTypography),
      save: useSaveNux(),
      reset: useResetNuxs(),
    }),
    {wrapper},
  )
  try {
    expect(hook.result.current.all).toEqual({
      nuxs: undefined,
      status: 'loading',
    })
    mockPreferences = {
      isSuccess: true,
      isError: true,
      data: {bskyAppState: {nuxs: [item]}},
    }
    hook.rerender({})
    expect(hook.result.current.all).toEqual({nuxs: [item], status: 'ready'})
    expect(hook.result.current.item).toEqual({nux: item, status: 'ready'})
    mockPreferences = {isSuccess: false, isError: true}
    hook.rerender({})
    expect(hook.result.current.item).toEqual({nux: undefined, status: 'error'})
    await act(async () => {
      await hook.result.current.save.mutateAsync(item)
      await hook.result.current.reset.mutateAsync([item.id])
    })
    expect(mockCall.mock.calls).toEqual([
      [upsertNux, item],
      [removeNuxs, [item.id]],
    ])
    expect(invalidate.mock.calls).toEqual([
      [{queryKey: preferencesQueryKey}],
      [{queryKey: preferencesQueryKey}],
    ])
  } finally {
    hook.unmount()
    client.clear()
  }
})
