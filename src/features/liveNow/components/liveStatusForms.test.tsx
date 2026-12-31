import {type ComponentType, type PropsWithChildren, type ReactNode} from 'react'
import {
  Pressable as MockPressable,
  type StyleProp,
  Text as MockText,
  TextInput as MockTextInput,
  View as MockView,
  type ViewStyle,
} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEventAsync, renderAsync} from '@testing-library/react-native'

import {LikelyType, type LinkMeta} from '#/lib/link-meta/linkMeta'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {EditLiveDialog} from './EditLiveDialog'
import {GoLiveDialog} from './GoLiveDialog'

type GoProps = Parameters<typeof GoLiveDialog>[0]
type EditProps = Parameters<typeof EditLiveDialog>[0]
type InputProps = React.ComponentProps<typeof MockTextInput> & {label: string}
type ButtonProps = PropsWithChildren<{
  label: string
  onPress: () => void
  disabled?: boolean
  [key: string]: unknown
}>
const mockClose = jest.fn()
const mockControl = {
  close: mockClose,
  open: jest.fn(),
} as unknown as GoProps['control']
const mockGo = jest.fn()
const mockRemove = jest.fn()
const mockUpsert = jest.fn(
  (_duration: number, _meta: LinkMeta | undefined, _createdAt?: string) => {},
)
const mockMetaQuery = jest.fn((_url: string | null) => {})
const mockInput = jest.fn((_props: InputProps) => {})
const mockButton = jest.fn(
  (_props: Omit<ButtonProps, 'children' | 'onPress'>) => {},
)
const mockPreview = jest.fn(
  (_props: {linkMeta?: LinkMeta; loading: boolean}) => {},
)
const mockProfile = jest.fn(
  (_kind: string, _props: Record<string, unknown>) => {},
)
const mockTheme = {
  atoms: {
    text_contrast_high: {color: '#111'},
    text_contrast_medium: {color: '#555'},
    text_contrast_low: {color: '#999'},
  },
}
const mockAllowedHosts = new Set(['twitch.tv', 'youtube.com'])
const mockModeration = {}
const mockMeta = new Map<string, LinkMeta>()
let mockWeb = false
let mockTick = 0
let mockGoing = false
let mockRemoving = false
let mockMetaLoading = false
let mockValidMeta = true
let mockMetaError: Error | null = null
let mockGoError: Error | null = null
let mockRemoveError: Error | null = null
let mockStatus: EditProps['status']
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({atom: String(key)})}),
  useTheme: () => mockTheme,
  ios: (value: unknown) => (mockWeb ? undefined : value),
  web: (value: unknown) => (mockWeb ? value : undefined),
  native: (value: unknown) => (mockWeb ? undefined : value),
  platform: ({native, web}: {native: unknown; web: unknown}) =>
    mockWeb ? web : native,
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModeration,
}))
jest.mock('#/state/ShellState', () => ({useTickEveryMinute: () => mockTick}))
jest.mock('#/features/liveNow/liveNowState', () =>
  jest.requireMock<typeof import('#/features/liveNow')>('#/features/liveNow'),
)
jest.mock('#/features/liveNow/liveStatusUpsert', () =>
  jest.requireMock<typeof import('#/features/liveNow')>('#/features/liveNow'),
)
jest.mock('#/features/liveNow', () => {
  const utils =
    jest.requireActual<typeof import('../liveNowUtils')>('../liveNowUtils')
  return {
    ...utils,
    useLiveNowConfig: () => ({currentAccountAllowedHosts: mockAllowedHosts}),
    useActorStatus: () => mockStatus,
    useLiveLinkMetaQuery: (url: string | null) => {
      mockMetaQuery(url)
      return {
        data: url && !mockMetaError ? mockMeta.get(url) : undefined,
        isSuccess: !!url && mockValidMeta && !mockMetaError,
        isLoading: mockMetaLoading,
        error: mockMetaError,
      }
    },
    useUpsertLiveStatusMutation: (
      ...args: [number, LinkMeta | undefined, string?]
    ) => {
      mockUpsert(...args)
      return {mutate: mockGo, isPending: mockGoing, error: mockGoError}
    },
    useRemoveLiveStatusMutation: () => ({
      mutate: mockRemove,
      isPending: mockRemoving,
      error: mockRemoveError,
    }),
  }
})
jest.mock('#/components/Dialog', () => ({
  Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Handle: () => null,
  Close: () => null,
  ScrollableInner: ({
    label,
    style,
    children,
  }: PropsWithChildren<{label: string; style: StyleProp<ViewStyle>}>) => (
    <MockView accessibilityLabel={label} accessibilityHint="" style={style}>
      {children}
    </MockView>
  ),
  useDialogContext: () => mockControl,
}))
jest.mock('#/components/Button', () => ({
  Button: ({children, onPress, ...props}: ButtonProps) => {
    'use no memo'
    mockButton(props)
    return (
      <MockPressable
        testID={`button-${String(props.color)}`}
        accessibilityLabel={props.label}
        accessibilityHint=""
        disabled={props.disabled}
        onPress={onPress}>
        {children}
      </MockPressable>
    )
  },
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
  ButtonIcon: () => null,
}))
jest.mock('#/components/Admonition', () => ({
  Admonition: ({children, type}: PropsWithChildren<{type: string}>) => (
    <MockView testID={`admonition-${type}`}>{children}</MockView>
  ),
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children, ...props}: PropsWithChildren) => (
    <MockText {...props}>{children}</MockText>
  ),
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/forms/TextField', () => ({
  LabelText: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
  Root: ({children, isInvalid}: PropsWithChildren<{isInvalid: boolean}>) => (
    <MockView testID={isInvalid ? 'invalid-input' : 'valid-input'}>
      {children}
    </MockView>
  ),
  Input: (props: InputProps) => {
    'use no memo'
    mockInput(props)
    return <MockTextInput testID="live-link-input" {...props} />
  },
}))
jest.mock('#/components/ProfileCardMain', () => ({
  Header: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Avatar: (props: Record<string, unknown>) => {
    mockProfile('avatar', props)
    return null
  },
  NameAndHandle: (props: Record<string, unknown>) => {
    mockProfile('name', props)
    return null
  },
}))
jest.mock('#/components/Select', () => {
  const React = jest.requireActual<typeof import('react')>('react')
  const Ctx = React.createContext<{
    value: string
    onValueChange: (v: string) => void
  } | null>(null)
  return {
    Root: ({
      value,
      onValueChange,
      children,
    }: PropsWithChildren<{
      value: string
      onValueChange: (v: string) => void
    }>) => (
      <Ctx.Provider value={{value, onValueChange}}>{children}</Ctx.Provider>
    ),
    Trigger: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
    Icon: () => null,
    Content: ({
      items,
      renderItem,
      valueExtractor,
    }: {
      items: number[]
      renderItem: (n: number, i: number, v: string) => ReactNode
      valueExtractor: (n: number) => string
    }) => {
      const ctx = React.useContext(Ctx)!
      return (
        <MockView>
          {items.map((item, i) => (
            <MockView key={valueExtractor(item)}>
              {renderItem(item, i, ctx.value)}
            </MockView>
          ))}
        </MockView>
      )
    },
    Item: ({
      value,
      children,
      label,
    }: PropsWithChildren<{value: string; label: string}>) => {
      const ctx = React.useContext(Ctx)!
      return (
        <MockPressable
          testID={`duration-${value}`}
          accessibilityLabel={label}
          accessibilityHint=""
          onPress={() => ctx.onValueChange(value)}>
          {children}
        </MockPressable>
      )
    },
    ItemIndicator: () => null,
    ItemText: ({children}: PropsWithChildren) => (
      <MockText>{children}</MockText>
    ),
  }
})
jest.mock('#/features/liveNow/components/LinkPreview', () => {
  const Preview = (props: {linkMeta?: LinkMeta; loading: boolean}) => {
    'use no memo'
    mockPreview(props)
    return null
  }
  return {LinkPreview: Preview, make: Preview}
})
jest.mock('#/components/icons/SvgIconClock', () => ({
  Clock_Stroke2_Corner0_Rounded: () => null,
}))

