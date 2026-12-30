import {type PropsWithChildren, type ReactNode} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  TextInput as MockTextInput,
  View as MockView,
} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {
  act,
  fireEventAsync,
  renderAsync,
  waitFor,
} from '@testing-library/react-native'

import {MOD_PROXY_SERVICE} from '#/lib/constants'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {tools} from '#/lexicons'
import {GoLiveDisabledDialog} from './GoLiveDisabledDialog'
import {LiveStatus, LiveStatusDialog} from './LiveStatusDialog'

type ViewerProps = Parameters<typeof LiveStatusDialog>[0]
type StatusProps = Parameters<typeof LiveStatus>[0]
const mockTrace: unknown[][] = []
const mockCall = jest.fn(
  (_method: unknown, _params: unknown, _options: unknown) => Promise.resolve(),
)
const mockToast = jest.fn((...args: unknown[]) =>
  mockTrace.push(['toast', ...args]),
)
const mockLog = jest.fn((...args: unknown[]) =>
  mockTrace.push(['log', ...args]),
)
const mockClose = jest.fn((callback?: () => void) => {
  mockTrace.push(['close'])
  mockCloseCallback = callback
})
let mockCloseCallback: (() => void) | undefined
const mockControl = {close: mockClose, open: jest.fn(), isWithinDialog: true}
const mockClient = {did: 'did:plc:me', call: mockCall}
const mockNavigation = {
  push: (...args: unknown[]) => {
    mockTrace.push(['push', ...args])
  },
}
const mockReport = {
  open: (...args: unknown[]) => {
    mockTrace.push(['report', ...args])
  },
}
const mockOpenLink = (...args: unknown[]) => {
  mockTrace.push(['link', ...args])
}
const mockMetric = (...args: unknown[]) => {
  mockTrace.push(['metric', ...args])
}
const mockCache = jest.fn((_client: unknown, profile: unknown) => {
  mockTrace.push(['cache', profile])
})
const mockModerate = jest.fn((_profile: unknown, _opts: unknown) => ({
  ui: (_kind: string) => mockModerationUi,
}))
const mockModerationUi = {blurs: [{reason: 'mock'}], noOverride: false}
const mockModOpts = {}
const mockHandle = jest.fn((_difference: boolean | undefined) => {})
const mockImage = jest.fn((_props: Record<string, unknown>) => {})
const mockAvatar = jest.fn((_props: Record<string, unknown>) => {})
let mockWithinDialog = true
let mockWeb = false
let mockAndroid = false
let mockModeration = true
let mockShow = false
let mockOverride = true

