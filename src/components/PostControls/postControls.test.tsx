import {createElement, type ReactNode} from 'react'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render} from '@testing-library/react-native'

import {messages as en} from '#/locale/locales/en/messages'

type Props = React.ComponentProps<typeof import('./PostControls').PostControls>
type Captures = Record<string, Record<string, unknown>>
let mockCaptures: Captures = {}
const mockTrace: unknown[][] = []
let mockFailure: unknown
let mockFailureEnabled = false
const mockPhone = false
const mockRaw = {
  get RE_EXN_ID() {
    throw new Error('must not inspect native reason')
  },
}
const mockAbort = {
  get name() {
    mockTrace.push(['name'])
    return 'AbortError'
  },
}
const mockNameError = new Error('name getter failed')
const mockThrowName = {
  get name() {
    throw mockNameError
  },
}
const mockTheme = {palette: {pink: 'pink'}}
const mockAtoms = {
  flex_row: {flexDirection: 'row'},
  justify_between: {justifyContent: 'space-between'},
  align_center: {alignItems: 'center'},
  pt_2xs: {paddingTop: 2},
  gap_md: {gap: 8},
  flex_1: {flex: 1},
  align_start: {alignItems: 'flex-start'},
  justify_end: {justifyContent: 'flex-end'},
  gap_xs: {gap: 4},
  gap_sm: {gap: 6},
}
const mockAnalytics = {
  metric(event: unknown, data: unknown) {
    mockTrace.push(['metric', this === mockAnalytics, event, data])
    return 'ignored'
  },
}
const mockFeedItem = {
  item: {via: {uri: 'via', cid: 'cid'}},
  feedDescriptor: 'feed:descriptor',
  send(event: unknown) {
    mockTrace.push(['send', this === mockFeedItem, event])
    return 'ignored'
  },
}
const mockComposer = (params: unknown) => {
  mockTrace.push(['composer', params])
  return 'ignored'
}
const mockCapture = (action: unknown) => {
  mockTrace.push(['capture', action])
}
const mockRequireAuth = (cb: () => unknown) => {
  mockTrace.push(['authorize'])
  return cb()
}
const mockRun = (name: string) => {
  mockTrace.push([name])
  if (mockFailureEnabled) {
    // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- verify raw rejection identity
    return Promise.reject(mockFailure)
  }
  return Promise.resolve()
}
const mockLike = () => mockRun('like'),
  mockUnlike = () => mockRun('unlike'),
  mockRepost = () => mockRun('repost'),
  mockUnrepost = () => mockRun('unrepost')

