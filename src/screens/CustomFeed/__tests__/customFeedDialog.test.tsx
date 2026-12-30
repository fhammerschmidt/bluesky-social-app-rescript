import {createElement, isValidElement} from 'react'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {DialogInner} from '../components/CustomFeedDialogInner'

type Props = Parameters<typeof DialogInner>[0]
const mockTrace: unknown[] = []
const mockReason = Symbol('raw failure')
const mockMarker = Symbol('view property')
const mockView = {
  uri: 'at://did:plc:abc/app.bsky.feed.generator/test',
  cid: 'cid',
  displayName: 'Synthetic feed',
  [mockMarker]: 'retained',
}
const mockDescription = {text: 'Synthetic rich text', facets: []}
const mockInfo = {
  type: 'feed',
  view: mockView,
  uri: mockView.uri,
  cid: mockView.cid,
  creatorDid: 'did:plc:abc',
  creatorHandle: 'example.test',
  displayName: 'Synthetic feed',
  description: mockDescription,
  avatar: null,
  route: {href: '/profile/example.test/feed/test'},
}
let mockHasSession = true
let mockPending = false
let mockFail = ''
let mockButtons = new Map<string, Record<string, unknown>>()
let mockLinks = new Map<string, Record<string, unknown>>()
let mockReport: Record<string, unknown> | undefined
const readMockReport = (): Record<string, unknown> | undefined => mockReport
let mockRich: unknown
let mockCloseCallback: (() => void) | undefined
const mockOpenShare = () => {
  mockTrace.push('openShare')
}
const mockControl = {
  close: (cb?: () => void) => {
    mockTrace.push(['close', cb === mockOpenShare])
    mockCloseCallback = cb
  },
}
const mockReportControl = {
  open: () => {
    mockTrace.push('report')
  },
}
const mockSetLike = (uri: string) => {
  mockTrace.push(['setLike', uri])
  if (mockFail === 'set') {
    // oxlint-disable-next-line typescript/only-throw-error -- exact arbitrary native error
    throw mockReason
  }
}
const mockPin = () => {
  mockTrace.push('pin')
}
const mockAnalytics = {
  metric: (name: string, props: unknown) => {
    mockTrace.push(['metric', name, props])
    if (mockFail === 'metric') {
      // oxlint-disable-next-line typescript/only-throw-error -- exact arbitrary native error
      throw mockReason
    }
  },
}
const mockHaptics = {
  tap: () => {
    mockTrace.push('tap')
    if (mockFail === 'tap') {
      // oxlint-disable-next-line typescript/only-throw-error -- exact arbitrary native error
      throw mockReason
    }
  },
}
const mockMutation = (kind: string, p: unknown) => {
  mockTrace.push([kind, p])
  if (mockFail === kind) {
    // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- raw native rejection oracle
    return Promise.reject(mockReason)
  }
  return Promise.resolve(
    kind === 'like' ? {uri: 'synthetic://like'} : undefined,
  )
}
const mockLike = (p: unknown) => mockMutation('like', p)
const mockUnlike = (p: unknown) => mockMutation('unlike', p)
jest.mock('#/alf', () => ({
  useTheme: () => ({
    atoms: {text_contrast_medium: {color: '#777'}},
    palette: {pink: '#ff00ee'},
  }),
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/state/session', () => ({
  useSession: () => ({hasSession: mockHasSession}),
}))
jest.mock('#/lib/haptics/Haptics', () => ({useHaptics: () => mockHaptics}))
jest.mock('#/lib/constants', () => ({TRENDING_HANDLE: 'trending.example'}))
jest.mock('#/components/Dialog', () => ({useDialogContext: () => mockControl}))
jest.mock('#/state/queries/like', () => ({
  useLikeMutation: () => ({mutateAsync: mockLike, isPending: mockPending}),
  useUnlikeMutation: () => ({mutateAsync: mockUnlike, isPending: mockPending}),
}))
jest.mock('#/lib/routes/links', () => ({
  makeProfileLink: (p: {did: string; handle: string}) => '/profile/' + p.did,
  makeCustomFeedLink: (did: string, rkey: string, suffix: string) =>
    '/profile/' + did + '/feed/' + rkey + '/' + suffix,
}))
jest.mock('#/lib/sharing', () => ({
  shareUrl: (url: string) => {
    mockTrace.push(['share', url])
    return Promise.resolve()
  },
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
jest.mock('#/components/Button', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Button: (
      props: Record<string, unknown> & {
        label: string
        children: React.ReactNode
      },
    ) => {
      mockButtons.set(props.label, props)
      return R.createElement(RN.View, {testID: props.label}, props.children)
    },
    ButtonIcon: () => null,
    ButtonText: RN.Text,
  }
})
jest.mock('#/components/Link', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  return {
    InlineLinkText: (
      props: Record<string, unknown> & {
        label: string
        children: React.ReactNode
      },
    ) => {
      mockLinks.set(props.label, props)
      return R.createElement(RN.Text, {testID: props.label}, props.children)
    },
  }
})
jest.mock('#/view/com/util/UserAvatar', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    UserAvatar: (p: Record<string, unknown>) =>
      R.createElement(View, {testID: 'avatar', ...p}),
  }
})
jest.mock('#/components/Divider', () => ({Divider: () => null}))
jest.mock('#/components/RichText', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    RichText: ({value}: {value: {text: string}}) => {
      mockRich = value
      return R.createElement(Text, null, value.text)
    },
  }
})
jest.mock('#/components/moderation/ReportDialog', () => {
  const mock = {
    useReportDialogControl: () => mockReportControl,
    ReportDialog: (props: Record<string, unknown>) => {
      mockReport = props
      return null
    },
  }
  return {...mock, make: mock.ReportDialog}
})
function normalize(v: unknown): unknown {
  if (typeof v === 'function') return '[function]'
  if (isValidElement(v))
    return {
      type: typeof v.type === 'string' ? v.type : 'component',
      props: normalize(v.props),
    }
  if (Array.isArray(v)) return v.map(normalize)
  if (v && typeof v === 'object')
    return Object.fromEntries(
      Reflect.ownKeys(v).map(key => [key, normalize(Reflect.get(v, key))]),
    )
  return v
}
type Scenario = {
  locale: 'en' | 'de'
  liked: boolean
  trending: boolean
  session: boolean
  pinned: boolean
  pending: boolean
  count: number
  nativeShare: boolean
  fail?: string
  action?: 'like' | 'share' | 'report' | 'pin' | 'creator' | 'likedBy'
  missingView?: boolean
}
async function run(Component: typeof DialogInner, scenario: Scenario) {
  const {
    locale,
    liked,
    trending,
    session,
    pinned,
    pending,
    count,
    nativeShare,
    fail = '',
    action,
    missingView,
  } = scenario
  mockTrace.length = 0
  mockButtons = new Map()
  mockLinks = new Map()
  mockReport = undefined
  mockRich = undefined
  mockCloseCallback = undefined
  mockHasSession = session
  mockPending = pending
  mockFail = fail
  const info = {
    ...mockInfo,
    creatorHandle: trending ? 'trending.example' : mockInfo.creatorHandle,
    view: missingView ? undefined : mockView,
  }
  const props = {
    info,
    likeUri: liked ? 'synthetic://like' : '',
    setLikeUri: mockSetLike,
    likeCount: count,
    isPinned: pinned,
    isTrending: trending,
    onTogglePinned: mockPin,
    isFeedStateChangePending: pending,
    onOpenShareSheet: nativeShare ? mockOpenShare : undefined,
  } as unknown as Props
  const i18n = setupI18n({locale, messages: {en: {}, de}})
  const screen = render(
    createElement(I18nProvider, {i18n}, createElement(Component, props)),
  )
  const tree = normalize(screen.toJSON())
  const buttonProps = normalize([...mockButtons.entries()])
  const linkProps = normalize([...mockLinks.entries()])
  const reportIdentity = readMockReport()?.control === mockReportControl
  const subject = readMockReport()?.subject as
    Record<PropertyKey, unknown> | undefined
  const richIdentity = mockRich === mockDescription
  if (action) {
    const translations = {
      like:
        locale === 'en'
          ? 'Like this feed'
          : 'Diesen Feed mit „Gefällt mir“ markieren',
      share: locale === 'en' ? 'Share this feed' : 'Diesen Feed teilen',
      report: locale === 'en' ? 'Report feed' : 'Feed melden',
      pin: locale === 'en' ? (pinned ? 'Unpin feed' : 'Pin feed') : '',
      creator: '',
      likedBy: '',
    }
    // Explicit button/link labels are stable in English; localized render cases
    // exercise actual catalogs independently from action cases.
    const key = translations[action]
    const target =
      action === 'creator'
        ? [...mockLinks.values()][0]
        : action === 'likedBy'
          ? [...mockLinks.values()][1]
          : mockButtons.get(key)
    if (!target)
      throw Error(
        'No action ' +
          action +
          '; actual ' +
          [...mockButtons.keys()].join(', '),
      )
    await act(async () => {
      ;(target.onPress as () => unknown)()
      for (let i = 0; i < 8; i++) {
        await Promise.resolve()
        mockTrace.push(['turn', i])
      }
      if (action === 'share') mockCloseCallback?.()
    })
  }
  const out = {
    tree,
    buttonProps,
    linkProps,
    reportIdentity,
    subject,
    richIdentity,
    trace: [...mockTrace],
  }
  screen.unmount()
  return out
}
const defaults: Scenario = {
  locale: 'en',
  liked: false,
  trending: false,
  session: true,
  pinned: false,
  pending: false,
  count: 2,
  nativeShare: false,
}
const withoutTurns = (trace: unknown[]) =>
  trace.filter(x => !Array.isArray(x) || x[0] !== 'turn')
