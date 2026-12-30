import {useEffect} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {
  act,
  fireEventAsync,
  renderAsync,
  renderHook,
} from '@testing-library/react-native'

import {NuxDialogs, useNuxDialogContext} from './NuxDialogs'
import {type EnabledCheckProps} from './nuxUtils'

type Context = {activeNux?: string; dismissActiveNux: () => void}
let mockReadContext: () => Context
let mockAccount: {did: string} | null | undefined
let mockProfile: {createdAt?: string} | null | undefined
let mockPreferences: object | null | undefined
let mockOnboarding = false
let mockNuxs: {id: string; completed: boolean}[] | null | undefined
let mockStoredSnoozed = false
let mockEditEnabled = true,
  mockGroupEnabled = true,
  mockInviteEnabled = true
let mockReject: unknown
let mockShouldReject = false
const mockFeatures = {feature: 'actual'}
const mockAnalytics = {features: mockFeatures}
const mockGeo = {countryCode: 'DE'}
const mockEvents: unknown[] = []
const mockEditGate = jest.fn((props: EnabledCheckProps) => {
  mockEvents.push(['gate', 'edit', props])
  return mockEditEnabled
})
const mockGroupGate = jest.fn((props: EnabledCheckProps) => {
  mockEvents.push(['gate', 'group', props])
  return mockGroupEnabled
})
const mockInviteGate = jest.fn((props: EnabledCheckProps) => {
  mockEvents.push(['gate', 'invite', props])
  return mockInviteEnabled
})
const mockProfileQuery = jest.fn((_params: unknown) => {})
const mockSnooze = jest.fn(() => mockEvents.push('snooze'))
const mockUnsnooze = jest.fn(() => mockEvents.push('unsnooze'))
const mockDebug = jest.fn((message: string) =>
  mockEvents.push(['debug', message]),
)
const mockError = jest.fn((message: string, metadata: unknown) =>
  mockEvents.push(['error', message, metadata]),
)
const mockSave = jest.fn((payload: unknown) => {
  mockEvents.push(['save', payload])
  // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- verify raw JavaScript rejection property access, including primitive values.
  return mockShouldReject ? Promise.reject(mockReject) : Promise.resolve()
})
const mockReset = jest.fn((ids: string[]) => mockEvents.push(['reset', ids]))
const mockInviteMount = jest.fn(),
  mockInviteUnmount = jest.fn(),
  mockContext = jest.fn((_ctx: Context) => {})