const mockControl = (p: Record<string, unknown>) => {
  mockCaptures[String(p.testID)] = p
  return p.children as ReactNode
}
const mockLeaf = (name: string) => (p: Record<string, unknown>) => {
  mockCaptures[name] = p
  return null
}
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
  useBreakpoints: () => ({gtPhone: mockPhone}),
}))
jest.mock('#/env', () => ({IS_WEB: true}))
jest.mock('#/lib/haptics/Haptics', () => ({
  useHaptics: () => ({confirm: () => mockTrace.push(['confirm'])}),
}))
jest.mock('#/components/Menu', () => ({
  Item: mockControl,
  Group: ({children}: {children: ReactNode}) => children,
  ItemText: ({children}: {children: ReactNode}) => children,
  ItemIcon: () => null,
  Divider: () => null,
}))
jest.mock('#/lib/routes/links', () => ({
  makeProfileLink: () => '/profile/author/post/abc',
}))
jest.mock('#/lib/strings/urlHelpers', () => ({
  toShareUrl: () => 'https://bsky.app/post/abc',
}))
jest.mock('#/lib/sharing', () => ({
  shareUrl: (url: string) => {
    mockTrace.push(['shareUrl', url])
    return Promise.resolve()
  },
}))
jest.mock('#/components/icons/SvgIconRepost', () => ({
  Repost_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconChainLink', () => ({
  ChainLink_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconQuote', () => ({
  CloseQuote_Stroke2_Corner1_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconBookmark', () => ({
  Bookmark_Filled_Corner0_Rounded: () => null,
  Bookmark_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconArrowShareRight', () => ({
  ArrowShareRight_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/features/feedFeedback/FeedFeedback', () => ({
  useFeedItemFeedback: () => mockFeedItem,
}))
jest.mock('#/state/session', () => ({useRequireAuth: () => mockRequireAuth}))
jest.mock('#/lib/hooks/useOpenComposer', () => ({
  useOpenComposer: () => ({openComposer: mockComposer}),
}))
jest.mock('#/state/shell/progressGuide', () => ({
  ProgressGuideAction: {Like: 'like'},
  useProgressGuideControls: () => ({captureAction: mockCapture}),
}))
jest.mock('#/state/queries/post', () => ({
  usePostLikeMutationQueue: (...args: unknown[]) => {
    mockTrace.push(['queueLikeHook', ...args.slice(1)])
    return [mockLike, mockUnlike]
  },
  usePostRepostMutationQueue: (...args: unknown[]) => {
    mockTrace.push(['queueRepostHook', ...args.slice(1)])
    return [mockRepost, mockUnrepost]
  },
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => {
    mockTrace.push(['toast', ...args])
  },
}))
jest.mock('#/components/icons/SvgIconReply', () => ({
  Reply_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/PostControls/PostControlUtils', () => ({
  useFormatPostStatCount: () => (n: number) => String(n),
}))
jest.mock('#/components/PostControls/PostControlButton', () => ({
  PostControlButton: mockControl,
  make: mockControl,
  PostControlButtonIcon: mockLeaf('icon'),
  PostControlButtonText: mockLeaf('text'),
}))
jest.mock('#/components/PostControls/RepostButton', () => {
  const C = mockLeaf('repost')
  return {RepostButton: C, make: C}
})
jest.mock('#/components/PostControls/BookmarkButton', () => {
  const C = mockLeaf('bookmark')
  return {
    BookmarkButton: C,
    make: C,
    usePostBookmark: () => ({
      isBookmarked: false,
      toggleBookmark: () => {
        mockTrace.push(['bookmark'])
        return Promise.resolve('saved')
      },
    }),
  }
})
jest.mock('#/components/PostControls/PostMenu/PostMenuButton', () => {
  const PostMenuButton = mockLeaf('menu')
  return {PostMenuButton, make: PostMenuButton}
})
jest.mock('#/components/PostControls/ShareMenu/ShareMenuButton', () => {
  const ShareMenuButton = mockLeaf('share')
  return {ShareMenuButton, make: ShareMenuButton}
})
jest.mock('#/lib/custom-animations/LikeIcon', () => {
  const AnimatedLikeIcon = mockLeaf('likeIcon')
  return {AnimatedLikeIcon, make: AnimatedLikeIcon}
})
jest.mock('#/lib/custom-animations/CountWheel', () => {
  const CountWheel = mockLeaf('countWheel')
  return {CountWheel, make: CountWheel}
})
const {
  PostControls,
}: typeof import('./PostControls') = require('./PostControls')
const i18n = setupI18n({locale: 'en', messages: {en}})
const wrapper = ({children}: {children: ReactNode}) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)

function reset() {
  mockTrace.length = 0
  mockCaptures = {}
}
function props(
  overrides: Partial<Props> = {},
  viewer: unknown = {},
  authorViewer: unknown = {},
): Props {
  return {
    post: {
      uri: 'at://post',
      author: {did: 'did:post', viewer: authorViewer},
      viewer,
      replyCount: 2,
      repostCount: 3,
      quoteCount: 4,
      likeCount: 5,
      indexedAt: 'now',
    } as unknown as Props['post'],
    record: {text: 'hello'} as Props['record'],
    richText: {text: 'hello'} as Props['richText'],
    onPressReply: () => {
      mockTrace.push(['reply'])
    },
    onPostReply: () => {},
    logContext: 'FeedItem',
    onShowLess: () => {},
    ...overrides,
  }
}
function call(name: string, key: string) {
  return (mockCaptures[name][key] as () => unknown)()
}

