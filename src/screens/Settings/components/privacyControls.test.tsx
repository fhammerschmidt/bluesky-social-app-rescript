import {type PropsWithChildren, useRef as mockUseRef} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as en} from '#/locale/locales/en/messages'
import {AlgoVisibilityOptOut} from './AlgoVisibilityOptOut'
import {Email2FAToggle} from './Email2FAToggle'
import {PwiOptOut} from './PwiOptOut'

const label = '!no-unauthenticated'
type Label = {val: string}
type Profile = {did: string; labels?: Label[] | null}
type RecordWithLabels = {labels?: unknown; other?: unknown}
type Mutation = {
  profile: Profile
  updates: (existing: RecordWithLabels) => RecordWithLabels
  checkCommitted: (profile?: Profile | null) => boolean
}
let mockProfile: Profile | null | undefined
let mockAccount: {did: string; emailAuthFactor?: boolean} | undefined
let mockVisibility:
  {hideFromAlgorithmicRecommendations?: boolean | null} | null | undefined
let mockQueryPending = false
let mockMutationPending = false
const mockUpdateProfile = jest.fn((_mutation: Mutation) => {})
const mockUpdateVisibility = jest.fn((_hide: boolean) => {})
const mockProfileMutation = {
  mutate: mockUpdateProfile,
  get isPending() {
    return mockMutationPending
  },
}
const mockVisibilityMutation = {
  mutate: mockUpdateVisibility,
  get isPending() {
    return mockMutationPending
  },
}
const mockQuery = jest.fn((_options: {did?: string}) => {})
const mockEmail = {open: jest.fn()}
const mockDialogMounted = jest.fn((_control: unknown) => {})
const mockToggle = jest.fn(
  (
    _props: PropsWithChildren<{
      name: string
      value: boolean
      disabled: boolean
      onChange: (value: boolean) => void
      label: string
    }>,
  ) => {},
)
const mockBadge = jest.fn((_props: {label: string; onPress: () => void}) => {})
const mockAtoms = new Proxy({}, {get: (_target, key) => ({atom: String(key)})})
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => ({atoms: mockAtoms}),
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
}))
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfileQuery: (opts: {did?: string}) => {
    mockQuery(opts)
    return {data: mockProfile}
  },
  useProfileUpdateMutation: () => mockProfileMutation,
}))
jest.mock('#/state/queries/ContentVisibility', () => ({
  useContentVisibilityQuery: () => ({
    data: mockVisibility,
    isPending: mockQueryPending,
  }),
  useContentVisibilityMutation: () => mockVisibilityMutation,
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/forms/Toggle', () => ({
  Item: (props: Parameters<typeof mockToggle>[0]) => {
    mockToggle(props)
    return <MockView>{props.children}</MockView>
  },
  LabelText: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
  Platform: () => null,
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => {
    const ref = mockUseRef({open: jest.fn(), close: jest.fn()})
    return ref.current
  },
}))
jest.mock('#/components/dialogs/EmailDialog', () => ({
  useEmailDialogControl: () => mockEmail,
  EmailDialogScreenID: {Manage2FA: 'Manage2FA'},
}))
jest.mock('#/components/dialogs/GlobalDialogControls', () => ({
  useEmailDialogControl: () => mockEmail,
}))
jest.mock('#/screens/Settings/components/DisableEmail2FADialog', () => ({
  DisableEmail2FADialog: ({control}: {control: unknown}) => {
    mockDialogMounted(control)
    return null
  },
}))
jest.mock('#/screens/Settings/components/SettingsList', () => ({
  BadgeButton: (props: Parameters<typeof mockBadge>[0]) => {
    mockBadge(props)
    return null
  },
  BadgeButtonComponent$make: (props: Parameters<typeof mockBadge>[0]) => {
    mockBadge(props)
    return null
  },
}))

const i18n = setupI18n({locale: 'en', messages: {en}})
const wrapper = ({children}: PropsWithChildren) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
beforeEach(() => {
  jest.clearAllMocks()
  mockProfile = undefined
  mockAccount = undefined
  mockVisibility = undefined
  mockQueryPending = false
  mockMutationPending = false
})