jest.mock('#/alf', () => ({
  atoms: new Proxy(
    {},
    {
      get: (_target, key) =>
        key === 'rounded_md' ? {borderRadius: 8} : {atom: String(key)},
    },
  ),
  useTheme: () => ({
    atoms: {
      text_contrast_medium: {color: '#555'},
      text_contrast_low: {color: '#999'},
      border_contrast_low: {color: '#aaa'},
      bg_contrast_25: {backgroundColor: '#eee'},
    },
  }),
  tokens: {space: {lg: 16}},
  android: (style: unknown) => (mockAndroid ? style : undefined),
  web: (style: unknown) => (mockWeb ? style : undefined),
  platform: ({native, web}: {native: unknown; web: unknown}) =>
    mockWeb ? web : native,
}))
jest.mock('#/state/session', () => ({
  useFirstPartyProxyClient: () => mockClient,
}))
jest.mock('#/logger', () => ({
  logger: {info: (...args: unknown[]) => mockLog(...args)},
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockToast(...args),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => ({metric: mockMetric})}))
jest.mock('#/lib/hooks/useOpenLink', () => ({useOpenLink: () => mockOpenLink}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => (mockModeration ? mockModOpts : undefined),
}))
jest.mock('#/state/queries/unstableProfileCache', () => {
  const original = jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  )
  return {
    ...jest.requireActual<
      typeof import('#/state/queries/unstableProfileCache')
    >('#/state/queries/unstableProfileCache'),
    unstableCacheProfileView: original.unstableCacheProfileView,
  }
})
jest.mock('#/state/queries/profile', () => ({
  unstableCacheProfileView: (client: unknown, profile: unknown) =>
    mockCache(client, profile),
}))
jest.mock('@bsky/sdk/moderation', () => ({
  moderateStatus: (profile: unknown, opts: unknown) =>
    mockModerate(profile, opts),
}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => mockNavigation,
}))
jest.mock('#/components/moderation/ReportDialog', () => ({
  useGlobalReportDialogControl: () => mockReport,
}))
jest.mock('#/components/dialogs/GlobalDialogControls', () => ({
  useGlobalDialogsControlContext: () => ({reportDialogControl: mockReport}),
}))
jest.mock('#/components/Dialog', () => ({
  Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Handle: ({difference}: {difference?: boolean}) => {
    mockHandle(difference)
    return null
  },
  Close: () => null,
  ScrollableInner: ({label, children}: PropsWithChildren<{label: string}>) => (
    <MockView accessibilityLabel={label} accessibilityHint="">
      {children}
    </MockView>
  ),
  Input: (props: React.ComponentProps<typeof MockTextInput>) => (
    <MockTextInput testID="appeal-input" {...props} />
  ),
  useDialogContext: () => ({...mockControl, isWithinDialog: mockWithinDialog}),
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    label,
    testID,
    onPress,
    children,
  }: PropsWithChildren<{
    label: string
    testID?: string
    onPress: () => void
  }>) => (
    <MockPressable
      testID={testID ?? 'viewer-action'}
      accessibilityLabel={label}
      accessibilityHint=""
      onPress={onPress}>
      {children}
    </MockPressable>
  ),
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
  ButtonIcon: () => <MockText>button-icon</MockText>,
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/ProfileCardMain', () => ({
  Header: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Avatar: (props: Record<string, unknown>) => {
    mockAvatar(props)
    return null
  },
  NameAndHandle: () => null,
}))
jest.mock('#/components/moderation/Hider', () => {
  const React = jest.requireActual<typeof import('react')>('react')
  const Context = React.createContext({
    visible: false,
    setVisible: (_show: boolean) => {},
  })
  return {
    Outer: ({modui, children}: PropsWithChildren<{modui: unknown}>) => {
      const [visible, setVisible] = React.useState(mockShow || !modui)
      return (
        <Context.Provider value={{visible, setVisible}}>
          {children}
        </Context.Provider>
      )
    },
    Content: ({children}: PropsWithChildren) =>
      React.useContext(Context).visible ? children : null,
    Mask: ({children}: PropsWithChildren) =>
      React.useContext(Context).visible ? null : children,
    useHider: () => {
      const {setVisible} = React.useContext(Context)
      return {
        meta: {allowOverride: mockOverride},
        setIsContentVisible: setVisible,
      }
    },
  }
})
jest.mock('#/components/Link', () => ({
  createStaticClick: (handler: () => void) => ({
    to: '#',
    onPress: (event: {preventDefault: () => void}) => {
      event.preventDefault()
      handler()
      return false
    },
  }),
  SimpleInlineLinkText: ({
    label,
    onPress,
    children,
  }: PropsWithChildren<{
    label: string
    onPress: (event: {preventDefault: () => void}) => boolean
  }>) => (
    <MockPressable
      testID="viewer-action"
      accessibilityLabel={label}
      accessibilityHint=""
      onPress={() => {
        onPress({
          preventDefault: () => {
            mockTrace.push(['prevent'])
          },
        })
      }}>
      {children}
    </MockPressable>
  ),
}))
jest.mock('expo-image', () => ({
  Image: (props: Record<string, unknown>) => {
    mockImage(props)
    return <MockView testID="thumbnail" />
  },
}))
jest.mock('#/features/liveNow/components/LiveIndicator', () => {
  const C = () => null
  return {LiveIndicator: C, make: C}
})
jest.mock('#/components/icons/SvgIconCircleInfo', () => ({
  CircleInfo_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconGlobe', () => ({
  Globe_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconImage', () => ({
  Image_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconSquareArrowTopRight', () => ({
  SquareArrowTopRight_Stroke2_Corner0_Rounded: () => null,
}))

