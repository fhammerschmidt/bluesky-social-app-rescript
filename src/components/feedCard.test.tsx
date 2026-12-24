import {type ReactNode} from 'react'
import {
  type GestureResponderEvent,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {RichText as RichTextApi} from '@bsky/sdk/richtext'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import * as FeedCard from './FeedCard'

const mockTrace: unknown[][] = []
const mockCreator = {did: 'did:plc:creator', handle: 'creator.test'}
const mockView = {
  uri: 'at://did:plc:creator/app.bsky.feed.generator/feed123',
  creator: mockCreator,
  displayName: 'Test feed',
  description: 'Read https://example.com',
  avatar: 'avatar.png',
  likeCount: 2,
  extra: Symbol('sdk-record'),
}
const mockSaved = {
  id: 'saved',
  type: 'feed',
  value: mockView.uri,
  pinned: true,
  extra: Symbol('saved'),
}
let mockPreferences: {savedFeeds: (typeof mockSaved)[]} | undefined
let mockHasSession = true
let mockPending = false
let mockLive = new Set<string>()
const mockQueryClient = {opaque: Symbol('query-client')}
const mockPrecache = jest.fn((_client: unknown, _record: unknown) => {})
const mockPromptOpen = jest.fn(() => mockTrace.push(['open']))
const mockControl = {open: mockPromptOpen}
const mockSave = jest.fn((input: unknown): Promise<unknown> => {
  mockTrace.push(['save', input])
  return Promise.resolve()
})
const mockRemove = jest.fn((input: unknown): Promise<unknown> => {
  mockTrace.push(['remove', input])
  return Promise.resolve()
})
const mockToast = jest.fn((message: string, options?: unknown) =>
  mockTrace.push(['toast', message, options]),
)
const mockError = jest.fn((error: unknown, metadata: unknown) =>
  mockTrace.push(['error', error, metadata]),
)
const mockLink = jest.fn((_props: Record<PropertyKey, unknown>) => {})
const mockAvatar = jest.fn((_props: Record<string, unknown>) => {})
const mockRich = jest.fn((_props: Record<PropertyKey, unknown>) => {})
type ButtonProps = {
  children: ReactNode
  onPress: (event: GestureResponderEvent) => void
  disabled: boolean
  color: string
  label: string
  size: string
  variant: string
}
const mockButton = jest.fn(
  (_props: ButtonProps & Record<PropertyKey, unknown>) => {},
)
const mockIcon = jest.fn((_props: Record<string, unknown>) => {})
const mockPrompt = jest.fn(
  (_props: {
    onConfirm: (event: GestureResponderEvent) => void
    control: unknown
    title: string
  }) => {},
)
const mockChange = jest.fn((action: FeedCard.SavedFeedAction) =>
  mockTrace.push(['change', action]),
)
const mockEvent = {
  preventDefault: jest.fn(() => mockTrace.push(['prevent'])),
  stopPropagation: jest.fn(() => mockTrace.push(['stop'])),
} as unknown as GestureResponderEvent

jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_t, name) => ({[String(name)]: true})}),
  useTheme: () => ({
    name: 'dark',
    palette: {negative_600: 'red-dark', negative_500: 'red-light'},
    atoms: {
      bg_contrast_25: {backgroundColor: 'bg25'},
      bg_contrast_50: {backgroundColor: 'bg50'},
      text_contrast_medium: {color: 'medium'},
    },
  }),
  select: (name: string, choices: Record<string, string>) => choices[name],
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({hasSession: mockHasSession}),
}))
jest.mock('@tanstack/react-query', () => ({
  ...jest.requireActual<object>('@tanstack/react-query'),
  useQueryClient: () => mockQueryClient,
}))
jest.mock('#/state/queries/feedSourceInfo', () => ({
  precacheFeedFromGeneratorView: (client: unknown, record: unknown) =>
    mockPrecache(client, record),
}))
jest.mock('#/state/queries/preferences', () => ({
  usePreferencesQuery: () => ({data: mockPreferences}),
  useAddSavedFeedsMutation: () => ({
    isPending: mockPending,
    mutateAsync: mockSave,
  }),
  useRemoveFeedMutation: () => ({isPending: false, mutateAsync: mockRemove}),
}))
jest.mock('#/components/Link', () => ({
  Link: (
    props: Record<PropertyKey, unknown> & {
      children: ReactNode | (() => ReactNode)
    },
  ) => {
    mockLink(props)
    return (
      <MockView>
        {typeof props.children === 'function'
          ? props.children()
          : props.children}
      </MockView>
    )
  },
}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  UserAvatar: (props: Record<string, unknown>) => {
    mockAvatar(props)
    return <MockText>avatar</MockText>
  },
}))
jest.mock('#/components/RichText', () => ({
  RichText: (props: Record<PropertyKey, unknown>) => {
    mockRich(props)
    return <MockText>rich text</MockText>
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: {children: ReactNode}) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Button', () => ({
  Button: (props: ButtonProps & Record<PropertyKey, unknown>) => {
    mockButton(props)
    return <MockView>{props.children}</MockView>
  },
  ButtonText: ({children}: {children: ReactNode}) => (
    <MockText>{children}</MockText>
  ),
  ButtonIcon: (props: Record<string, unknown>) => {
    mockIcon(props)
    return <MockView />
  },
}))
jest.mock('#/components/Prompt', () => ({
  usePromptControl: () => mockControl,
  Basic: (props: Parameters<typeof mockPrompt>[0]) => {
    mockPrompt(props)
    return null
  },
}))
jest.mock('#/components/Toast', () => ({
  show: (message: string, options?: unknown) => mockToast(message, options),
}))
jest.mock('#/logger', () => ({
  logger: {error: (e: unknown, metadata: unknown) => mockError(e, metadata)},
}))
jest.mock('#/features/liveEvents/LiveEventContext', () => ({
  useActiveLiveEventFeedUris: () => mockLive,
}))
jest.mock('#/components/icons/SvgIconLive', () => ({
  Live_Stroke2_Corner0_Rounded: () => <MockText>live icon</MockText>,
}))
jest.mock('#/components/icons/SvgIconPin', () => ({
  Pin_Stroke2_Corner0_Rounded: () => <MockText>pin icon</MockText>,
}))
jest.mock('#/components/icons/SvgIconTrash', () => ({
  Trash_Stroke2_Corner0_Rounded: () => <MockText>trash icon</MockText>,
}))
jest.mock('#/components/Loader', () => ({
  Loader: () => <MockText>loader</MockText>,
}))

