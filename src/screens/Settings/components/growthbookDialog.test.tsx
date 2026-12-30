import {type PropsWithChildren} from 'react'
import {
  Pressable as MockPressable,
  type StyleProp,
  Text as MockText,
  type TextStyle,
  View as MockView,
} from 'react-native'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {type DialogControlProps} from '#/components/Dialog'
import {GrowthbookDialog} from './GrowthbookDialog'

const mockKeys = {
  A: 'flag-a',
  B: 'flag-b',
  C: 'flag-c',
  D: 'flag-d',
  E: 'flag-e',
  F: 'flag-f',
}
let mockValues: Record<string, unknown>
let mockAccount: {did: string} | undefined
let mockProfile: {did: string; handle: string} | undefined
let mockModeration: {policy: string} | undefined
let mockNative = true
const mockEvents: unknown[] = []
const mockCopy = jest.fn((value: string) => {
  mockEvents.push(['copy', value])
  return Promise.resolve()
})
const mockToast = jest.fn((message: string, options: unknown) => {
  mockEvents.push(['toast', message, options])
})
const mockEval = jest.fn((key: string) => ({value: mockValues[key]}))
const mockRefresh = jest.fn<Promise<void>, [{strategy: string}]>()
const mockQuery = jest.fn((_params: {did?: string}) => {})
const mockProfileCard = jest.fn((_props: unknown) => {})
const mockAtoms = new Proxy({}, {get: (_target, key) => ({atom: String(key)})})
const mockTheme = {
  atoms: mockAtoms,
  palette: {
    positive_500: 'green',
    negative_500: 'red',
    contrast_500: 'gray',
    contrast_700: 'darkgray',
  },
}
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
  native: (value: unknown) => (mockNative ? value : undefined),
}))
jest.mock('#/analytics/features', () => ({
  get Features() {
    return mockKeys
  },
  features: {evalFeature: (key: string) => mockEval(key)},
  refresh: (opts: {strategy: string}) => mockRefresh(opts),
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
  useProfileQuery: (params: {did?: string}) => {
    mockQuery(params)
    return {data: mockProfile}
  },
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModeration,
}))
jest.mock('expo-clipboard', () => ({
  setStringAsync: (value: string) => mockCopy(value),
}))
jest.mock('#/components/Toast', () => ({
  show: (message: string, options: unknown) => mockToast(message, options),
}))
jest.mock('#/components/Dialog', () => ({
  Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Handle: () => null,
  ScrollableInner: ({
    header,
    children,
  }: PropsWithChildren<{header: React.ReactNode}>) => (
    <MockView>
      {header}
      {children}
    </MockView>
  ),
  Header: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  HeaderText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
  Close: () => null,
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    label,
    onPress,
    disabled,
    children,
  }: PropsWithChildren<{
    label: string
    onPress: () => void
    disabled: boolean
  }>) => (
    <MockPressable
      accessibilityLabel={label}
      accessibilityHint=""
      onPress={onPress}
      disabled={disabled}>
      {children}
    </MockPressable>
  ),
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
  ButtonIcon: () => null,
}))
jest.mock('#/components/Typography', () => ({
  Text: ({
    children,
    style,
  }: PropsWithChildren<{style: StyleProp<TextStyle>}>) => (
    <MockText style={style}>{children}</MockText>
  ),
}))
jest.mock('#/components/ProfileCardMain', () => ({
  Header: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Avatar: (props: unknown) => {
    mockProfileCard(props)
    return null
  },
  NameAndHandle: (props: unknown) => {
    mockProfileCard(props)
    return <MockText>Profile card</MockText>
  },
}))
jest.mock('#/components/Loader', () => ({
  Loader: () => <MockText>Loading</MockText>,
}))

const control: DialogControlProps = {
  id: 'growthbook',
  ref: {current: null},
  open: jest.fn(),
  close: jest.fn(),
}
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockValues = {
    'flag-a': true,
    'flag-b': false,
    'flag-c': null,
    'flag-d': undefined,
    'flag-e': {nested: 'value'},
    'flag-f': 42,
  }
  mockAccount = undefined
  mockProfile = undefined
  mockModeration = undefined
  mockNative = true
  mockRefresh.mockResolvedValue(undefined)
})