test('localized dialog preserves raw report subject and RichText reference', async () => {
  for (const locale of ['en', 'de'] as const) {
    const result = await run(DialogInner, {...defaults, locale})
    expect(result.richIdentity).toBe(true)
    expect(result.reportIdentity).toBe(true)
    expect(result.subject).toEqual({
      ...mockView,
      $type: 'app.bsky.feed.defs#generatorView',
    })
    expect(
      Object.getOwnPropertyDescriptor(result.subject, mockMarker)?.value,
    ).toBe('retained')
    expect(mockView).not.toHaveProperty('$type')
  }
  expect(
    (await run(DialogInner, {...defaults, missingView: true})).subject,
  ).toBeUndefined()
  expect(
    (await run(DialogInner, {...defaults, session: false})).subject,
  ).toBeUndefined()
})
test.each([false, true])(
  'like state=%s updates only after native await',
  async liked => {
    const result = await run(DialogInner, {...defaults, liked, action: 'like'})
    expect(withoutTurns(result.trace)).toEqual([
      'tap',
      liked
        ? ['unlike', {uri: 'synthetic://like'}]
        : ['like', {uri: mockInfo.uri, cid: mockInfo.cid}],
      ['setLike', liked ? '' : 'synthetic://like'],
      ['metric', liked ? 'feed:unlike' : 'feed:like', {feedUrl: mockInfo.uri}],
    ])
  },
)
test.each(['like', 'tap', 'set', 'metric'])(
  'raw like failure %s is logged without normalization',
  async fail => {
    const result = await run(DialogInner, {...defaults, action: 'like', fail})
    expect(result.trace).toContainEqual([
      'toast',
      'There was an issue contacting the server, please check your internet connection and try again.',
      {type: 'error'},
    ])
    expect(result.trace).toContainEqual([
      'log',
      'Failed to toggle like',
      {message: mockReason},
    ])
  },
)
test('native share closes first with exact callback, system share preserves URL', async () => {
  const native = await run(DialogInner, {
    ...defaults,
    action: 'share',
    nativeShare: true,
  })
  expect(withoutTurns(native.trace)).toEqual([
    'tap',
    ['metric', 'feed:share', {feedUrl: mockInfo.uri}],
    ['close', true],
    'openShare',
  ])
  const web = await run(DialogInner, {...defaults, action: 'share'})
  expect(withoutTurns(web.trace)).toEqual([
    'tap',
    ['metric', 'feed:share', {feedUrl: mockInfo.uri}],
    ['share', 'https://bsky.app/profile/example.test/feed/test'],
  ])
})
test.each(['creator', 'likedBy', 'report', 'pin'] as const)(
  'dialog action %s',
  async action => {
    const result = await run(DialogInner, {...defaults, action})
    expect(withoutTurns(result.trace)).toEqual(
      action === 'creator' || action === 'likedBy'
        ? [['close', false]]
        : [action],
    )
  },
)