const element = (children: ReactNode) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
type View = Parameters<typeof FeedCard.Default>[0]['view']
const view = mockView as unknown as View
const props = {view, pin: true, onSavedFeedChange: mockChange}
async function press(action: () => void) {
  await act(async () => {
    action()
    await Promise.resolve()
  })
}

beforeEach(() => {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockPreferences = undefined
  mockHasSession = true
  mockPending = false
  mockLive = new Set()
  i18n.loadAndActivate({locale: 'en', messages: en})
})

test('default card forwards route, raw SDK record, avatar, actual rich text and plural count', async () => {
  mockLive.add(view.uri)
  const rendered = await renderAsync(
    element(<FeedCard.Default view={view} onSavedFeedChange={mockChange} />),
  )
  expect(mockPrecache.mock.lastCall?.[1]).toBe(mockView)
  expect(mockPrecache.mock.lastCall?.[0]).toBe(mockQueryClient)
  expect(mockLink.mock.lastCall?.[0]).toMatchObject({
    label: 'Test feed',
    to: '/profile/creator.test/feed/feed123',
    style: [{flex_col: true}],
  })
  expect(mockAvatar.mock.lastCall?.[0]).toEqual({
    type: 'algo',
    size: 40,
    avatar: 'avatar.png',
  })
  expect(mockRich.mock.lastCall?.[0].value).toBeInstanceOf(RichTextApi)
  expect(mockRich.mock.lastCall?.[0].disableLinks).toBe(true)
  expect(rendered.getByText('Test feed')).toBeTruthy()
  expect(rendered.getByText('Happening now')).toBeTruthy()
  expect(rendered.getByText('Liked by 2 users')).toBeTruthy()
  await rendered.unmountAsync()
})

test('link and description rest props preserve overrides, symbol and render callback identity', async () => {
  const symbol = Symbol('rest')
  const marker = Symbol('value')
  const child = () => <MockText>render prop</MockText>
  const open = {
    view,
    children: child,
    to: '/override',
    label: 'custom',
    [symbol]: marker,
  }
  const rendered = await renderAsync(
    element(
      <>
        <FeedCard.Link {...open} />
        <FeedCard.Description
          description="https://example.com"
          disableLinks={false}
        />
      </>,
    ),
  )
  expect(mockLink.mock.lastCall?.[0].children).toBe(child)
  expect(mockLink.mock.lastCall?.[0][symbol]).toBe(marker)
  expect(mockLink.mock.lastCall?.[0].to).toBe('/override')
  expect(mockLink.mock.lastCall?.[0]).not.toHaveProperty('view')
  expect(mockRich.mock.lastCall?.[0].disableLinks).toBe(false)
  expect(rendered.getByText('render prop')).toBeTruthy()
  await rendered.unmountAsync()
})

test('no session renders no save button; empty description and zero/one plural preserve semantics', async () => {
  mockHasSession = false
  const rendered = await renderAsync(
    element(
      <>
        <FeedCard.SaveButton {...props} />
        <FeedCard.Description description="" />
        <FeedCard.Likes count={1} />
        <FeedCard.Likes count={Number.NaN} />
      </>,
    ),
  )
  expect(mockButton).not.toHaveBeenCalled()
  expect(mockRich).not.toHaveBeenCalled()
  expect(rendered.getByText('Liked by 1 user')).toBeTruthy()
  expect(rendered.getByText('Liked by 0 users')).toBeTruthy()
  await rendered.unmountAsync()
})

