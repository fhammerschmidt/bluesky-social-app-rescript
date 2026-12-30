import {createElement, type ReactNode} from 'react'
import {jsx} from 'react/jsx-runtime'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {render} from '@testing-library/react-native'

import {messages as en} from '#/locale/locales/en/messages'
const mockTrace: unknown[][] = []
let mockItems: Record<string, Record<string, unknown>> = {}
let mockNativeProps: Record<PropertyKey, unknown>
let mockSheet: Record<string, unknown>
let mockImage = true,
  mockStory = true,
  mockSaved = false
const mockClient = {sentinel: true}
const mockPrecacheResult = {precache: true}
const mockInstagram = {brand: 'instagram'}
let mockEmbedProps: Record<string, unknown> | undefined
let mockChatProps: Record<string, unknown> | undefined
let mockSession = true,
  mockMobile = true,
  mockWeb = true,
  mockDev = false,
  mockHide = false,
  mockAccess = 'full'
let mockDialogIndex = 0
let mockNavigatorResult: unknown
let mockNavigatorReject = false
let mockNavigatorThrow = false
const mockRaw = {
  get RE_EXN_ID() {
    throw new Error('must not inspect native reason')
  },
}
function throwMockRaw(): never {
  // oxlint-disable-next-line typescript/only-throw-error -- test raw JavaScript failure
  throw mockRaw
}
function mockReject(reason: unknown) {
  // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- test raw browser rejection
  return Promise.reject(reason)
}
const mockPost = {
  uri: 'at://did:plc:abcdefghijklmnopqrstuvwx/app.bsky.feed.post/abc',
  cid: 'cid',
  author: {did: 'did:plc:original'},
}
const mockAuthor = {did: 'did:plc:shadow', handle: 'shadow.test'}
const mockAnalytics = {
  metric(event: unknown, data: unknown) {
    mockTrace.push(['metric', this === mockAnalytics, event, data])
    return 'ignored'
  },
}
const mockEmbedControl = {
  open() {
    mockTrace.push(['openEmbed', this === mockEmbedControl])
    return 'ignored'
  },
}
const mockChatControl = {
  open() {
    mockTrace.push(['openChat', this === mockChatControl])
    return 'ignored'
  },
}
const mockNav = {
  navigate(name: unknown, params: unknown) {
    mockTrace.push(['navigate', this === mockNav, name, params])
    return 'ignored'
  },
}
const mockNavigator = {
  get share() {
    mockTrace.push(['shareGetter'])
    return function (this: unknown, options: unknown) {
      mockTrace.push(['nativeShare', this === mockNavigator, options])
      if (mockNavigatorThrow) throwMockRaw()
      return mockNavigatorReject
        ? mockReject(mockNavigatorResult)
        : Promise.resolve(mockNavigatorResult)
    }
  },
}
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/state/session', () => ({
  useSession: () => ({hasSession: mockSession}),
}))
jest.mock('#/alf', () => ({useBreakpoints: () => ({gtMobile: mockMobile})}))
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('#/storage/hooks/devMode', () => ({
  useDevMode: () => [mockDev, () => {}],
}))
jest.mock('#/ageAssurance', () => ({
  useAgeAssurance: () => ({
    state: {access: mockAccess},
    Access: {Full: 'full'},
  }),
}))
jest.mock('@react-navigation/native', () => ({useNavigation: () => mockNav}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () =>
    mockDialogIndex++ % 2 === 0 ? mockEmbedControl : mockChatControl,
}))
jest.mock('#/state/cache/profileShadow', () => ({
  useProfileShadow: (author: unknown) => {
    mockTrace.push(['shadow', author === mockPost.author])
    return mockAuthor
  },
}))
jest.mock('#/lib/routes/links', () => ({
  makeProfileLink: (author: unknown, ...args: unknown[]) => {
    mockTrace.push(['href', author === mockAuthor, args])
    return '/profile/shadow/post/abc'
  },
}))
jest.mock('#/lib/strings/urlHelpers', () => ({
  toShareUrl: (href: string) => {
    mockTrace.push(['url', href])
    return 'https://bsky.app/post/abc'
  },
}))
jest.mock('#/lib/sharing', () => ({
  shareUrl: (url: string) => {
    mockTrace.push(['shareUrl', url])
    return Promise.resolve()
  },
  simpleShareText: (text: string) => {
    mockTrace.push(['simpleShareText', text])
    return Promise.resolve()
  },
}))
jest.mock('#/components/PostControls/PostControlUtils', () => ({
  isPostLoggedInOnly: () => mockHide,
}))
jest.mock('#/components/Menu', () => {
  function Item(p: Record<string, unknown>) {
    'use no memo'
    mockItems[String(p.testID)] = p
    return p.children as ReactNode
  }
  function Container({children}: {children: ReactNode}) {
    return children
  }
  return {
    Item,
    Outer: Container,
    Group: Container,
    ItemText: Container,
    LabelText: Container,
    ItemIcon: () => null,
    Divider: () => null,
  }
})
jest.mock('#/components/dialogs/Embed', () => {
  const component = (p: Record<string, unknown>) => {
    mockEmbedProps = p
    return null
  }
  return {EmbedDialog: component, make: component}
})
jest.mock('#/components/dms/dialogs/ShareViaChatDialog', () => ({
  SendViaChatDialog: (p: Record<string, unknown>) => {
    mockChatProps = p
    return null
  },
}))
jest.mock('#/components/PostControls/ShareMenu/ShareSheetItems', () => {
  const ShareSheetItems = (props: Record<PropertyKey, unknown>) => {
    mockNativeProps = props
    return null
  }
  return {ShareSheetItems, make: ShareSheetItems}
})
jest.mock('#/components/icons/SvgIconArrowOutOfBox', () => ({
  ArrowOutOfBoxModified_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconChainLink', () => ({
  ChainLink_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconClipboard', () => ({
  Clipboard_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconCodeBrackets', () => ({
  CodeBrackets_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconPaperPlane', () => ({
  PaperPlane_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('@tanstack/react-query', () => ({useQueryClient: () => mockClient}))
jest.mock('#/state/queries/PostQueries', () => {
  const original = jest.requireMock<typeof import('#/state/queries/post')>(
    '#/state/queries/post',
  )
  return {
    ...jest.requireActual<typeof import('#/state/queries/PostQueries')>(
      '#/state/queries/PostQueries',
    ),
    precachePost: original.precachePost,
  }
})
jest.mock('#/state/queries/post', () => ({
  precachePost: (client: unknown, uri: unknown, post: unknown) => {
    mockTrace.push(['precache', client === mockClient, uri, post === mockPost])
    return mockPrecacheResult
  },
}))
jest.mock('#/components/PostControls/BookmarkButton', () => ({
  usePostBookmark: () => ({
    isBookmarked: mockSaved,
    toggleBookmark: () => {
      mockTrace.push(['toggleBookmark'])
      return Promise.resolve('saved')
    },
  }),
}))
jest.mock('#/features/postImage/useCanSharePostImage', () => ({
  useCanSharePostImage: () => mockImage,
}))
jest.mock('#/features/postImage/useInstagramStoryAvailable', () => ({
  useInstagramStoryAvailable: (props: {enabled: boolean}) => {
    mockTrace.push(['storyEnabled', props.enabled])
    return mockStory
  },
}))
jest.mock('#/components/ShareDialog/SharePlatformIcon', () => ({
  get INSTAGRAM_APPEARANCE() {
    return mockInstagram
  },
}))
jest.mock('#/components/ShareDialog/ShareSheet', () => {
  const ShareSheetOuter = (p: Record<string, unknown>) => {
    mockSheet = p
    return p.children as ReactNode
  }
  return {ShareSheetOuter, Outer$make: ShareSheetOuter}
})
jest.mock('#/components/icons/SvgIconBookmark', () => ({
  Bookmark_Filled_Corner0_Rounded: () => null,
  Bookmark_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconImage', () => ({
  Image_Stroke2_Corner2_Rounded: () => null,
}))
const Port: typeof import('./ShareMenuItems') = require('./ShareMenuItems.web.res.js')
const NativePort: typeof import('./ShareMenuItems') = require('./ShareMenuItems.res.js')
const i18n = setupI18n({locale: 'en', messages: {en}})
const wrapper = ({children}: {children: ReactNode}) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
type Props = React.ComponentProps<typeof Port.ShareMenuItems>
const record = {text: 'record'},
  richText = {text: 'rich'},
  onShare = function (this: unknown) {
    mockTrace.push(['onShare', this === mockPost])
    return 'ignored'
  }
const props = {
  testID: 'sentinel',
  post: mockPost as unknown as Props['post'],
  record: record as Props['record'],
  richText: richText as Props['richText'],
  timestamp: 'now',
  logContext: 'Post',
  onShare,
} as Props
function reset() {
  mockTrace.length = 0
  mockItems = {}
  mockEmbedProps = undefined
  mockChatProps = undefined
  mockDialogIndex = 0
}
const descriptor = Object.getOwnPropertyDescriptor(globalThis, 'navigator')!
function navigator(value: unknown) {
  Object.defineProperty(globalThis, 'navigator', {configurable: true, value})
}
afterAll(() => Object.defineProperty(globalThis, 'navigator', descriptor))
function snapshot(impl: typeof Port.ShareMenuItems) {
  reset()
  const view = render(createElement(impl, props), {wrapper})
  const out = {
    keys: Object.keys(mockItems),
    labels: Object.values(mockItems).map(p => p.label),
    embed: mockEmbedProps
      ? {
          control: mockEmbedProps.control === mockEmbedControl,
          postAuthor: mockEmbedProps.postAuthor === mockAuthor,
          record: mockEmbedProps.record === record,
          postUri: mockEmbedProps.postUri,
          postCid: mockEmbedProps.postCid,
          timestamp: mockEmbedProps.timestamp,
        }
      : undefined,
    chat: mockChatProps?.control === mockChatControl,
    trace: mockTrace.slice(),
  }
  view.unmount()
  return out
}
async function run(impl: typeof Port.ShareMenuItems, action: string) {
  reset()
  const view = render(createElement(impl, props), {wrapper})
  mockTrace.length = 0
  let result: unknown
  try {
    result =
      action === 'selectChat'
        ? (mockChatProps?.onSelectChat as (id: string) => unknown)('chat')
        : (mockItems[action].onPress as () => unknown)()
  } catch (e) {
    result = e === mockRaw ? 'same raw' : e
  }
  const immediate = mockTrace.slice()
  for (let i = 0; i < 5; i++) await Promise.resolve()
  const trace = mockTrace.slice()
  view.unmount()
  return {result, immediate, trace}
}
test('web sharing policy leaves copy link available for logged-in-only posts and gates other actions', () => {
  mockSession = true
  mockMobile = true
  mockWeb = true
  mockDev = true
  mockHide = true
  mockAccess = 'full'
  navigator(mockNavigator)
  const full = snapshot(Port.ShareMenuItems)
  expect(full.keys).toEqual([
    'postDropdownSendViaDMBtn',
    'postDropdownShareViaBtn',
    'postDropdownShareBtn',
    'postAtUriShareBtn',
    'postAuthorDIDShareBtn',
  ])
  expect(full.embed).toBeUndefined()
  mockAccess = 'limited'
  const limited = snapshot(Port.ShareMenuItems)
  expect(limited.keys).not.toContain('postDropdownSendViaDMBtn')
  mockMobile = false
  expect(snapshot(Port.ShareMenuItems).keys).not.toContain(
    'postDropdownShareViaBtn',
  )
})

test('browser share runs synchronously, class-checks cancellation, and copies on non-abort rejection', async () => {
  mockSession = true
  mockMobile = true
  mockWeb = true
  mockHide = false
  mockDev = false
  mockAccess = 'full'
  navigator(mockNavigator)
  mockNavigatorResult = undefined
  mockNavigatorReject = false
  mockNavigatorThrow = false
  const success = await run(Port.ShareMenuItems, 'postDropdownShareViaBtn')
  expect(success.immediate).toContainEqual([
    'nativeShare',
    true,
    {url: 'https://bsky.app/post/abc'},
  ])
  expect(success.immediate).toContainEqual(['onShare', false])
  expect(success.trace.at(-1)).toEqual([
    'metric',
    true,
    'share:nativeShare:result',
    {
      uri: mockPost.uri,
      authorDid: mockAuthor.did,
      entryPoint: 'ShareMenu',
      status: 'shared',
    },
  ])
  mockNavigatorReject = true
  mockNavigatorResult = new DOMException('abort', 'AbortError')
  const aborted = await run(Port.ShareMenuItems, 'postDropdownShareViaBtn')
  expect(aborted.trace.at(-1)).toMatchObject([
    'metric',
    true,
    'share:nativeShare:result',
    {status: 'dismissed'},
  ])
  expect(aborted.trace.some(event => event[0] === 'shareUrl')).toBe(false)
  for (const reason of [
    Object.assign(new Error('abort'), {name: 'AbortError'}),
    mockRaw,
  ]) {
    mockNavigatorResult = reason
    const failed = await run(Port.ShareMenuItems, 'postDropdownShareViaBtn')
    expect(failed.trace.at(-2)).toMatchObject([
      'metric',
      true,
      'share:nativeShare:result',
      {status: 'failed'},
    ])
    expect(failed.trace.at(-1)).toEqual([
      'shareUrl',
      'https://bsky.app/post/abc',
    ])
  }
  mockNavigatorThrow = true
  expect(
    (await run(Port.ShareMenuItems, 'postDropdownShareViaBtn')).result,
  ).toBe('same raw')
  mockNavigatorThrow = false
  mockNavigatorReject = false
})

test('native wrapper retains actual loose-spread props, symbols and references', () => {
  const symbol = Symbol('extra'),
    extra = {}
  const input = {
    ...props,
    [symbol]: extra,
    unknownField: extra,
    get style() {
      mockTrace.push(['style'])
      return {padding: 2}
    },
  }
  reset()
  const view = render(jsx(NativePort.ShareMenuItems, input))
  expect(mockNativeProps.post).toBe(props.post)
  expect(mockNativeProps.record).toBe(record)
  expect(mockNativeProps.richText).toBe(richText)
  expect(mockNativeProps.onShare).toBe(onShare)
  expect(mockNativeProps[symbol]).toBe(extra)
  expect(mockNativeProps.unknownField).toBe(extra)
  view.unmount()
})

test('native post sheet preserves image actions, route inputs and precache result', () => {
  const {ShareSheetItems} = jest.requireActual<
    typeof import('./ShareSheetItems')
  >('./ShareSheetItems.res.js')
  mockSession = true
  mockDev = true
  mockHide = true
  mockImage = true
  mockStory = true
  mockSaved = true
  reset()
  const view = render(
    createElement(ShareSheetItems, {
      ...props,
      postNumbering: {opThreadPostIndex: 2, opThreadPostCount: 7},
    }),
    {wrapper},
  )
  expect(mockSheet.subject).toEqual({
    type: 'post',
    uri: mockPost.uri,
    authorDid: mockAuthor.did,
    url: 'https://bsky.app/post/abc',
    title: 'Post by @shadow.test on Bluesky',
    loggedInOnlyNotice: 'This post is only visible to logged-in users.',
    chatEmbed: mockPost.uri,
  })
  const actions = mockSheet.actions as {
    id: string
    active?: boolean
    stayOpen?: boolean
    onPress: () => unknown
  }[]
  const tiles = mockSheet.appTiles as {
    id: string
    appearance: unknown
    onPress: () => unknown
  }[]
  expect(actions.map(a => a.id)).toEqual(['save', 'shareAsImage'])
  expect(actions[0]).toMatchObject({active: true, stayOpen: true})
  expect(tiles[0].appearance).toBe(mockInstagram)
  mockTrace.length = 0
  expect(actions[0].onPress()).toBeUndefined()
  tiles[0].onPress()
  expect(mockTrace).toEqual([
    ['toggleBookmark'],
    [
      'metric',
      true,
      'share:press:postImage',
      {uri: mockPost.uri, authorDid: mockAuthor.did, mode: 'story'},
    ],
    ['onShare', false],
    [
      'navigate',
      true,
      'PostImage',
      {
        name: mockAuthor.did,
        rkey: 'abc',
        mode: 'story',
        opThreadPostIndex: 2,
        opThreadPostCount: 7,
      },
    ],
  ])
  expect((mockSheet.onBeforeSendToChat as () => unknown)()).toBe(
    mockPrecacheResult,
  )
  mockTrace.length = 0
  ;(mockItems.postAtUriShareBtn.onPress as () => unknown)()
  expect(mockTrace).toEqual([['simpleShareText', mockPost.uri]])
  view.unmount()
})
