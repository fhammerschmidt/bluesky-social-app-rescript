import {createElement, isValidElement} from 'react'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {type DialogInner} from '../components/CustomFeedDialogInner'
import {
  CustomFeedHeader,
  CustomFeedHeaderSkeleton,
} from '../components/CustomFeedHeader'

type Props = Parameters<typeof CustomFeedHeader>[0]
type DialogProps = Parameters<typeof DialogInner>[0]
const mockTrace: unknown[] = []
const mockReason = Symbol('native raw failure')
const mockMarker = Symbol('saved feed extra')
const mockInfo = {
  type: 'feed',
  uri: 'at://did:plc:abc/app.bsky.feed.generator/test',
  creatorDid: 'did:plc:abc',
  creatorHandle: 'example.test',
  displayName: 'Synthetic feed',
  avatar: 'synthetic://avatar',
  likeUri: null as string | null,
  likeCount: 3,
  route: {href: '/profile/example.test/feed/test'},
}
let mockPreferences: unknown
let mockPinned = false
let mockConfig: {
  type: string
  value: string
  pinned: boolean
  id: string
  [mockMarker]: string
}
let mockFail = ''
let mockNative = true
let mockHasSession = true
let mockWide = true
let mockHovered = false
let mockPressed = false
let mockPending: [boolean, boolean, boolean] = [false, false, false]
let mockDialogIndex = 0
let mockButtons = new Map<string, Record<string, unknown>>()
let mockMenu = new Map<string, Record<string, unknown>>()
let mockDialog: DialogProps
let mockShare: Record<string, unknown> | undefined
let mockTriggerProps: Record<PropertyKey, unknown>
let mockRenderContent: unknown
const mockTriggerMarker = Symbol('menu trigger')
const mockTriggerHandler = () => mockTrace.push('trigger')
const mockAnalytics = {
  metric: (name: string, props: unknown) => {
    mockTrace.push(['metric', name, props])
    if (mockFail === 'metric') {
      // oxlint-disable-next-line typescript/only-throw-error -- raw native rejection oracle
      throw mockReason
    }
  },
}
const mockHaptics = {
  confirm: () => {
    mockTrace.push('confirm')
    if (mockFail === 'confirm') {
      // oxlint-disable-next-line typescript/only-throw-error -- raw native rejection oracle
      throw mockReason
    }
  },
  tap: () => {
    mockTrace.push('tap')
  },
}
const mockControls = [
  {
    id: 'info',
    open: () => {
      mockTrace.push('info-open')
    },
  },
  {
    id: 'share',
    open: () => {
      mockTrace.push('share-open')
    },
  },
]
const mockMutation = (kind: string, p: unknown) => {
  mockTrace.push([kind, kind === 'remove' ? p === mockConfig : p])
  if (mockFail === kind) {
    // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- raw native mutation rejection oracle
    return Promise.reject(mockReason)
  }
  return Promise.resolve({unexpected: 'discard'})
}
const mockAdd = (p: unknown) => mockMutation('add', p)
const mockRemove = (p: unknown) => mockMutation('remove', p)
const mockUpdate = (p: unknown) => mockMutation('update', p)
function mockMutationHook(
  kind: string,
  index: number,
  fn: (p: unknown) => Promise<unknown>,
) {
  return {
    get mutateAsync() {
      mockTrace.push(kind + ':mutate')
      return fn
    },
    get isPending() {
      mockTrace.push(kind + ':pending')
      return mockPending[index]
    },
  }
}
jest.mock('#/alf', () => ({
  useTheme: () => ({
    atoms: {
      bg: {backgroundColor: '#fff'},
      bg_contrast_25: {backgroundColor: '#ddd'},
      text_contrast_low: {color: '#aaa'},
      text_contrast_high: {color: '#333'},
    },
    palette: {primary_500: '#0099ff', pink: '#ff00ee'},
  }),
  useBreakpoints: () => ({gtMobile: mockWide}),
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  web: (style: unknown) => (mockNative ? undefined : style),
}))
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
  get IS_WEB() {
    return !mockNative
  },
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/lib/haptics/Haptics', () => ({useHaptics: () => mockHaptics}))
jest.mock('#/state/session', () => ({
  useSession: () => ({hasSession: mockHasSession}),
}))
jest.mock('#/state/queries/preferences', () => ({
  usePreferencesQuery: () => ({
    get data() {
      mockTrace.push('preferences:data')
      return mockPreferences
    },
  }),
  useAddSavedFeedsMutation: () => mockMutationHook('add', 0, mockAdd),
  useRemoveFeedMutation: () => mockMutationHook('remove', 1, mockRemove),
  useUpdateSavedFeedsMutation: () => mockMutationHook('update', 2, mockUpdate),
}))
jest.mock('#/logger', () => ({
  logger: {error: (...a: unknown[]) => mockTrace.push(['log', ...a])},
}))
jest.mock('#/components/Toast', () => ({
  show: (...a: unknown[]) => mockTrace.push(['toast', ...a]),
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Layout', () => {
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Center: RN.View,
    Header: {
      Outer: RN.View,
      BackButton: RN.View,
      Content: RN.View,
      Slot: RN.View,
    },
  }
})
jest.mock('#/components/Dialog/DialogContent', () => {
  const dialog = jest.requireMock<typeof import('#/components/Dialog')>(
    '#/components/Dialog',
  )
  return {HandleView$make: dialog.Handle, CloseView$make: dialog.Close}
})
jest.mock('#/components/Dialog', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  return {
    useDialogControl: () => {
      const ref = R.useRef<(typeof mockControls)[number] | null>(null)
      if (!ref.current) ref.current = mockControls[mockDialogIndex++ % 2]
      return ref.current
    },
    Outer: RN.View,
    Handle: RN.View,
    ScrollableInner: RN.View,
  }
})
jest.mock('#/components/Button', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Button: (
      props: Record<string, unknown> & {
        label: string
        children:
          | React.ReactNode
          | ((s: {hovered: boolean; pressed: boolean}) => React.ReactNode)
      },
    ) => {
      mockButtons.set(props.label, props)
      if (Reflect.has(props, mockTriggerMarker)) mockTriggerProps = props
      const children =
        typeof props.children === 'function'
          ? props.children({hovered: mockHovered, pressed: mockPressed})
          : props.children
      if (typeof props.children === 'function')
        mockRenderContent = mockNormalize(children)
      return R.createElement(RN.View, {testID: props.label}, children)
    },
    ButtonIcon: () => null,
  }
})
jest.mock('#/components/Menu', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Root: RN.View,
    Outer: RN.View,
    Trigger: ({
      children,
    }: {
      children: (x: {props: Record<PropertyKey, unknown>}) => React.ReactNode
    }) =>
      children({
        props: {
          testID: 'raw-trigger',
          onPress: mockTriggerHandler,
          [mockTriggerMarker]: 42,
        },
      }),
    Item: (
      props: Record<string, unknown> & {
        label: string
        children: React.ReactNode
      },
    ) => {
      mockMenu.set(props.label, props)
      return R.createElement(RN.View, {testID: props.label}, props.children)
    },
    ItemText: RN.Text,
    ItemIcon: () => null,
  }
})
jest.mock('#/view/com/util/UserAvatar', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  return {
    UserAvatar: (p: Record<string, unknown>) =>
      R.createElement(RN.View, {testID: 'avatar', ...p}),
  }
})
jest.mock('../components/CustomFeedDialogInner', () => {
  const make = (props: DialogProps) => {
    mockDialog = props
    return null
  }
  return {DialogInner: make, make}
})
jest.mock('#/components/ShareDialog/ShareSheet', () => {
  const ShareSheet = (props: Record<string, unknown>) => {
    mockShare = props
    return null
  }
  return {ShareSheet, make: ShareSheet}
})
function mockNormalize(v: unknown): unknown {
  if (typeof v === 'function') return '[function]'
  if (isValidElement(v))
    return {
      type: typeof v.type === 'string' ? v.type : 'component',
      props: mockNormalize(v.props),
    }
  if (Array.isArray(v)) return v.map(mockNormalize)
  if (v && typeof v === 'object')
    return Object.fromEntries(
      Reflect.ownKeys(v).map(key => [key, mockNormalize(Reflect.get(v, key))]),
    )
  return v
}
type Scenario = {
  locale: 'en' | 'de'
  native: boolean
  trending: boolean
  session: boolean
  wide: boolean
  saved: 'none' | 'unpinned' | 'pinned'
  pending: [boolean, boolean, boolean]
  liked: boolean
  hovered: boolean
  pressed: boolean
  action?: 'pin' | 'menuPin' | 'remove' | 'info' | 'share' | 'like'
  fail?: string
  flipPinned?: boolean
}
async function run(Component: typeof CustomFeedHeader, scenario: Scenario) {
  const {
    locale,
    native,
    trending,
    session,
    wide,
    saved,
    pending,
    liked,
    hovered,
    pressed,
    action,
    fail = '',
    flipPinned,
  } = scenario
  mockTrace.length = 0
  mockNative = native
  mockHasSession = session
  mockWide = wide
  mockPending = pending
  mockHovered = hovered
  mockPressed = pressed
  mockFail = fail
  mockDialogIndex = 0
  mockButtons = new Map()
  mockMenu = new Map()
  mockShare = undefined
  mockRenderContent = undefined
  mockTriggerProps = {}
  mockPinned = saved === 'pinned'
  mockConfig = {
    type: 'feed',
    value: mockInfo.uri,
    id: 'existing',
    get pinned() {
      mockTrace.push('pinned:get')
      return mockPinned
    },
    [mockMarker]: 'retained',
  }
  mockPreferences =
    saved === 'none' ? {savedFeeds: []} : {savedFeeds: [mockConfig]}
  const info = {...mockInfo, likeUri: liked ? 'synthetic://like' : null}
  const props = {info, isTrending: trending} as unknown as Props
  const i18n = setupI18n({locale, messages: {en: {}, de}})
  const screen = render(
    createElement(I18nProvider, {i18n}, createElement(Component, props)),
  )
  const initial = {
    tree: mockNormalize(screen.toJSON()),
    buttons: mockNormalize([...mockButtons.entries()]),
    menu: mockNormalize([...mockMenu.entries()]),
    dialog: mockNormalize(mockDialog),
    share: mockNormalize(mockShare),
    renderContent: mockRenderContent,
    triggerIdentity: mockTriggerProps.onPress === mockTriggerHandler,
    triggerSymbol: mockTriggerProps[mockTriggerMarker],
    infoIdentity: mockDialog.info === info,
  }
  if (flipPinned) mockPinned = !mockPinned
  if (action) {
    const fn =
      action === 'pin'
        ? mockDialog.onTogglePinned
        : action === 'menuPin'
          ? mockMenu.get('Unpin from home')?.onPress
          : action === 'remove'
            ? mockMenu.get('Remove from my feeds')?.onPress
            : action === 'info'
              ? mockButtons.get('Open feed info screen')?.onPress
              : action === 'share'
                ? mockDialog.onOpenShareSheet
                : () =>
                    mockDialog.setLikeUri(liked ? '' : 'synthetic://new-like')
    if (typeof fn !== 'function') throw Error('Missing callback ' + action)
    await act(async () => {
      ;(fn as () => void)()
      for (let i = 0; i < 8; i++) {
        await Promise.resolve()
        mockTrace.push(['turn', i])
      }
    })
  }
  const after = {likeUri: mockDialog.likeUri, likeCount: mockDialog.likeCount}
  const trace = [...mockTrace]
  screen.unmount()
  return {initial, after, trace}
}
const defaults: Scenario = {
  locale: 'en',
  native: true,
  trending: false,
  session: true,
  wide: true,
  saved: 'none',
  pending: [false, false, false],
  liked: false,
  hovered: false,
  pressed: false,
}
test.each(['none', 'unpinned', 'pinned'] as const)(
  'saved state %s tracks all mutation fields',
  async saved => {
    const result = await run(CustomFeedHeader, {
      ...defaults,
      saved,
      pending: [true, false, true],
    })
    expect(
      result.trace.filter(
        x =>
          (typeof x === 'string' && x.endsWith(':pending')) ||
          (typeof x === 'string' && x.endsWith(':mutate')),
      ),
    ).toEqual([
      'add:mutate',
      'add:pending',
      'remove:mutate',
      'remove:pending',
      'update:mutate',
      'update:pending',
    ])
    expect(result.initial.dialog).toEqual(
      expect.objectContaining({
        isPinned: saved === 'pinned',
        isFeedStateChangePending: true,
      }),
    )
    expect(result.initial.infoIdentity).toBe(true)
    expect(result.initial.triggerIdentity).toBe(saved === 'pinned')
    expect(result.initial.triggerSymbol).toBe(
      saved === 'pinned' ? 42 : undefined,
    )
  },
)
const onlyActions = (trace: unknown[]) =>
  trace.filter(
    x =>
      (Array.isArray(x) && x[0] !== 'turn') ||
      x === 'confirm' ||
      x === 'tap' ||
      x === 'info-open' ||
      x === 'share-open',
  )