test('pin mutation and callbacks retain original event order and payload', async () => {
  const rendered = await renderAsync(
    element(<FeedCard.SaveButton {...props} />),
  )
  expect(mockButton.mock.lastCall?.[0]).toMatchObject({
    disabled: false,
    color: 'primary',
    size: 'small',
    variant: 'solid',
  })
  await press(() => mockButton.mock.lastCall?.[0].onPress(mockEvent))
  expect(mockTrace).toEqual([
    ['prevent'],
    ['stop'],
    ['save', [{type: 'feed', value: view.uri, pinned: true}]],
    ['change', 'pin'],
    ['toast', 'Feeds updated!', undefined],
  ])
  await rendered.unmountAsync()
})

test('saved record removal waits for prompt and preserves exact record/ref identity', async () => {
  mockPreferences = {savedFeeds: [mockSaved]}
  const rendered = await renderAsync(
    element(<FeedCard.SaveButton {...props} pin={false} text={false} />),
  )
  expect(mockButton.mock.lastCall?.[0].color).toBe('secondary')
  expect(mockPrompt.mock.lastCall?.[0].control).toBe(mockControl)
  await press(() => mockButton.mock.lastCall?.[0].onPress(mockEvent))
  expect(mockTrace).toEqual([['prevent'], ['stop'], ['open']])
  mockTrace.length = 0
  await press(() => mockPrompt.mock.lastCall?.[0].onConfirm(mockEvent))
  expect(mockRemove.mock.lastCall?.[0]).toBe(mockSaved)
  expect(mockTrace).toEqual([
    ['prevent'],
    ['stop'],
    ['remove', mockSaved],
    ['change', 'unsave'],
    ['toast', 'Feeds updated!', undefined],
  ])
  await rendered.unmountAsync()
})

test('native rejection and synchronous callback throw retain raw identity and notification ordering', async () => {
  const raw = Symbol('raw rejected reason')
  mockSave.mockImplementationOnce(input => {
    mockTrace.push(['save', input])
    // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- exercise raw JS rejection identity
    return Promise.reject(raw)
  })
  const rendered = await renderAsync(
    element(<FeedCard.SaveButton {...props} />),
  )
  await press(() => mockButton.mock.lastCall?.[0].onPress(mockEvent))
  expect(mockError.mock.lastCall?.[0]).toBe(raw)
  expect(mockTrace.map(([action]) => action)).toEqual([
    'prevent',
    'stop',
    'save',
    'error',
    'toast',
  ])
  expect(mockTrace.at(-1)).toEqual([
    'toast',
    'Failed to update feeds',
    {type: 'error'},
  ])
  mockTrace.length = 0
  mockChange.mockImplementationOnce(action => {
    mockTrace.push(['change', action])
    // oxlint-disable-next-line typescript/only-throw-error -- exercise native catch of raw JS values
    throw raw
  })
  await press(() => mockButton.mock.lastCall?.[0].onPress(mockEvent))
  expect(mockError.mock.lastCall?.[0]).toBe(raw)
  expect(mockTrace.map(([action]) => action)).toEqual([
    'prevent',
    'stop',
    'save',
    'change',
    'error',
    'toast',
  ])
  await rendered.unmountAsync()
})

test('list save payload, pending and button overrides match original open props', async () => {
  const list = {
    ...view,
    uri: 'at://did:plc:creator/app.bsky.graph.list/list123',
  } as unknown as Parameters<typeof FeedCard.SaveButton>[0]['view']
  const override = jest.fn()
  const symbol = Symbol('button')
  const marker = Symbol('marker')
  mockPending = true
  const rendered = await renderAsync(
    element(
      <FeedCard.SaveButton
        view={list}
        pin={false}
        onSavedFeedChange={mockChange}
      />,
    ),
  )
  expect(mockButton.mock.lastCall?.[0].disabled).toBe(true)
  await press(() => mockButton.mock.lastCall?.[0].onPress(mockEvent))
  expect(mockSave.mock.lastCall?.[0]).toEqual([
    {type: 'list', value: list.uri, pinned: false},
  ])
  expect(mockChange).toHaveBeenLastCalledWith('save')
  await rendered.rerenderAsync(
    element(
      <FeedCard.SaveButton
        {...{view: list, onPress: override, [symbol]: marker}}
      />,
    ),
  )
  expect(mockButton.mock.lastCall?.[0].onPress).toBe(override)
  expect(mockButton.mock.lastCall?.[0][symbol]).toBe(marker)
  await rendered.unmountAsync()
})

test('German catalog and handleless profile href use original message and DID fallback', async () => {
  i18n.loadAndActivate({locale: 'de', messages: de})
  const handleless = {
    ...view,
    creator: {...view.creator, handle: ''},
  } as unknown as View
  expect(FeedCard.createProfileFeedHref({feed: handleless})).toBe(
    '/profile/did:plc:creator/feed/feed123',
  )
  const rendered = await renderAsync(element(<FeedCard.Likes count={2} />))
  expect(rendered.getByText('Gefällt 2 Nutzern')).toBeTruthy()
  await rendered.unmountAsync()
})