const firstUrl = 'https://twitch.tv/stream'
const nextUrl = 'https://youtube.com/live'
const profile = {
  did: 'did:plc:example',
  handle: 'alice.example',
} as GoProps['profile']
const embed = {
  external: {uri: firstUrl, title: 'Stream', description: 'Live'},
} as EditProps['embed']
const record = {
  $type: 'app.bsky.actor.status',
  status: 'app.bsky.actor.status#live',
  createdAt: '2026-03-08T06:00:00.000Z',
  durationMinutes: 90,
  embed: {
    $type: 'app.bsky.embed.external',
    external: {uri: firstUrl, title: 'Stream', description: 'Live'},
  },
}
const validStatus = {
  status: record.status,
  record,
  expiresAt: '2026-03-08T07:30:00.000Z',
} as EditProps['status']
const emptyStatus = {status: '', record: {}} as EditProps['status']
function reset(locale: 'en' | 'de', web: boolean) {
  jest.clearAllMocks()
  mockWeb = web
  mockTick = 0
  mockGoing = false
  mockRemoving = false
  mockMetaLoading = false
  mockValidMeta = true
  mockMetaError = null
  mockGoError = null
  mockRemoveError = null
  mockStatus = emptyStatus
  mockMeta.clear()
  for (const url of [firstUrl, nextUrl])
    mockMeta.set(url, {url, likelyType: LikelyType.HTML, title: 'Live stream'})
  i18n.loadAndActivate({locale, messages: locale === 'en' ? en : de})
}
beforeEach(() =>
  jest.useFakeTimers({now: new Date('2026-03-08T06:30:00.000Z')}),
)
afterEach(() => jest.useRealTimers())
function wrapper(node: ReactNode) {
  return <I18nProvider i18n={i18n}>{node}</I18nProvider>
}
function recentInput() {
  return mockInput.mock.calls.at(-1)![0]
}
function recentUpsert() {
  return mockUpsert.mock.calls.at(-1)!
}
async function advance(ms: number) {
  await act(async () => {
    jest.advanceTimersByTime(ms)
    await Promise.resolve()
  })
}
async function go(
  Component: ComponentType<GoProps>,
  locale: 'en' | 'de',
  web: boolean,
) {
  reset(locale, web)
  const tree = await renderAsync(
    wrapper(<Component control={mockControl} profile={profile} />),
  )
  expect(Object.hasOwn(recentInput(), 'onSubmitEditing')).toBe(false)
  expect(recentInput().value).toBe('')
  expect(mockMetaQuery.mock.calls.at(-1)).toEqual([null])
  expect(recentUpsert()).toEqual([60, undefined])
  expect(mockProfile.mock.calls[0][1]).toMatchObject({
    liveOverride: true,
    disabledPreview: true,
    profile,
    moderationOpts: mockModeration,
  })
  await fireEventAsync(tree.getByTestId('live-link-input'), 'blur')
  expect(tree.getByTestId('invalid-input')).toBeTruthy()
  await fireEventAsync(tree.getByTestId('live-link-input'), 'focus')
  expect(tree.getByTestId('valid-input')).toBeTruthy()
  await fireEventAsync.changeText(tree.getByTestId('live-link-input'), firstUrl)
  await advance(499)
  expect(mockMetaQuery.mock.calls.at(-1)).toEqual([null])
  await advance(1)
  expect(mockMetaQuery.mock.calls.at(-1)).toEqual([firstUrl])
  expect(recentUpsert()[1]).toBe(mockMeta.get(firstUrl))
  expect(tree.getByTestId('duration-240')).toBeTruthy()
  await fireEventAsync.press(tree.getByTestId('duration-125'))
  expect(recentUpsert()[0]).toBe(125)
  const goButton = mockButton.mock.calls.findLast(
    ([p]) => p.color === 'primary',
  )![0]
  expect(goButton.disabled).toBe(false)
  await fireEventAsync.press(tree.getByTestId('button-primary'))
  expect(mockGo.mock.calls).toEqual([[]])
  await fireEventAsync.changeText(tree.getByTestId('live-link-input'), nextUrl)
  const pendingButton = mockButton.mock.calls.findLast(
    ([p]) => p.color === 'primary',
  )![0]
  expect(pendingButton.disabled).toBe(true)
  await advance(500)
  expect(recentUpsert()[1]).toBe(mockMeta.get(nextUrl))
  mockGoing = true
  await tree.rerenderAsync(
    wrapper(<Component control={mockControl} profile={{...profile}} />),
  )
  expect(
    mockButton.mock.calls.findLast(([p]) => p.color === 'primary')![0].disabled,
  ).toBe(true)
  mockGoError = new Error('upsert failed')
  await tree.rerenderAsync(
    wrapper(<Component control={mockControl} profile={{...profile}} />),
  )
  expect(tree.getByTestId('admonition-error')).toBeTruthy()
  await fireEventAsync.press(tree.getByTestId('button-secondary'))
  expect(mockClose).toHaveBeenCalledTimes(1)
  await tree.unmountAsync()
}
async function edit(
  Component: ComponentType<EditProps>,
  locale: 'en' | 'de',
  web: boolean,
) {
  reset(locale, web)
  mockStatus = validStatus
  const tree = await renderAsync(
    wrapper(
      <Component control={mockControl} status={validStatus} embed={embed} />,
    ),
  )
  expect(Object.hasOwn(recentInput(), 'onSubmitEditing')).toBe(true)
  expect(recentInput().value).toBe(firstUrl)
  expect(recentUpsert()).toEqual([90, mockMeta.get(firstUrl), record.createdAt])
  await fireEventAsync.changeText(tree.getByTestId('live-link-input'), nextUrl)
  expect(
    mockButton.mock.calls.findLast(([p]) => p.color === 'primary')![0].disabled,
  ).toBe(true)
  await fireEventAsync(tree.getByTestId('live-link-input'), 'submitEditing')
  expect(mockGo).not.toHaveBeenCalled()
  await advance(500)
  const readyButton = mockButton.mock.calls.findLast(
    ([p]) => p.color === 'primary',
  )![0]
  expect(readyButton.disabled).toBe(false)
  await fireEventAsync(tree.getByTestId('live-link-input'), 'submitEditing')
  await fireEventAsync.press(tree.getByTestId('button-primary'))
  expect(mockGo.mock.calls).toEqual([[], []])
  expect(recentUpsert()[1]).toBe(mockMeta.get(nextUrl))
  mockRemoving = true
  await tree.rerenderAsync(
    wrapper(
      <Component
        control={mockControl}
        status={{...validStatus}}
        embed={embed}
      />,
    ),
  )
  expect(
    mockButton.mock.calls.findLast(([p]) => p.color === 'primary')![0].disabled,
  ).toBe(true)
  expect(
    mockButton.mock.calls.findLast(([p]) => p.color === 'negative_subtle')![0]
      .disabled,
  ).toBe(true)
  mockRemoving = false
  mockRemoveError = new Error('remove failed')
  await tree.rerenderAsync(
    wrapper(
      <Component
        control={mockControl}
        status={{...validStatus}}
        embed={embed}
      />,
    ),
  )
  expect(tree.getByTestId('admonition-error')).toBeTruthy()
  await fireEventAsync.press(tree.getByTestId('button-negative_subtle'))
  expect(mockRemove.mock.calls).toEqual([[]])
  await tree.unmountAsync()
}

