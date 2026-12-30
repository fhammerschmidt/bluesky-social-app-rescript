import {type ComponentType, type ReactNode} from 'react'
import {Linking} from 'react-native'
import {Client} from '@atproto/lex'
import {i18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render, screen} from '@testing-library/react-native'

import {UNREAD_NOTIFICATION_CAP} from '#/lib/constants'
import {messages as de} from '#/locale/locales/de/messages'
import {DEFAULT_LOGGED_OUT_PREFERENCES} from '#/state/queries/preferences/PreferenceDefaults'
import {type app} from '#/lexicons'
import * as actual from './ModerationScreen'

type Interaction = {hovered: boolean; pressed: boolean; focused: boolean}
type Captured = Record<string, unknown> & {
  children?: ReactNode | ((s: Interaction) => ReactNode)
}
const mockCapture = jest.fn<void, [string, Captured]>()
const mockToast = jest.fn()
const mockLog = jest.fn()
const mockOpen = jest.fn()
const mockRemove = jest.fn<Promise<void>, [{dids: string[]}]>()
const mockSetAdult = jest.fn<Promise<void>, [{enabled: boolean}]>()
const protectedDid = 'did:plc:regional'
const appDid = 'did:plc:app-labeler'
const missingDid = 'did:plc:missing'
const presentDid = 'did:plc:present'
const mockInteraction = {hovered: true, pressed: false, focused: false}
const mockTheme = {
  atoms: {
    text: {color: '#111'},
    text_contrast_medium: {color: '#234'},
    text_contrast_high: {color: '#345'},
    text_contrast_low: {color: '#456'},
    bg_contrast_25: {backgroundColor: '#567'},
    bg_contrast_50: {backgroundColor: '#678'},
  },
  palette: {primary_500: '#ff0000', white: '#ffffff'},
}
function makeLabeler(
  did: `did:${string}:${string}`,
  name: string,
): app.bsky.labeler.defs.LabelerViewDetailed {
  return {
    uri: `at://${did}/app.bsky.labeler.service/self`,
    cid: 'bafyreigh2akiscaildc2w453mjxcn6dc5mqsg3qkbn5wyr3oz5lxubulza',
    creator: {did, handle: `${name}.test`, displayName: name},
    policies: {labelValues: []},
    indexedAt: '2020-01-01T00:00:00Z',
  }
}
const present = makeLabeler(presentDid, 'Present'),
  regional = makeLabeler(protectedDid, 'Regional')