test('unsaved pin adds a pinned feed and reports successful metric', async () => {
  const result = await run(CustomFeedHeader, {...defaults, action: 'pin'})
  expect(onlyActions(result.trace)).toEqual([
    'confirm',
    ['add', [{type: 'feed', value: mockInfo.uri, pinned: true}]],
    ['toast', 'Pinned Synthetic feed to Home'],
    ['metric', 'feed:pin', {feedUrl: mockInfo.uri}],
  ])
})
test('pin update rereads native pinned getter at click time and retains raw own fields', async () => {
  const result = await run(CustomFeedHeader, {
    ...defaults,
    saved: 'pinned',
    action: 'menuPin',
    flipPinned: true,
  })
  expect(onlyActions(result.trace)).toEqual([
    'confirm',
    [
      'update',
      [
        {
          type: 'feed',
          value: mockInfo.uri,
          id: 'existing',
          pinned: true,
          [mockMarker]: 'retained',
        },
      ],
    ],
    ['toast', 'Pinned Synthetic feed to Home'],
    ['metric', 'feed:pin', {feedUrl: mockInfo.uri}],
  ])
  const confirmIndex = result.trace.indexOf('confirm')
  expect(result.trace.slice(confirmIndex + 1, confirmIndex + 3)).toEqual([
    'pinned:get',
    'pinned:get',
  ])
})
test('remove retains original saved record identity', async () => {
  const result = await run(CustomFeedHeader, {
    ...defaults,
    saved: 'pinned',
    action: 'remove',
  })
  expect(onlyActions(result.trace)).toEqual([
    'confirm',
    ['remove', true],
    ['toast', 'Removed from your feeds'],
    ['metric', 'feed:unsave', {feedUrl: mockInfo.uri}],
  ])
})
test.each(['add', 'confirm', 'metric'])('raw pin failure %s', async fail => {
  const result = await run(CustomFeedHeader, {...defaults, action: 'pin', fail})
  expect(result.trace).toContainEqual([
    'toast',
    'There was an issue contacting the server',
    {type: 'error'},
  ])
  expect(result.trace).toContainEqual([
    'log',
    'Failed to toggle pinned feed',
    {message: mockReason},
  ])
})
test('raw remove failure is logged and shows failure toast', async () => {
  const result = await run(CustomFeedHeader, {
    ...defaults,
    saved: 'pinned',
    action: 'remove',
    fail: 'remove',
  })
  expect(result.trace).toContainEqual([
    'log',
    'Failed to update feeds',
    {message: mockReason},
  ])
  expect(result.trace).toContainEqual([
    'toast',
    'There was an issue updating your feeds, please check your internet connection and try again.',
    {type: 'error'},
  ])
})
test('signed-out or trending header does not expose pin menu; native share includes original subject', async () => {
  const signedOut = await run(CustomFeedHeader, {
    ...defaults,
    saved: 'pinned',
    session: false,
  })
  const trending = await run(CustomFeedHeader, {
    ...defaults,
    saved: 'pinned',
    trending: true,
  })
  expect(signedOut.initial.menu).toEqual([])
  expect(trending.initial.menu).toEqual([])
  expect(signedOut.initial.share).toEqual(
    expect.objectContaining({
      subject: {
        type: 'feed',
        uri: mockInfo.uri,
        authorDid: mockInfo.creatorDid,
        url: 'https://bsky.app/profile/example.test/feed/test',
        title: '“Synthetic feed” feed by @example.test on Bluesky',
      },
    }),
  )
  expect(
    (await run(CustomFeedHeader, {...defaults, native: false})).initial.share,
  ).toBeUndefined()
})
test('info, share and optimistic like controls retain exact order', async () => {
  expect(
    onlyActions(
      (await run(CustomFeedHeader, {...defaults, action: 'info'})).trace,
    ),
  ).toEqual(['tap', 'info-open'])
  expect(
    onlyActions(
      (await run(CustomFeedHeader, {...defaults, action: 'share'})).trace,
    ),
  ).toEqual(['share-open'])
  expect(
    (await run(CustomFeedHeader, {...defaults, action: 'like'})).after,
  ).toEqual({likeUri: 'synthetic://new-like', likeCount: 4})
  expect(
    (await run(CustomFeedHeader, {...defaults, action: 'like', liked: true}))
      .after,
  ).toEqual({likeUri: '', likeCount: 2})
})
test('feed skeleton still renders a header', () => {
  const screen = render(createElement(CustomFeedHeaderSkeleton))
  expect(screen.toJSON()).toBeTruthy()
})