it.each([
  ['en', false],
  ['de', true],
] as const)(
  'preserves both live status forms and actual debounce/mutation gating (%s, web=%s)',
  async (locale, web) => {
    await go(GoLiveDialog, locale, web)
    await edit(EditLiveDialog, locale, web)
  },
)

it('preserves prefilled links, metadata errors, no expiry and clean close', async () => {
  for (const Go of [GoLiveDialog]) {
    reset('en', false)
    mockStatus = validStatus
    mockMetaError = new Error('unsupported service')
    const tree = await renderAsync(
      wrapper(<Go control={mockControl} profile={profile} />),
    )
    expect(recentInput().value).toBe(firstUrl)
    expect(mockMetaQuery.mock.calls.at(-1)).toEqual([firstUrl])
    expect(tree.getByTestId('admonition-error')).toBeTruthy()
    expect(tree.queryByTestId('button-primary')).toBeNull()
    await tree.unmountAsync()
  }
  for (const Edit of [EditLiveDialog]) {
    reset('en', false)
    const indefinite = {
      ...validStatus,
      expiresAt: undefined,
      record: {...record, durationMinutes: undefined},
    }
    const tree = await renderAsync(
      wrapper(<Edit control={mockControl} status={indefinite} embed={embed} />),
    )
    expect(recentUpsert()).toEqual([
      0,
      mockMeta.get(firstUrl),
      record.createdAt,
    ])
    expect(tree.getByText('No expiry set')).toBeTruthy()
    await fireEventAsync.press(tree.getByTestId('button-primary'))
    expect(mockClose).toHaveBeenCalledTimes(1)
    expect(mockGo).not.toHaveBeenCalled()
    await tree.unmountAsync()
  }
})
