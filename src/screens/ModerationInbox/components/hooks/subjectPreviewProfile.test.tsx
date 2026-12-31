import {type ModerationOpts} from '@bsky/sdk/moderation'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {renderHook} from '@testing-library/react-native'

import {useSubjectPreviewProfile} from './useSubjectPreviewProfile'

let mockOpts: ModerationOpts | undefined
let mockQuery: {data?: unknown; isPending: boolean; marker: object}
const mockUseProfileQuery = jest.fn()
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfileQuery: (arg: unknown) => {
    mockUseProfileQuery(arg)
    return mockQuery
  },
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockOpts,
}))
const opts: ModerationOpts = {
  userDid: 'did:plc:reporter',
  prefs: {
    adultContentEnabled: false,
    labels: {},
    labelers: [],
    mutedWords: [],
    hiddenPosts: [],
  },
}
const profile = {
  did: 'did:plc:abcdefghijklmnopqrstuvwx',
  handle: 'alice.example',
  displayName: 'Alice',
  viewer: {},
  labels: [],
}
const i18n = setupI18n({locale: 'de', messages: {de: {AeXO77: 'Konto'}}})
const Wrapper = ({children}: {children: React.ReactNode}) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
it('retains query/profile identities and localizes the missing account fallback', () => {
  mockQuery = {isPending: true, marker: {}}
  mockOpts = undefined
  const initial = renderHook(() => useSubjectPreviewProfile(), {
    wrapper: Wrapper,
  })
  expect(initial.result.current.query).toBe(mockQuery)
  expect(initial.result.current.name).toBe('Konto')
  expect(initial.result.current.handle).toBeUndefined()
  expect(mockUseProfileQuery).toHaveBeenLastCalledWith({did: undefined})
  initial.unmount()
  mockQuery = {data: profile, isPending: false, marker: {}}
  mockOpts = opts
  const loaded = renderHook(() => useSubjectPreviewProfile(profile.did), {
    wrapper: Wrapper,
  })
  expect(loaded.result.current.query).toBe(mockQuery)
  expect(loaded.result.current.profile).toBe(profile)
  expect(loaded.result.current.opts).toBe(opts)
  expect(loaded.result.current.name).toBe('Alice')
  expect(loaded.result.current.handle).toContain('@alice.example')
  expect(mockUseProfileQuery).toHaveBeenLastCalledWith({did: profile.did})
  loaded.unmount()
})
