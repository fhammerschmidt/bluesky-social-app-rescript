import {type PropsWithChildren, useState} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEventAsync, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {
  EditPostsAnnouncement,
  enabled as editEnabled,
} from './EditPostsAnnouncement'
import {
  enabled as contactsEnabled,
  FindContactsAnnouncement,
} from './FindContactsAnnouncement'
import {
  enabled as inviteEnabled,
  InviteFriendsAnnouncement,
} from './InviteFriendsAnnouncement'
import * as utils from './nuxUtils'
import * as snooze from './snoozing'
let mockNative = true,
  mockWeb = false,
  mockE2e = false,
  mockDev = false
let mockStored: string | undefined
const mockGet = jest.fn((_key: string[]) => mockStored)
const mockSet = jest.fn((_key: string[], value: string | undefined) => {
  mockStored = value
})
const mockEvents: unknown[] = []
const mockMetric = jest.fn((name: string, props: unknown) =>
  mockEvents.push([name, props]),
)
const mockNavigate = jest.fn((route: unknown) =>
  mockEvents.push(['navigate', route]),
)
const mockDismiss = jest.fn(() => mockEvents.push('dismiss'))
let mockContext: {activeNux?: string; dismissActiveNux: () => void}
let mockControlId = 0
let mockAfterClose: (() => void) | undefined
const mockFrames: FrameRequestCallback[] = []
function MockUseControl() {
  return useState(() => {
    const id = ++mockControlId
    return {
      id,
      open: () => mockEvents.push(['open', id]),
      close: (cb?: () => void) => {
        mockEvents.push(['close', id])
        mockAfterClose = cb
      },
    }
  })[0]
}
const mockAutoOpen = jest.fn((_control: unknown) => {})
const mockOuter = jest.fn(
  (_props: {
    onClose: () => void
    control: {id: number}
    nativeOptions: unknown
  }) => {},
)
const mockInvite = jest.fn((_props: {control: {id: number}}) => {})
const mockImage = jest.fn((_props: unknown) => {})
const mockGradient = jest.fn((_props: unknown) => {})
const mockHandle = jest.fn((_props: unknown) => {})
const mockAtoms = new Proxy(
  {},
  {
    get: (_target, key) => ({
      atom: String(key),
      ...(key === 'rounded_md' ? {borderRadius: 8} : {}),
    }),
  },
)
const mockTheme = {
  palette: {primary_200: 'gradientStart', primary_400: 'handle'},
  atoms: {
    bg: {backgroundColor: 'gradientEnd'},
    text_contrast_medium: {color: 'muted'},
  },
}
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
  get IS_NATIVE() {
    return mockNative
  },
  get IS_E2E() {
    return mockE2e
  },
  get IS_DEV() {
    return mockDev
  },
}))
jest.mock('#/storage', () => ({
  device: {
    get: (key: string[]) => mockGet(key),
    set: (key: string[], value: string | undefined) => mockSet(key, value),
  },
}))
jest.mock('#/analytics', () => ({useAnalytics: () => ({metric: mockMetric})}))
jest.mock('#/Navigation', () => ({
  navigate: (route: unknown) => mockNavigate(route),
}))
jest.mock('#/components/dialogs/nuxs/NuxDialogs', () => ({
  useNuxDialogContext: () => mockContext,
}))
jest.mock('#/state/queries/nuxs/nuxQueries', () => ({
  Nux: {InviteFriendsAnnouncement: 'InviteFriendsAnnouncement'},
}))
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
  web: (style: unknown) => (mockWeb ? style : undefined),
}))
jest.mock('#/alf/alfThemes', () => ({
  themes: {lightPalette: {primary_800: 'sparkle', contrast_200: 'editHandle'}},
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => MockUseControl(),
  useAutoOpen: (control: unknown) => mockAutoOpen(control),
  Outer: ({
    children,
    ...props
  }: PropsWithChildren<{
    onClose: () => void
    control: {id: number}
    nativeOptions: unknown
  }>) => {
    mockOuter(props)
    return <MockView>{children}</MockView>
  },
  Handle: (props: unknown) => {
    mockHandle(props)
    return null
  },
  ScrollableInner: ({children}: PropsWithChildren) => (
    <MockView>{children}</MockView>
  ),
  Close: () => null,
}))
jest.mock('#/features/inviteFriends/InviteFriendsDialog', () => {
  const mockComponent = (props: {control: {id: number}}) => {
    mockInvite(props)
    return null
  }
  return {InviteFriendsDialog: mockComponent, make: mockComponent}
})
jest.mock('expo-image', () => ({
  Image: (props: unknown) => {
    mockImage(props)
    return null
  },
}))
jest.mock('expo-linear-gradient', () => ({
  LinearGradient: (props: unknown) => {
    mockGradient(props)
    return null
  },
}))
jest.mock('#/components/icons/SvgIconSparkle', () => ({
  Sparkle_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    label,
    onPress,
    children,
  }: PropsWithChildren<{label: string; onPress: () => void}>) => (
    <MockPressable
      accessibilityLabel={label}
      accessibilityHint=""
      onPress={onPress}>
      {children}
    </MockPressable>
  ),
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function props(date: string | undefined, countryCode: string | undefined) {
  return {
    currentProfile: {createdAt: date},
    geolocation: {countryCode},
  } as unknown as utils.EnabledCheckProps
}
describe('NUX announcement controls', () => {
  beforeEach(() => {
    jest.clearAllMocks()
    mockNative = true
    mockWeb = false
    mockDev = false
    mockE2e = false
    mockStored = undefined
    mockControlId = 0
    mockEvents.length = 0
    mockFrames.length = 0
    mockAfterClose = undefined
    mockContext = {
      activeNux: 'InviteFriendsAnnouncement',
      dismissActiveNux: mockDismiss,
    }
    jest.useFakeTimers()
    jest.setSystemTime(new Date('2026-12-24T00:00:00.000Z'))
    jest.spyOn(global, 'requestAnimationFrame').mockImplementation(cb => {
      mockFrames.push(cb)
      return 1
    })
  })
  afterEach(() => {
    jest.restoreAllMocks()
    jest.useRealTimers()
  })
  test('date thresholds, missing/invalid dates and exact country gating', () => {
    const check = () => true
    expect(utils.createIsEnabledCheck(check)).toBe(check)
    expect(utils.isDaysOld(1, '2026-12-23T00:00:00.000Z')).toBe(false)
    expect(utils.isDaysOld(1, '2026-12-22T23:59:59.999Z')).toBe(true)
    for (const date of ['', undefined, 'invalid']) {
      expect(utils.isDaysOld(1, date)).toBe(false)
      expect(utils.isExistingUserAsOf('2026-12-24', date)).toBe(false)
    }
    expect(contactsEnabled(props('2025-12-15T23:59:59.999Z', 'DE'))).toBe(true)
    expect(contactsEnabled(props('2025-12-16T00:00:00.000Z', 'DE'))).toBe(false)
    expect(contactsEnabled(props('2025-12-15', 'ZZ'))).toBe(false)
    expect(contactsEnabled(props('2025-12-15', undefined))).toBe(true)
    expect(editEnabled(props('2026-12-16T23:59:59.999Z', 'DE'))).toBe(true)
    expect(editEnabled(props('2026-12-17T00:00:00.000Z', 'DE'))).toBe(false)
    expect(inviteEnabled(props(undefined, undefined))).toBe(true)
    mockE2e = true
    expect(contactsEnabled(props('2025-12-15', 'DE'))).toBe(false)
    expect(editEnabled(props('2025-12-15', 'DE'))).toBe(false)
    expect(inviteEnabled(props(undefined, undefined))).toBe(false)
    mockE2e = false
    mockNative = false
    expect(contactsEnabled(props('2025-12-15', 'DE'))).toBe(false)
    expect(inviteEnabled(props(undefined, undefined))).toBe(false)
  })
  test('snooze exact key, timestamp, three-hour boundary and invalid/future values', () => {
    expect(snooze.isSnoozed()).toBe(false)
    expect(mockGet).toHaveBeenLastCalledWith(['lastNuxDialog'])
    snooze.snooze()
    expect(mockSet).toHaveBeenLastCalledWith(
      ['lastNuxDialog'],
      '2026-12-24T00:00:00.000Z',
    )
    expect(snooze.isSnoozed()).toBe(true)
    jest.setSystemTime(new Date('2026-12-24T02:59:59.999Z'))
    expect(snooze.isSnoozed()).toBe(true)
    jest.setSystemTime(new Date('2026-12-24T03:00:00.000Z'))
    expect(snooze.isSnoozed()).toBe(false)
    mockStored = 'invalid'
    expect(snooze.isSnoozed()).toBe(false)
    mockStored = '2026-12-25T00:00:00.000Z'
    expect(snooze.isSnoozed()).toBe(true)
    snooze.unsnooze()
    expect(mockSet).toHaveBeenLastCalledWith(['lastNuxDialog'], undefined)
    expect(snooze.isSnoozed()).toBe(false)
  })
  test('development snooze uses its original ten-second boundary', () => {
    mockDev = true
    let fresh: typeof snooze | undefined
    jest.isolateModules(() => {
      fresh = jest.requireActual<typeof snooze>('./snoozing')
    })
    fresh!.snooze()
    jest.setSystemTime(new Date('2026-12-24T00:00:09.999Z'))
    expect(fresh!.isSnoozed()).toBe(true)
    jest.setSystemTime(new Date('2026-12-24T00:00:10.000Z'))
    expect(fresh!.isSnoozed()).toBe(false)
  })
  test('contacts announcement gradient, auto-open, exact navigation only after close', async () => {
    const tree = await renderAsync(
      <I18nProvider i18n={i18n}>
        <FindContactsAnnouncement />
      </I18nProvider>,
    )
    expect(mockGradient).toHaveBeenLastCalledWith(
      expect.objectContaining({
        colors: ['gradientStart', 'gradientEnd'],
        locations: [0, 1],
        start: {x: 0, y: 0},
        end: {x: 0, y: 1},
      }),
    )
    expect(mockImage).toHaveBeenLastCalledWith(
      expect.objectContaining({
        accessibilityIgnoresInvertColors: true,
        useAppleWebpCodec: true,
        style: [{atom: 'w_full'}, {aspectRatio: 1278 / 661}],
      }),
    )
    expect(mockAutoOpen.mock.calls[0][0]).toBe(
      mockOuter.mock.calls[0][0].control,
    )
    await fireEventAsync.press(tree.getByLabelText('Import Contacts'))
    expect(mockEvents).toEqual([
      ['contacts:nux:ctaPressed', {}],
      ['close', 1],
    ])
    act(() => mockOuter.mock.calls[0][0].onClose())
    act(() => mockAfterClose?.())
    expect(mockEvents.slice(2)).toEqual([
      'dismiss',
      ['navigate', {name: 'FindContactsFlow', params: undefined}],
    ])
    await tree.unmountAsync()
  })
  test('edit introduction uses pinned light palette, close and original translated text', async () => {
    const tree = await renderAsync(
      <I18nProvider i18n={i18n}>
        <EditPostsAnnouncement />
      </I18nProvider>,
    )
    expect(mockHandle).toHaveBeenLastCalledWith({fill: 'editHandle'})
    expect(tree.getByText('Finally')).toBeTruthy()
    await fireEventAsync.press(tree.getByLabelText('Close'))
    expect(mockEvents).toEqual([['close', 1]])
    act(() => mockOuter.mock.calls[0][0].onClose())
    expect(mockEvents.at(-1)).toBe('dismiss')
    await tree.unmountAsync()
  })
  test('invite dialog control survives dismissal and opens on the following animation frame', async () => {
    const make = () => (
      <I18nProvider i18n={i18n}>
        <InviteFriendsAnnouncement />
      </I18nProvider>
    )
    const tree = await renderAsync(make())
    const control = mockInvite.mock.calls.at(-1)![0].control
    expect(mockEvents).toEqual([['invite:nux:presented', {}]])
    expect(mockHandle).toHaveBeenLastCalledWith({fill: 'handle'})
    expect(mockImage).toHaveBeenLastCalledWith(
      expect.objectContaining({
        accessibilityIgnoresInvertColors: true,
        style: [{atom: 'w_full'}, {aspectRatio: 754 / 440}],
      }),
    )
    await fireEventAsync.press(tree.getByLabelText('Try it'))
    expect(mockEvents.slice(1)).toEqual([
      ['invite:nux:tryItPressed', {}],
      ['close', 2],
    ])
    act(() => mockOuter.mock.calls.at(-1)![0].onClose())
    mockContext = {activeNux: undefined, dismissActiveNux: mockDismiss}
    await tree.rerenderAsync(make())
    expect(mockInvite.mock.calls.at(-1)![0].control).toBe(control)
    act(() => mockAfterClose?.())
    expect(mockFrames).toHaveLength(1)
    expect(mockEvents.at(-1)).toBe('dismiss')
    act(() => mockFrames[0](0))
    expect(mockEvents.slice(-2)).toEqual([
      ['invite:dialog:open', {logContext: 'NuxAnnouncement'}],
      ['open', 1],
    ])
    await tree.unmountAsync()
  })
})