function prefs(
  adultContentEnabled = false,
  dids: `did:${string}:${string}`[] = [],
) {
  return {
    ...DEFAULT_LOGGED_OUT_PREFERENCES,
    moderationPrefs: {
      ...DEFAULT_LOGGED_OUT_PREFERENCES.moderationPrefs,
      adultContentEnabled,
      labelers: dids.map(did => ({did, labels: {}})),
    },
  }
}
let mockPreferences: ReturnType<typeof prefs> | undefined
let mockPreferencesLoading = false
let mockPreferencesError: unknown
let mockLabelers: app.bsky.labeler.defs.LabelerViewDetailed[] | undefined
let mockLabelersLoading = false
let mockLabelersError: unknown
let mockRemoving = false
let mockOptimistic: {enabled: boolean} | undefined
let mockIos = false
let mockFull = true
let mockAdultDisabled = false
let mockUnderage = false
let mockBirthdateAllowed = false
let mockGtMobile = true
let mockBadge: number | undefined
function mockComponent(kind: string): ComponentType<Captured> {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return props => {
    mockCapture(kind, props)
    return createElement(
      View,
      {testID: typeof props.testID === 'string' ? props.testID : kind},
      typeof props.children === 'function'
        ? props.children(mockInteraction)
        : props.children,
    )
  }
}
jest.mock('#/alf', () => ({
  atoms: new Proxy(
    {},
    {
      get: (_target, key) =>
        key === 'rounded_sm' ? {borderRadius: 8} : {[String(key)]: true},
    },
  ),
  useTheme: () => mockTheme,
  useBreakpoints: () => ({gtMobile: mockGtMobile}),
}))
jest.mock('#/state/queries/preferences', () => ({
  usePreferencesQuery: () => ({
    isLoading: mockPreferencesLoading,
    error: mockPreferencesError,
    data: mockPreferences,
  }),
  useMyLabelersQuery: () => ({
    isLoading: mockLabelersLoading,
    error: mockLabelersError,
    data: mockLabelers,
  }),
  usePreferencesSetAdultContentMutation: () => ({
    mutateAsync: mockSetAdult,
    variables: mockOptimistic,
  }),
}))
jest.mock('#/state/queries/labeler', () => ({
  useRemoveLabelersMutation: () => ({
    mutateAsync: mockRemove,
    isPending: mockRemoving,
  }),
}))
jest.mock('#/state/queries/moderationInboxQueries', () => ({
  useModerationInboxUnreadCountQuery: () => ({
    data:
      mockBadge === undefined ? undefined : {unreadCounts: {total: mockBadge}},
  }),
}))
jest.mock('#/components/dialogs/GlobalDialogControls', () => ({
  useGlobalDialogsControlContext: () => ({
    mutedWordsDialogControl: {open: mockOpen},
  }),
}))
jest.mock('#/ageAssurance', () => ({
  useAgeAssurance: () => ({
    flags: {
      adultContentDisabled: mockAdultDisabled,
      isDeclaredUnderAdultAge: mockUnderage,
    },
    state: {access: mockFull ? 'full' : 'safe'},
    Access: {Full: 'full'},
  }),
}))
jest.mock('#/state/birthdate', () => ({
  useIsBirthdateUpdateAllowed: () => mockBirthdateAllowed,
}))
jest.mock('#/components/ageAssurance/useAgeAssuranceCopy', () => ({
  useAgeAssuranceCopy: () => ({notice: 'Age assurance notice'}),
}))
jest.mock('#/state/session/ModerationAuthorities', () => ({
  isNonConfigurableModerationAuthority: (did: string) => did === protectedDid,
}))
jest.mock('#/env', () => ({
  get IS_IOS() {
    return mockIos
  },
}))
jest.mock('#/logger', () => ({
  logger: {error: (...args: unknown[]) => mockLog(...args)},
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockToast(...args),
}))
jest.mock('#/components/Layout', () => ({
  Screen: mockComponent('screen'),
  Content: mockComponent('layoutContent'),
  Header: {
    Outer: mockComponent('header'),
    BackButton: mockComponent('back'),
    Content: mockComponent('headerContent'),
    TitleText: mockComponent('title'),
    Slot: mockComponent('slot'),
  },
}))
jest.mock('#/components/Lists', () => {
  const Placeholder = mockComponent('placeholder')
  return {ListMaybePlaceholder: Placeholder, Placeholder$make: Placeholder}
})
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Admonition', () => ({
  Admonition: mockComponent('admonition'),
  Outer: mockComponent('admonitionOuter'),
  Row: mockComponent('admonitionRow'),
  Icon: mockComponent('admonitionIcon'),
  Content: mockComponent('admonitionContent'),
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
  Button: mockComponent('cleanup'),
}))
jest.mock('#/components/ageAssurance/AgeAssuranceAdmonition', () => {
  const make = mockComponent('ageNotice')
  return {make, AgeAssuranceAdmonition: make}
})
jest.mock('#/components/Link', () => ({
  Link: mockComponent('link'),
  InlineLinkText: mockComponent('inline'),
}))
jest.mock('#/components/Button', () => ({
  Button: mockComponent('button'),
  ButtonText:
    jest.requireActual<typeof import('react-native')>('react-native').Text,
  ButtonIcon: mockComponent('buttonIcon'),
}))
jest.mock('#/components/forms/Toggle', () => ({
  Item: mockComponent('toggle'),
  Switch: mockComponent('switch'),
}))
jest.mock('#/components/Divider', () => ({Divider: mockComponent('divider')}))
jest.mock('#/components/Loader', () => ({Loader: mockComponent('loader')}))
jest.mock('#/components/moderation/LabelPreference', () => ({
  GlobalLabelPreference: mockComponent('labelPreference'),
}))
jest.mock('#/components/LabelingServiceCard', () => ({
  Link: mockComponent('labelerLink'),
  Outer: mockComponent('labelerOuter'),
  Avatar: mockComponent('labelerAvatar'),
  Content: mockComponent('labelerContent'),
  Title: mockComponent('labelerTitle'),
  Description: mockComponent('labelerDescription'),
  RegionalNotice: mockComponent('regionalNotice'),
}))
function calls(kind: string) {
  return mockCapture.mock.calls
    .filter(([name]) => name === kind)
    .map(([, props]) => props)
}
function last(kind: string, predicate: (p: Captured) => boolean = () => true) {
  const found = calls(kind).filter(predicate).at(-1)
  expect(found).toBeDefined()
  return found!
}
function wrapped(children: ReactNode, locale = i18n) {
  return <I18nProvider i18n={locale}>{children}</I18nProvider>
}
const originalAppLabelers = Client.appLabelers.slice()
beforeEach(() => {
  jest.clearAllMocks()
  mockRemove.mockResolvedValue(undefined)
  mockSetAdult.mockResolvedValue(undefined)
  mockPreferences = undefined
  mockPreferencesLoading = false
  mockPreferencesError = undefined
  mockLabelers = []
  mockLabelersLoading = false
  mockLabelersError = undefined
  mockRemoving = false
  mockOptimistic = undefined
  mockIos = false
  mockFull = true
  mockAdultDisabled = false
  mockUnderage = false
  mockBirthdateAllowed = false
  mockGtMobile = true
  mockBadge = undefined
  i18n.loadAndActivate({locale: 'en', messages: {}})
  Client.configure({appLabelers: [appDid]})
})
afterEach(() => {
  Client.configure({appLabelers: originalAppLabelers})
})
describe('moderation screen', () => {
  const Module = actual
  const Inner = Module.ModerationScreenInner
  const Screen = Module.ModerationScreen as ComponentType<{}> // Navigation props are intentionally unused by the original screen.
  it('outer query preserves loading precedence, original error receiver and empty fallback', () => {
    mockPreferencesLoading = true
    mockPreferencesError = new Error('offline')
    const a = render(wrapped(<Screen />))
    expect(screen.getByTestId('moderationScreen')).toBeTruthy()
    expect(last('placeholder')).toMatchObject({
      isLoading: true,
      sideBorders: false,
    })
    a.unmount()
    mockPreferencesLoading = false
    const err = {toString: jest.fn(() => 'Original error')}
    mockPreferencesError = err
    const b = render(wrapped(<Screen />))
    expect(screen.getByText('Original error')).toBeTruthy()
    expect(err.toString.mock.contexts[0]).toBe(err)
    b.unmount()
    mockPreferencesError = {toString: () => ''}
    const c = render(wrapped(<Screen />))
    expect(
      screen.getByText('Something went wrong, please try again.'),
    ).toBeTruthy()
    c.unmount()
    mockPreferencesError = undefined
    mockPreferences = prefs()
    render(wrapped(<Screen />))
    expect(screen.getByText('Moderation tools')).toBeTruthy()
  })
  it('inbox badge uses capped provider formatting and standalone original plural, routes and muted words preserve exact actions', () => {
    const local = setupI18n({locale: 'de', messages: {de}})
    mockBadge = UNREAD_NOTIFICATION_CAP
    const a = render(wrapped(<Inner preferences={prefs()} />, local))
    expect(
      screen.getByText(`${UNREAD_NOTIFICATION_CAP - 1}+ Updates`),
    ).toBeTruthy()
    a.unmount()
    mockBadge = 2
    mockCapture.mockClear()
    render(wrapped(<Inner preferences={prefs()} />, local))
    expect(screen.getByText('2 updates')).toBeTruthy()
    expect(calls('link').map(p => p.to)).toEqual([
      '/moderation/inbox',
      '/moderation/interaction-settings',
      '/moderation/modlists',
      '/moderation/muted-accounts',
      '/moderation/blocked-accounts',
      '/moderation/verification-settings',
    ])
    act(() =>
      (
        last('button', p => p.testID === 'mutedWordsBtn').onPress as () => void
      )(),
    )
    expect(mockOpen).toHaveBeenCalledTimes(1)
  })
  it('iOS only blocks turning adult content on, and Web link prevents default before native openURL', () => {
    const order: string[] = []
    const open = jest.spyOn(Linking, 'openURL').mockImplementation(() => {
      order.push('open')
      return Promise.resolve()
    })
    mockIos = true
    const a = render(wrapped(<Inner preferences={prefs(false)} />))
    expect(last('toggle')).toMatchObject({disabled: true, value: false})
    expect(calls('labelPreference')).toHaveLength(0)
    const inline = last('inline')
    expect(inline.to).toBe('')
    expect(inline.children).toBe('bsky.app')
    const event = {preventDefault: () => order.push('prevent')}
    let result: unknown
    act(() => {
      result = (inline.onPress as (e: typeof event) => unknown)(event)
    })
    expect(result).toBe(false)
    expect(order).toEqual(['prevent', 'open'])
    expect(open).toHaveBeenCalledWith('https://bsky.app/')
    a.unmount()
    mockCapture.mockClear()
    render(wrapped(<Inner preferences={prefs(true)} />))
    expect(last('toggle')).toMatchObject({disabled: false, value: true})
    expect(
      calls('labelPreference').map(
        p => (p.labelDefinition as {identifier: string}).identifier,
      ),
    ).toEqual(['porn', 'sexual', 'graphic-media', 'nudity'])
    expect(calls('inline')).toEqual([])
    open.mockRestore()
  })
  it('optimistic false overrides saved true, age flags suppress adult controls, birthdate notice and access remain independent', () => {
    mockOptimistic = {enabled: false}
    let a = render(wrapped(<Inner preferences={prefs(true)} />))
    expect(last('toggle')).toMatchObject({value: false, disabled: false})
    a.unmount()
    mockCapture.mockClear()
    mockOptimistic = {enabled: true}
    mockAdultDisabled = true
    mockUnderage = true
    mockBirthdateAllowed = true
    a = render(wrapped(<Inner preferences={prefs(false)} />))
    expect(last('toggle')).toMatchObject({value: false, disabled: true})
    expect(last('inline').to).toBe('/settings/account')
    expect(last('inline').children).toBe('account settings')
    expect(calls('labelPreference')).toEqual([])
    a.unmount()
    mockCapture.mockClear()
    mockFull = false
    mockBirthdateAllowed = false
    render(wrapped(<Inner preferences={prefs(true)} />))
    expect(calls('toggle')).toEqual([])
    expect(calls('inline')).toEqual([])
    expect(last('ageNotice').children).toBe('Age assurance notice')
  })
  it('cleanup excludes returned, app and regional authorities and preserves order, async success and raw rejection properties', async () => {
    mockLabelers = [present, regional]
    mockRemoving = true
    render(
      wrapped(
        <Inner
          preferences={prefs(false, [
            missingDid,
            appDid,
            presentDid,
            protectedDid,
            missingDid,
          ])}
        />,
      ),
    )
    const cleanup = last('cleanup')
    expect(cleanup.disabled).toBe(true)
    expect(last('buttonIcon').icon).toBeDefined()
    expect(calls('labelerLink').map(p => p.labeler)).toEqual([
      present,
      regional,
    ])
    expect(calls('regionalNotice')).toHaveLength(1)
    const rows = calls('labelerOuter')
    expect(rows[0].style).toEqual([
      {borderTopLeftRadius: 8, borderTopRightRadius: 8},
      false,
      [mockTheme.atoms.bg_contrast_50],
    ])
    expect(rows[1].style).toEqual([
      false,
      {borderBottomLeftRadius: 8, borderBottomRightRadius: 8},
      [mockTheme.atoms.bg_contrast_50],
    ])
    let resolve!: () => void
    mockRemove.mockImplementationOnce(
      () =>
        new Promise(done => {
          resolve = done
        }),
    )
    const press = cleanup.onPress as () => Promise<void>
    const pending = press()
    expect(mockRemove).toHaveBeenCalledWith({dids: [missingDid, missingDid]})
    expect(mockToast).not.toHaveBeenCalled()
    resolve()
    await pending
    expect(mockToast).toHaveBeenCalledWith('Removed unavailable services', {
      type: 'success',
    })
    mockRemove.mockRejectedValueOnce({message: 'raw rejection'})
    await press()
    expect(mockLog).toHaveBeenLastCalledWith(
      'Failed to remove unavailable labelers',
      {safeMessage: 'raw rejection'},
    )
    mockRemove.mockRejectedValueOnce(null)
    await expect(press()).rejects.toThrow(TypeError)
  })
  it('adult mutation returns undefined to toggle, awaits raw settlement, and logs matching message without changing preferences', async () => {
    mockSetAdult.mockRejectedValueOnce({message: 'raw adult error'})
    render(wrapped(<Inner preferences={prefs(false)} />))
    let returned: unknown
    await act(async () => {
      returned = (last('toggle').onChange as (value: boolean) => unknown)(true)
      await Promise.resolve()
    })
    expect(returned).toBeUndefined()
    expect(mockSetAdult).toHaveBeenCalledWith({enabled: true})
    expect(mockLog).toHaveBeenCalledWith('Failed to set adult content pref', {
      message: 'raw adult error',
    })
    expect(last('toggle').value).toBe(false)
  })
  it('labeler query loading takes precedence over error and empty result shows original error text', () => {
    mockLabelersLoading = true
    mockLabelersError = new Error('unavailable')
    mockLabelers = undefined
    const a = render(wrapped(<Inner preferences={prefs()} />))
    expect(last('loader').size).toBe('xl')
    expect(
      screen.queryByText(
        'We were unable to load your configured labelers at this time.',
      ),
    ).toBeNull()
    a.unmount()
    mockLabelersLoading = false
    render(wrapped(<Inner preferences={prefs()} />))
    expect(
      screen.getByText(
        'We were unable to load your configured labelers at this time.',
      ),
    ).toBeTruthy()
  })
})