describe('privacy controls', () => {
  const Pwi = PwiOptOut,
    Algo = AlgoVisibilityOptOut,
    Email = Email2FAToggle
  it('disables logged-out visibility without a profile, and preserves pending and memoized callbacks', async () => {
    const view = await renderAsync(<Pwi />, {wrapper})
    expect(mockQuery).toHaveBeenLastCalledWith({did: undefined})
    expect(mockToggle.mock.lastCall![0]).toMatchObject({
      name: 'logged_out_visibility',
      value: false,
      disabled: true,
    })
    act(() => mockToggle.mock.lastCall![0].onChange(true))
    expect(mockUpdateProfile).not.toHaveBeenCalled()
    mockAccount = {did: 'did:plc:a'}
    mockProfile = {did: 'did:plc:a', labels: [{val: label}]}
    mockMutationPending = true
    await view.rerenderAsync(<Pwi />)
    expect(mockQuery).toHaveBeenLastCalledWith({did: 'did:plc:a'})
    expect(mockToggle.mock.lastCall![0]).toMatchObject({
      value: true,
      disabled: true,
    })
    mockMutationPending = false
    const before = mockToggle.mock.lastCall![0].onChange
    await view.rerenderAsync(<Pwi />)
    expect(mockToggle.mock.lastCall![0]).toMatchObject({
      value: true,
      disabled: false,
    })
    expect(mockToggle.mock.lastCall![0].onChange).toBe(before)
  })
  it('mutates the existing labels object in place, deletes empty labels and checks commit state', async () => {
    mockProfile = {did: 'did:plc:a', labels: []}
    await renderAsync(<Pwi />, {wrapper})
    act(() => mockToggle.mock.lastCall![0].onChange(true))
    const {profile, updates, checkCommitted} =
      mockUpdateProfile.mock.lastCall![0]
    expect(profile).toBe(mockProfile)
    const unrelated = {val: '!no-promote'}
    const labels = {
      $type: 'com.atproto.label.defs#selfLabels',
      values: [unrelated],
    }
    const existing = {labels, other: {keep: true}}
    const originalValues = labels.values
    expect(updates(existing)).toBe(existing)
    expect(existing.labels).toBe(labels)
    expect(labels.values).toBe(originalValues)
    expect(labels.values).toEqual([unrelated, {val: label}])
    expect(checkCommitted(mockProfile)).toBe(false)
    expect(checkCommitted({did: 'did:plc:a', labels: [{val: label}]})).toBe(
      true,
    )
    expect(checkCommitted(undefined)).toBe(false)
    expect(updates(existing)).toBe(existing)
    expect(existing.labels).toBe(labels)
    expect(labels.values).toEqual([unrelated])
    expect(labels.values).not.toBe(originalValues)
    expect(checkCommitted(mockProfile)).toBe(true)
    const empty = {
      labels: {
        $type: 'com.atproto.label.defs#selfLabels',
        values: [{val: label}, {val: label}],
      },
    }
    expect(updates(empty)).toBe(empty)
    expect(Object.hasOwn(empty, 'labels')).toBe(false)
    const locked = {
      labels: {
        $type: 'com.atproto.label.defs#selfLabels',
        values: [{val: label}],
      },
    }
    Object.defineProperty(locked, 'labels', {configurable: false})
    // Metro inserts a strict-mode directive in production ESM modules.
    expect(() => updates(locked)).toThrow(TypeError)
    expect(locked.labels.values).toEqual([])
    const invalid = {labels: {unexpected: true}}
    expect(updates(invalid)).toBe(invalid)
    expect(invalid.labels).toEqual({
      $type: 'com.atproto.label.defs#selfLabels',
      values: [{val: label}],
    })
    const missing: RecordWithLabels = {other: 3}
    expect(updates(missing)).toBe(missing)
    expect(missing).toEqual({
      other: 3,
      labels: {
        $type: 'com.atproto.label.defs#selfLabels',
        values: [{val: label}],
      },
    })
  })
  it('preserves algorithmic default, disabled flags and requested boolean', async () => {
    mockVisibility = {hideFromAlgorithmicRecommendations: null}
    mockQueryPending = true
    const view = await renderAsync(<Algo />, {wrapper})
    expect(mockToggle.mock.lastCall![0]).toMatchObject({
      name: 'algorithmic_visibility',
      value: false,
      disabled: true,
    })
    mockQueryPending = false
    mockMutationPending = true
    mockVisibility = {hideFromAlgorithmicRecommendations: true}
    await view.rerenderAsync(<Algo />)
    expect(mockToggle.mock.lastCall![0]).toMatchObject({
      value: true,
      disabled: true,
    })
    mockMutationPending = false
    await view.rerenderAsync(<Algo />)
    expect(mockToggle.mock.lastCall![0]).toMatchObject({
      value: true,
      disabled: false,
    })
    act(() => mockToggle.mock.lastCall![0].onChange(false))
    expect(mockUpdateVisibility).toHaveBeenCalledWith(false)
  })
  it('mounts the disable dialog and opens existing Manage2FA route, with enable/change label', async () => {
    const view = await renderAsync(<Email />, {wrapper})
    expect(mockBadge.mock.lastCall![0].label).toBe('Enable')
    const control = mockDialogMounted.mock.lastCall![0]
    const open = mockBadge.mock.lastCall![0].onPress
    act(() => open())
    expect(mockEmail.open).toHaveBeenLastCalledWith({id: 'Manage2FA'})
    mockAccount = {did: 'did:plc:a', emailAuthFactor: true}
    await view.rerenderAsync(<Email />)
    expect(mockBadge.mock.lastCall![0].label).toBe('Change')
    expect(mockBadge.mock.lastCall![0].onPress).toBe(open)
    expect(mockDialogMounted.mock.lastCall![0]).toBe(control)
  })
})