const profile = {
  did: 'did:plc:alice',
  handle: 'alice.example',
} as StatusProps['profile']
const embed = {
  external: {
    uri: 'https://twitch.tv/stream',
    thumb: 'https://example.test/thumb',
    title: 'Stream',
    description: 'Live',
  },
} as StatusProps['embed']
const status = {
  uri: 'at://did:plc:alice/app.bsky.actor.status/self',
  cid: 'cid',
  status: 'app.bsky.actor.status#live',
  record: {},
  $type: 'untrusted',
  extra: 'retained',
  [Symbol.for('extra')]: 'symbol',
} as unknown as StatusProps['status']
const control = mockControl as unknown as ViewerProps['control']
const mockDev = globalThis as unknown as {__DEV__: boolean}
const wasDev = mockDev.__DEV__
afterEach(() => {
  mockDev.__DEV__ = wasDev
})

function reset(locale: 'en' | 'de') {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockCloseCallback = undefined
  mockClient.did = 'did:plc:me'
  mockCall.mockReset()
  mockCall.mockResolvedValue(undefined)
  mockWithinDialog = true
  mockWeb = locale === 'de'
  mockAndroid = !mockWeb
  mockModeration = true
  mockShow = false
  mockOverride = true
  i18n.loadAndActivate({locale, messages: locale === 'en' ? en : de})
}
function wrapper(children: ReactNode) {
  const client = new QueryClient({
    defaultOptions: {mutations: {retry: false, gcTime: 0}},
  })
  return (
    <I18nProvider i18n={i18n}>
      <QueryClientProvider client={client}>{children}</QueryClientProvider>
    </I18nProvider>
  )
}
async function appeal(
  Component: typeof GoLiveDisabledDialog,
  locale: 'en' | 'de',
) {
  reset(locale)
  for (const kind of [
    'dev',
    'prod',
    'rejected',
    'missing-account',
    'missing-uri',
  ] as const) {
    mockTrace.length = 0
    mockClient.did = kind === 'missing-account' ? '' : 'did:plc:me'
    mockDev.__DEV__ = kind === 'dev'
    mockCall.mockClear()
    mockCall.mockImplementation(() =>
      kind === 'rejected'
        ? Promise.reject(new Error('test failure'))
        : Promise.resolve(),
    )
    const tree = await renderAsync(
      wrapper(
        <Component
          control={control}
          status={kind === 'missing-uri' ? {...status, uri: undefined} : status}
        />,
      ),
    )
    await fireEventAsync.changeText(
      tree.getByTestId('appeal-input'),
      'Please review',
    )
    await fireEventAsync.press(tree.getByTestId('submitBtn'))
    await waitFor(() =>
      expect(mockTrace.some(row => row[0] === 'toast')).toBe(true),
    )
    expect(mockTrace.at(-1)?.[0]).toBe('toast')
    expect(mockCall).toHaveBeenCalledTimes(
      kind === 'prod' || kind === 'rejected' ? 1 : 0,
    )
    if (kind === 'prod' || kind === 'rejected') {
      expect(mockCall.mock.lastCall?.[0]).toBe(
        tools.ozone.inbox.appealActionedSubject,
      )
      expect(mockCall.mock.lastCall?.slice(1)).toEqual([
        {
          subject: {
            $type: 'com.atproto.repo.strongRef',
            uri: status.uri,
            cid: status.cid,
          },
          reason: 'Please review',
        },
        {service: MOD_PROXY_SERVICE},
      ])
    }
    expect(mockTrace.some(row => row[0] === 'close')).toBe(
      kind === 'dev' || kind === 'prod',
    )
    await tree.unmountAsync()
  }
}
async function viewer(
  Dialog: typeof LiveStatusDialog,
  Card: typeof LiveStatus,
  locale: 'en' | 'de',
) {
  reset(locale)
  const tree = await renderAsync(
    wrapper(
      <Dialog
        control={control}
        status={status}
        profile={profile}
        embed={embed}
      />,
    ),
  )
  expect(
    tree.getByLabelText(locale === 'en' ? 'Watch now' : 'Jetzt ansehen'),
  ).toBeTruthy()
  expect(
    tree.getByLabelText(locale === 'en' ? 'Show anyway' : 'Trotzdem anzeigen'),
  ).toBeTruthy()
  expect(mockHandle).toHaveBeenLastCalledWith(true)
  expect(mockModerate).toHaveBeenLastCalledWith(profile, mockModOpts)
  expect(tree.queryByTestId('thumbnail')).toBeNull()
  // The actual localized label is obtained from the shared app catalog.
  const pressables = tree.getAllByTestId('viewer-action')
  // Button order: show anyway, watch now, open profile, report.
  expect(pressables).toHaveLength(4)
  await fireEventAsync.press(pressables[0])
  expect(tree.getByTestId('thumbnail')).toBeTruthy()
  expect(mockImage.mock.lastCall?.[0].source).toBe(embed.external.thumb)
  expect(mockAvatar.mock.lastCall?.[0].profile).toBe(profile)
  const visible = tree.getAllByTestId('viewer-action')
  await fireEventAsync.press(visible[0])
  await fireEventAsync.press(visible[1])
  expect(mockTrace.some(row => row[0] === 'push')).toBe(false)
  expect(mockTrace).toEqual([
    ['prevent'],
    ['metric', 'live:card:watch', {subject: profile.did}],
    ['link', embed.external.uri, false],
    ['metric', 'live:card:openProfile', {subject: profile.did}],
    ['cache', profile],
    ['close'],
  ])
  expect(mockCloseCallback).toBeDefined()
  act(() => mockCloseCallback?.())
  expect(mockTrace.at(-1)).toEqual(['push', 'Profile', {name: profile.handle}])
  await fireEventAsync.press(visible[2])
  expect(mockTrace.some(row => row[0] === 'report')).toBe(false)
  act(() => mockCloseCallback?.())
  const report = mockTrace.at(-1) as [
    string,
    {subject: Record<PropertyKey, unknown>},
  ]
  expect(report[0]).toBe('report')
  expect(report[1].subject).toEqual({
    ...status,
    $type: 'app.bsky.actor.defs#statusView',
  })
  expect(report[1].subject[Symbol.for('extra')]).toBe('symbol')
  await tree.unmountAsync()
  mockTrace.length = 0
  mockWithinDialog = false
  mockModeration = false
  const card = await renderAsync(
    wrapper(
      <Card
        status={status}
        profile={profile}
        embed={{
          ...embed,
          external: {...embed.external, thumb: undefined, title: ''},
        }}
        padding="lg"
        onPressOpenProfile={() => {
          mockTrace.push(['open-profile'])
        }}
      />,
    ),
  )
  expect(card.queryByTestId('thumbnail')).toBeNull()
  expect(card.getByText(embed.external.uri)).toBeTruthy()
  const controls = card.getAllByTestId('viewer-action')
  expect(controls).toHaveLength(2)
  await fireEventAsync.press(controls[1])
  expect(mockTrace.some(row => row[0] === 'close')).toBe(false)
  expect(mockTrace.at(-1)?.[0]).toBe('report')
  await card.unmountAsync()
  mockModeration = true
  mockOverride = false
  const unavailable = await renderAsync(
    wrapper(
      <Card
        status={status}
        profile={profile}
        embed={embed}
        onPressOpenProfile={() => {}}
      />,
    ),
  )
  expect(unavailable.queryByTestId('thumbnail')).toBeNull()
  expect(
    unavailable.getByText(
      locale === 'en' ? 'Image is unavailable.' : 'Bild nicht verfügbar.',
    ),
  ).toBeTruthy()
  expect(unavailable.getAllByTestId('viewer-action')).toHaveLength(3)
  await unavailable.unmountAsync()
}
test.each(['en', 'de'] as const)(
  'appeal and viewer dialog behavior (%s)',
  async locale => {
    await appeal(GoLiveDisabledDialog, locale)
    await viewer(LiveStatusDialog, LiveStatus, locale)
  },
)