describe('GrowthBook diagnostics', () => {
  const Dialog = GrowthbookDialog
  it('keeps object entry order and value rendering, and copies a flag key before toast', async () => {
    const view = await renderAsync(<Dialog control={control} />)
    expect(mockEval.mock.calls.map(([key]) => key)).toEqual(
      Object.values(mockKeys),
    )
    expect(view.getByText('No active account')).toBeTruthy()
    expect(view.getByText('true').props.style).toEqual([
      {atom: 'text_sm'},
      {atom: 'font_bold'},
      {color: 'green'},
    ])
    expect(view.getByText('false').props.style).toEqual([
      {atom: 'text_sm'},
      {atom: 'font_bold'},
      {color: 'red'},
    ])
    expect(view.getAllByText('null')).toHaveLength(2)
    expect(view.getByText('{"nested":"value"}')).toBeTruthy()
    expect(view.getByText('42')).toBeTruthy()
    fireEvent.press(view.getAllByLabelText('Copy feature flag key')[4])
    expect(mockEvents).toEqual([
      ['copy', 'flag-e'],
      ['toast', 'Copied feature flag key to clipboard', {type: 'success'}],
    ])
  })
  it('retains actual current profile and moderation references, and copies only the DID', async () => {
    mockAccount = {did: 'did:plc:a'}
    mockProfile = {did: 'did:plc:a', handle: 'a.test'}
    mockModeration = {policy: 'mock'}
    const view = await renderAsync(<Dialog control={control} />)
    expect(mockQuery).toHaveBeenLastCalledWith({did: 'did:plc:a'})
    expect(mockProfileCard.mock.calls[0][0]).toMatchObject({
      profile: mockProfile,
      moderationOpts: mockModeration,
      disabledPreview: true,
    })
    const first = mockProfileCard.mock.calls[0][0] as {
      profile: unknown
      moderationOpts: unknown
    }
    expect(first.profile).toBe(mockProfile)
    expect(first.moderationOpts).toBe(mockModeration)
    const did = view.getByLabelText('Copy DID')
    expect(did.props.hitSlop).toEqual({top: 8, bottom: 8, left: 8, right: 8})
    fireEvent.press(did)
    expect(mockEvents).toEqual([
      ['copy', 'did:plc:a'],
      ['toast', 'Copied did to clipboard', {type: 'success'}],
    ])
    await view.unmountAsync()
    mockNative = false
    const webView = await renderAsync(<Dialog control={control} />)
    expect(webView.getByLabelText('Copy DID').props.hitSlop).toBeUndefined()
    await webView.unmountAsync()
    mockProfile = undefined
    const missingView = await renderAsync(<Dialog control={control} />)
    expect(missingView.queryByLabelText('Copy DID')).toBeNull()
  })
  it('uses the existing refresh Promise chain for success and raw rejection, clearing pending in finally', async () => {
    const view = await renderAsync(<Dialog control={control} />)
    let finish!: () => void
    const refresh = new Promise<void>(resolve => {
      finish = resolve
    })
    mockRefresh.mockReturnValueOnce(refresh)
    fireEvent.press(view.getByLabelText('Refresh feature flags'))
    expect(mockRefresh).toHaveBeenLastCalledWith({
      strategy: 'prefer-fresh-gates',
    })
    expect(view.getByLabelText('Refresh feature flags')).toBeDisabled()
    expect(view.getAllByText('Loading')).toHaveLength(
      Object.keys(mockKeys).length,
    )
    await act(async () => {
      finish()
      await refresh
    })
    expect(mockEvents).toEqual([
      ['toast', 'Refreshed feature flags', {type: 'success'}],
    ])
    expect(view.queryByText('Loading')).toBeNull()
    expect(view.getByLabelText('Refresh feature flags')).toBeEnabled()
    mockRefresh.mockRejectedValueOnce({raw: 'rejection'})
    await act(async () => {
      fireEvent.press(view.getByLabelText('Refresh feature flags'))
      await Promise.resolve()
    })
    expect(mockEvents.at(-1)).toEqual([
      'toast',
      'Failed to refresh feature flags',
      {type: 'error'},
    ])
    expect(view.queryByText('Loading')).toBeNull()
  })
})