test('like action keeps raw failure identity, native abort semantics and stable callbacks after state update', async () => {
  const p = props()
  reset()
  mockFailureEnabled = false
  const screen = render(createElement(PostControls, p), {wrapper})
  const before = [mockCaptures.likeBtn.onPress, mockCaptures.repost.onRepost]
  mockTrace.length = 0
  await act(async () => {
    await call('likeBtn', 'onPress')
  })
  expect(mockTrace).toContainEqual([
    'send',
    true,
    'app.bsky.feed.defs#interactionLike',
  ])
  expect(mockTrace).toContainEqual(['capture', 'like'])
  expect(mockCaptures.likeIcon.hasBeenToggled).toBe(true)
  expect(mockCaptures.likeBtn.onPress).toBe(before[0])
  expect(mockCaptures.repost.onRepost).toBe(before[1])
  mockFailureEnabled = true
  for (const [failure, expected] of [
    [mockRaw, mockRaw],
    [mockThrowName, mockNameError],
  ]) {
    mockFailure = failure
    await act(async () => {
      await expect(call('likeBtn', 'onPress')).rejects.toBe(expected)
    })
  }
  mockFailure = mockAbort
  await act(async () => {
    await expect(call('likeBtn', 'onPress')).resolves.toBeUndefined()
  })
  mockFailureEnabled = false
  screen.unmount()
})

test('blocked controls warn without invoking the queue, while share preserves raw callback receiver', async () => {
  reset()
  mockFailureEnabled = false
  const p = props({}, {}, {blockedBy: true})
  const screen = render(createElement(PostControls, p), {wrapper})
  mockTrace.length = 0
  await act(async () => {
    await call('likeBtn', 'onPress')
  })
  expect(mockTrace).toEqual([
    ['authorize'],
    ['toast', 'Cannot interact with a blocked user', {type: 'warning'}],
  ])
  mockTrace.length = 0
  expect(call('share', 'onShare')).toBeUndefined()
  expect(mockTrace).toEqual([
    ['send', true, 'app.bsky.feed.defs#interactionShare'],
  ])
  expect(mockCaptures.bookmark.post).toBe(p.post)
  expect(mockCaptures.menu.record).toBe(p.record)
  expect(mockCaptures.share.richText).toBe(p.richText)
  screen.unmount()
})

test('notification menu repost announces completion, ignores raw AbortError, and shares in the original order', async () => {
  const {PostMenuControlItems} = jest.requireActual<
    typeof import('./PostMenu/PostMenuControlItems')
  >('./PostMenu/PostMenuControlItems.res.js')
  reset()
  mockFailureEnabled = false
  const p = props()
  const screen = render(
    createElement(PostMenuControlItems, {
      post: {
        ...p.post,
        uri: 'at://did:plc:abcdefghijklmnopqrstuvwx/app.bsky.feed.post/abc',
      },
      logContext: 'Post',
    }),
    {wrapper},
  )
  mockTrace.length = 0
  await act(async () => {
    call('postDropdownRepostBtn', 'onPress')
    await Promise.resolve()
  })
  expect(mockTrace).toEqual([
    ['authorize'],
    ['confirm'],
    ['send', true, 'app.bsky.feed.defs#interactionRepost'],
    ['repost'],
    ['toast', 'Reposted', {type: 'success'}],
  ])
  mockFailureEnabled = true
  mockFailure = mockAbort
  mockTrace.length = 0
  await act(async () => {
    call('postDropdownRepostBtn', 'onPress')
    await Promise.resolve()
  })
  expect(mockTrace).toContainEqual(['name'])
  expect(mockTrace.some(x => x[0] === 'toast')).toBe(false)
  mockFailureEnabled = false
  mockTrace.length = 0
  call('postDropdownSharePostBtn', 'onPress')
  expect(mockTrace.map(x => x[0])).toEqual([
    'metric',
    'metric',
    'shareUrl',
    'send',
  ])
  expect(mockTrace[2]).toEqual(['shareUrl', 'https://bsky.app/post/abc'])
  screen.unmount()
})