function MockInvite() {
  'use no memo'
  const ctx = mockReadContext()
  mockContext(ctx)
  useEffect(() => {
    mockInviteMount()
    return () => {
      mockInviteUnmount()
    }
  }, [])
  return (
    <MockView>
      <MockText>{ctx.activeNux ?? 'none'}</MockText>
      <MockPressable
        accessibilityLabel="dismiss"
        accessibilityHint=""
        onPress={ctx.dismissActiveNux}
      />
    </MockView>
  )
}
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
}))
jest.mock('#/state/queries/preferences', () => ({
  usePreferencesQuery: () => ({data: mockPreferences}),
}))
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfileQuery: (params: unknown) => {
    mockProfileQuery(params)
    return {data: mockProfile}
  },
}))
jest.mock('#/state/queries/QueryTiming', () => ({staleForever: Infinity}))
jest.mock('#/state/ShellState', () => ({
  useOnboardingState: () => ({isActive: mockOnboarding}),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/geolocation/geolocationProvider', () => ({
  useGeolocation: () => mockGeo,
}))
jest.mock('#/logger', () => ({
  logger: {
    debug: (message: string) => mockDebug(message),
    error: (message: string, meta: unknown) => mockError(message, meta),
  },
}))
jest.mock('#/state/queries/nuxs/nuxQueries', () => ({
  Nux: {
    EditPostsAnnouncement: 'EditPostsAnnouncement',
    GroupChatsAnnouncement: 'GroupChatsAnnouncement',
    InviteFriendsAnnouncement: 'InviteFriendsAnnouncement',
  },
  useNuxs: () =>
    mockNuxs == null
      ? {nuxs: undefined, status: 'loading'}
      : {nuxs: mockNuxs, status: 'ready'},
  useSaveNux: () => ({mutateAsync: mockSave}),
  useResetNuxs: () => ({mutate: mockReset}),
}))
jest.mock('./snoozing', () => ({
  isSnoozed: () => mockStoredSnoozed,
  snooze: () => mockSnooze(),
  unsnooze: () => mockUnsnooze(),
}))
jest.mock('./EditPostsAnnouncement', () => {
  const component = () => <MockText>edit dialog</MockText>
  return {
    enabled: (props: EnabledCheckProps) => mockEditGate(props),
    EditPostsAnnouncement: component,
    make: component,
  }
})
jest.mock('./GroupChatsAnnouncement', () => {
  const component = () => <MockText>group dialog</MockText>
  return {
    enabled: (props: EnabledCheckProps) => mockGroupGate(props),
    GroupChatsAnnouncement: component,
    make: component,
  }
})
jest.mock('./InviteFriendsAnnouncement', () => ({
  enabled: (props: EnabledCheckProps) => mockInviteGate(props),
  InviteFriendsAnnouncement: MockInvite,
  make: MockInvite,
}))
let mockWindow: {clearNuxDialog?: (id?: string) => void}
const previousWindow = Object.getOwnPropertyDescriptor(globalThis, 'window')
describe('NUX registry', () => {
  beforeEach(() => {
    jest.clearAllMocks()
    mockReadContext = useNuxDialogContext
    mockEvents.length = 0
    mockAccount = {did: 'did:plc:test'}
    mockProfile = {createdAt: '2025-01-01'}
    mockPreferences = {}
    mockOnboarding = false
    mockNuxs = []
    mockStoredSnoozed = false
    mockEditEnabled = true
    mockGroupEnabled = true
    mockInviteEnabled = true
    mockReject = undefined
    mockShouldReject = false
    mockWindow = {}
    Object.defineProperty(globalThis, 'window', {
      configurable: true,
      writable: true,
      value: mockWindow,
    })
  })
  afterEach(() => {
    if (previousWindow)
      Object.defineProperty(globalThis, 'window', previousWindow)
    else Reflect.deleteProperty(globalThis, 'window')
  })
  test('default context and loading/sentinel gates, optional profile query argument', async () => {
    const context = renderHook(useNuxDialogContext)
    expect(context.result.current.activeNux).toBeUndefined()
    expect(() => context.result.current.dismissActiveNux()).not.toThrow()
    for (const suppress of [
      () => {
        mockAccount = undefined
      },
      () => {
        mockAccount = null
      },
      () => {
        mockPreferences = undefined
      },
      () => {
        mockProfile = undefined
      },
      () => {
        mockProfile = {createdAt: undefined}
      },
      () => {
        mockProfile = {createdAt: '0001-01-01T00:00:00.000Z'}
      },
      () => {
        mockOnboarding = true
      },
    ]) {
      mockAccount = {did: 'did:plc:test'}
      mockProfile = {createdAt: '2025-01-01'}
      mockPreferences = {}
      mockOnboarding = false
      suppress()
      const tree = await renderAsync(<NuxDialogs />)
      expect(tree.toJSON()).toBeNull()
      expect(mockProfileQuery).toHaveBeenLastCalledWith({
        did: mockAccount?.did,
        staleTime: Infinity,
      })
      await tree.unmountAsync()
    }
    expect(mockSave).not.toHaveBeenCalled()
    expect(mockInviteMount).not.toHaveBeenCalled()
  })
  test('skip completed before eligibility, preserve callback props and choose first eligible before snooze/save, retain invite mount', async () => {
    mockNuxs = [{id: 'EditPostsAnnouncement', completed: true}]
    const tree = await renderAsync(<NuxDialogs />)
    expect(mockEditGate).not.toHaveBeenCalled()
    expect(mockInviteGate).not.toHaveBeenCalled()
    expect(mockGroupGate).toHaveBeenCalledTimes(1)
    const props = mockGroupGate.mock.calls[0][0]
    expect(Object.keys(props)).toEqual([
      'features',
      'currentAccount',
      'currentProfile',
      'preferences',
      'geolocation',
    ])
    expect(props.features).toBe(mockFeatures)
    expect(props.currentAccount).toBe(mockAccount)
    expect(props.currentProfile).toBe(mockProfile)
    expect(props.preferences).toBe(mockPreferences)
    expect(props.geolocation).toBe(mockGeo)
    expect(mockEvents).toEqual([
      ['gate', 'group', props],
      ['debug', "NUX dialogs: activating 'GroupChatsAnnouncement' NUX"],
      'snooze',
      [
        'save',
        {id: 'GroupChatsAnnouncement', completed: true, data: undefined},
      ],
    ])
    expect(tree.getByText('group dialog')).toBeTruthy()
    expect(mockContext.mock.calls.at(-1)![0].activeNux).toBe(
      'GroupChatsAnnouncement',
    )
    expect(mockInviteMount).toHaveBeenCalledTimes(1)
    await fireEventAsync.press(tree.getByLabelText('dismiss'))
    expect(tree.queryByText('group dialog')).toBeNull()
    expect(mockContext.mock.calls.at(-1)![0].activeNux).toBeUndefined()
    expect(mockInviteUnmount).not.toHaveBeenCalled()
    expect(mockSave).toHaveBeenCalledTimes(1)
    await tree.unmountAsync()
    expect(mockInviteUnmount).toHaveBeenCalledTimes(1)
  })
  test('snoozed/missing data do not select; declined gates preserve order and invite only, debug reset exact key', async () => {
    mockStoredSnoozed = true
    const snoozed = await renderAsync(<NuxDialogs />)
    expect(mockSave).not.toHaveBeenCalled()
    expect(mockEditGate).not.toHaveBeenCalled()
    await snoozed.unmountAsync()
    mockStoredSnoozed = false
    mockNuxs = undefined
    const absent = await renderAsync(<NuxDialogs />)
    expect(mockSave).not.toHaveBeenCalled()
    await absent.unmountAsync()
    mockNuxs = []
    mockEditEnabled = false
    mockGroupEnabled = false
    const tree = await renderAsync(<NuxDialogs />)
    expect(
      mockEvents
        .filter(e => Array.isArray(e) && e[0] === 'gate')
        .map(e => (e as unknown[])[1]),
    ).toEqual(['edit', 'group', 'invite'])
    expect(mockContext.mock.calls.at(-1)![0].activeNux).toBe(
      'InviteFriendsAnnouncement',
    )
    expect(mockSave).toHaveBeenLastCalledWith({
      id: 'InviteFriendsAnnouncement',
      completed: true,
      data: undefined,
    })
    expect(mockWindow.clearNuxDialog).toBeDefined()
    act(() => mockWindow.clearNuxDialog?.())
    expect(mockReset).not.toHaveBeenCalled()
    act(() => mockWindow.clearNuxDialog?.('EditPostsAnnouncement'))
    expect(mockEvents.slice(-2)).toEqual([
      ['reset', ['EditPostsAnnouncement']],
      'unsnooze',
    ])
    await tree.unmountAsync()
  })
  test('raw rejected promise message getter stays intact; no second NUX and no extra retry', async () => {
    let reads = 0
    mockReject = {
      get message() {
        reads++
        return 'raw rejected value'
      },
    }
    mockShouldReject = true
    const tree = await renderAsync(<NuxDialogs />)
    await act(async () => {
      await Promise.resolve()
    })
    expect(reads).toBe(1)
    expect(mockError).toHaveBeenLastCalledWith(
      "NUX dialogs: failed to upsert 'EditPostsAnnouncement' NUX",
      {safeMessage: 'raw rejected value'},
    )
    expect(mockSave).toHaveBeenCalledTimes(1)
    expect(mockGroupGate).not.toHaveBeenCalled()
    expect(mockInviteGate).not.toHaveBeenCalled()
    expect(tree.getByText('edit dialog')).toBeTruthy()
    await tree.unmountAsync()
    mockReject = 'plain raw rejection'
    const primitive = await renderAsync(<NuxDialogs />)
    await act(async () => {
      await Promise.resolve()
    })
    expect(mockError).toHaveBeenLastCalledWith(
      "NUX dialogs: failed to upsert 'EditPostsAnnouncement' NUX",
      {safeMessage: undefined},
    )
    await primitive.unmountAsync()
  })
})
