import {createElement, Fragment, isValidElement} from 'react'
import {
  type StyleProp,
  StyleSheet,
  type View,
  type ViewStyle,
} from 'react-native'
import {act, render} from '@testing-library/react-native'

const mockCaptures: Record<string, Array<Record<string, unknown>>> = {}
let mockTrace: unknown[][] = []
const mockLeaf = (name: string, children = false) =>
  function MockLeaf(props: Record<string, unknown>) {
    ;(mockCaptures[name] ??= []).push(props)
    return children
      ? createElement(
          Fragment,
          null,
          ...((Array.isArray(props.children)
            ? props.children
            : [props.children]) as React.ReactNode[]),
        )
      : null
  }
const mockNamed = (name: string, children = false) => {
  const Component = mockLeaf(name, children)
  return {[name]: Component, make: Component}
}
const mockTombstone = Symbol('deleted')
let mockShadow: unknown = undefined
let mockEdited: unknown = undefined
const mockRawReturn = {raw: true}
const mockQueryClient = {query: true}
const mockSource = {source: true}
const mockAccount = {did: 'did:plc:abcdefghijklmnopqrstuvwx'}
const mockAnalytics = {
  metric(event: unknown, value: unknown) {
    mockTrace.push(['metric', this === mockAnalytics, event, value])
    return mockRawReturn
  },
}
const mockSend = function (this: unknown, value: unknown) {
  mockTrace.push(['send', this === mockFeedback, value])
  return mockRawReturn
}
const mockOpen = function (this: unknown, value: unknown) {
  mockTrace.push(['open', this === mockComposer, value])
  return mockRawReturn
}
const mockComposer = {openComposer: mockOpen}
const mockFeedback = {
  sendInteraction: mockSend,
  feedSourceInfo: mockSource,
  feedDescriptor: 'feed:descriptor',
}
const mockPalette = {colors: {border: '#123456'}}
const mockTheme = {
  name: 'light',
  palette: {contrast_100: '#111', contrast_200: '#222'},
}
const mockHint = {type: 'moderation'}
const mockModeration = {
  ui(kind: string) {
    mockTrace.push(['ui', kind, this === mockModeration])
    return mockHint
  },
}
const mockHidden = new Set<string>()
const mockLive = {isActive: true}
let mockStash: unknown
const mockOnShowLess = jest.fn()
const mockAtom = {
  pb_xs: {paddingBottom: 2},
  mb_2xs: {marginBottom: 2},
  flex_1: {flex: 1},
  text_md: {fontSize: 16},
  flex_row: {flexDirection: 'row'},
  align_center: {alignItems: 'center'},
  gap_xs: {gap: 2},
  pt_sm: {paddingTop: 4},
  flex_shrink: {flexShrink: 1},
  py_sm: {paddingVertical: 4},
  overflow_hidden: {overflow: 'hidden'},
}
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtom
  },
  useTheme: () => mockTheme,
  select: (name: string, options: Record<string, string>) => options[name],
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => mockAnalytics,
  Features: {PostFeedKnownLikersEnable: 'known'},
}))
jest.mock('@tanstack/react-query', () => ({
  useQueryClient: () => mockQueryClient,
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
}))
jest.mock('#/lib/hooks/usePalette', () => ({usePalette: () => mockPalette}))
jest.mock('#/lib/hooks/useOpenComposer', () => ({
  useOpenComposer: () => mockComposer,
}))
jest.mock('#/state/queries/profile', () => ({
  unstableCacheProfileView: (client: unknown, profile: unknown) =>
    mockTrace.push(['cache', client === mockQueryClient, profile]),
}))
jest.mock('#/state/cache/postShadow', () => ({
  get POST_TOMBSTONE() {
    return mockTombstone
  },
  usePostShadow: (post: unknown) => mockShadow ?? post,
  getShadowedPostRecord: (_post: unknown, record: unknown) =>
    mockEdited ?? record,
}))
jest.mock('#/features/feedFeedback/FeedFeedback', () => ({
  useFeedFeedbackContext: () => mockFeedback,
  repostVia: (reason: unknown) =>
    reason && typeof reason === 'object' && 'uri' in reason && 'cid' in reason
      ? {uri: reason.uri, cid: reason.cid}
      : undefined,
  FeedItemProvider: mockLeaf('FeedItemProvider', true),
}))
jest.mock('#/features/feedFeedback/postSource', () => ({
  stashPostSource: (source: unknown) => {
    mockStash = source
    mockTrace.push(['stash', source])
  },
}))
jest.mock('#/features/liveNow', () => ({useActorStatus: () => mockLive}))
jest.mock('#/state/threadgate-hidden-replies', () => ({
  useMergedThreadgateHiddenReplies: (props: unknown) => {
    mockTrace.push(['threadgate', props])
    return mockHidden
  },
}))
jest.mock('#/lib/routes/links', () => ({
  makeProfileLink: (author: {handle: string}, ...parts: string[]) =>
    `/profile/${author.handle}/${parts.join('/')}`,
}))
jest.mock('#/components/images/Gallery/ImageGallery', () => ({
  GalleryBleed: jest.requireActual<{
    Bleed: React.ComponentType<{children: React.ReactNode}>
  }>('#/components/Gallery/Bleed').Bleed,
}))
jest.mock('#/components/images/Gallery/maybeApplyGalleryOffsetStyles', () => ({
  maybeApplyGalleryOffsetStyles: (kind: string, props: unknown) => {
    mockTrace.push(['offset', kind, props])
    return null
  },
}))
jest.mock(
  '#/components/moderation/ReportDialog/ReportDialogMetadataContext',
  () => ({Provider: mockLeaf('Provider', true)}),
)
const mockNode = {measureLayout: jest.fn()}
let mockMeasured: unknown
jest.mock('#/view/com/util/Link', () => {
  const React = jest.requireActual<typeof import('react')>('react')
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  const {useGalleryBleed} = jest.requireActual<{
    useGalleryBleed: () => {bleedRef: React.RefObject<unknown>}
  }>('#/components/Gallery/Bleed')
  const Probe = () => {
    'use no memo'
    const {bleedRef} = useGalleryBleed()
    React.useLayoutEffect(() => {
      mockMeasured = bleedRef
    })
    return null
  }
  const Link = (props: Record<string, unknown>) => {
    'use no memo'
    ;(mockCaptures.Link ??= []).push(props)
    return React.createElement(
      RN.View,
      {
        testID: 'bleedHost',
        ref: props.ref as React.ComponentProps<typeof View>['ref'],
        style: props.style as StyleProp<ViewStyle>,
      },
      ...(Array.isArray(props.children) ? props.children : [props.children]),
      React.createElement(Probe, {key: 'probe'}),
    )
  }
  return {Link, make: Link}
})
const renderWithHost = (element: React.ReactElement) =>
  render(element, {
    createNodeMock: element =>
      (element.props as Record<string, unknown>).testID === 'bleedHost'
        ? mockNode
        : {},
  })
jest.mock('#/view/com/util/PostMeta', () => mockNamed('PostMeta'))
jest.mock('#/view/com/util/UserAvatar', () =>
  mockNamed('PreviewableUserAvatar'),
)
jest.mock('#/components/moderation/ContentHider', () =>
  mockNamed('ContentHider', true),
)
jest.mock('#/components/moderation/PostAlerts', () => mockNamed('PostAlerts'))
jest.mock('#/components/Post/Embed/PostEmbed', () => ({
  ...mockNamed('Embed'),
  PostEmbedViewContext: {Feed: 'Feed'},
}))
jest.mock('#/components/Post/KnownLikers', () => mockNamed('KnownLikers'))
jest.mock('#/components/Post/PostRepliedTo', () => mockNamed('PostRepliedTo'))
jest.mock('#/components/Post/ShowMoreTextButton', () =>
  mockNamed('ShowMoreTextButton'),
)
jest.mock('#/components/Post/Translated', () => mockNamed('TranslatedPost'))
jest.mock('#/components/PostControls', () => mockNamed('PostControls'))
jest.mock('#/components/PostControls/DiscoverDebug', () =>
  mockNamed('DiscoverDebug'),
)
jest.mock('#/components/RichText', () => mockNamed('RichText'))
jest.mock('#/components/SubtleHover', () => mockNamed('SubtleHover'))
jest.mock('../PostFeedReason', () => mockNamed('PostFeedReason'))
jest.mock('#/screens/PostThread/components/ThreadItemPostNumber', () => ({
  ...mockNamed('ThreadItemPostNumber'),
  POST_NUMBER_INLINE_OFFSET: 5,
  useHasThreadItemPostNumber: (numbering: unknown) => Boolean(numbering),
}))
const {PostFeedItem} =
  require('../PostFeedItem') as typeof import('../PostFeedItem')
const did = mockAccount.did
const uri = `at://${did}/app.bsky.feed.post/a`
const make = (text = 'hello') => {
  const record = {
    $type: 'app.bsky.feed.post',
    text,
    createdAt: '2026-01-01T00:00:00.000Z',
    langs: ['en'],
    topic: {value: 'topic'},
  }
  const author = {did, handle: 'a.test', associated: {labeler: true}}
  const post = {
    $type: 'app.bsky.feed.defs#postView',
    uri,
    cid: 'cid',
    author,
    record,
    indexedAt: '2026-01-01T00:00:00.000Z',
    embed: {
      $type: 'app.bsky.embed.external#view',
      external: {
        uri: 'https://example.com',
        title: 'title',
        description: 'info',
      },
    },
  }
  const rootPost = {
    ...post,
    threadgate: {
      record: {
        $type: 'app.bsky.feed.threadgate',
        post: uri,
        createdAt: '2026-01-01T00:00:00.000Z',
      },
    },
  }
  const reason = {
    $type: 'app.bsky.feed.defs#reasonRepost',
    by: author,
    indexedAt: '2026-01-01T00:00:00.000Z',
    uri: `at://${did}/app.bsky.feed.repost/a`,
    cid: 'repost',
  }
  return {
    post,
    record,
    rootPost,
    reason,
    postNumbering: {opThreadPostIndex: 1, opThreadPostCount: 2},
    feedContext: 'context',
    reqId: 'request',
    moderation: mockModeration,
    parentAuthor: author,
    showReplyTo: true,
    isThreadChild: true,
    isThreadLastChild: true,
    isThreadParent: true,
    hideTopBorder: false,
    isParentBlocked: false,
    isParentNotFound: false,
    onShowLess: mockOnShowLess,
  }
}
const clear = () => {
  for (const key of Object.keys(mockCaptures)) delete mockCaptures[key]
  mockTrace = []
  mockStash = undefined
  mockHidden.clear()
  mockShadow = undefined
  mockEdited = undefined
}
const last = (name: string) => mockCaptures[name]?.at(-1)
const call = (name: string, prop: string) =>
  (last(name)?.[prop] as () => unknown)()

const mount = (props: ReturnType<typeof make>) =>
  renderWithHost(
    createElement(
      PostFeedItem,
      props as unknown as React.ComponentProps<typeof PostFeedItem>,
    ),
  )

test('retains the actual gallery Bleed host ref and avoids rerendering post children on hover', () => {
  clear()
  const props = make()
  const r = mount(props)
  const initial = last('Link')!
  expect(
    StyleSheet.flatten(initial.style as StyleProp<ViewStyle>),
  ).toMatchObject({overflow: 'hidden'})
  expect(Boolean((mockMeasured as {current: unknown}).current)).toBe(true)
  expect(typeof initial.ref).toBe('function')
  ;(initial.ref as (node: unknown) => unknown)(mockNode)
  expect((mockMeasured as {current: unknown}).current === mockNode).toBe(true)
  act(() => {
    call('Link', 'onPointerEnter')
  })
  expect(last('SubtleHover')?.hover).toBe(true)
  act(() => {
    call('Link', 'onPointerLeave')
  })
  expect(last('SubtleHover')?.hover).toBe(false)
  for (const name of [
    'PostControls',
    'RichText',
    'PostMeta',
    'PostAlerts',
    'Embed',
    'KnownLikers',
  ])
    expect(mockCaptures[name]).toHaveLength(1)
  expect(mockCaptures.SubtleHover).toHaveLength(3)
  expect(last('Link')?.onPointerEnter).toBe(initial.onPointerEnter)
  expect(last('Link')?.onPointerLeave).toBe(initial.onPointerLeave)
  expect(last('Link')?.ref).toBe(initial.ref)
  r.unmount()
  expect((mockMeasured as {current: unknown}).current).toBeNull()
})

test('edited feed item retains raw SDK post identity and sends the original interaction/action order', () => {
  clear()
  const props = make()
  mockHidden.add(uri)
  const edited = {...props.record, text: 'edited'}
  const shadow = {...props.post, record: edited}
  mockShadow = shadow
  mockEdited = edited
  const r = mount(props)
  expect(last('PostControls')?.post).toBe(shadow)
  expect(last('PostControls')?.record).toBe(edited)
  expect(last('PostControls')?.onShowLess).toBe(mockOnShowLess)
  expect(last('PostControls')?.richText).toBe(last('RichText')?.value)
  expect(last('PostAlerts')?.additionalCauses).toEqual([
    {type: 'reply-hidden', source: {type: 'user', did}, priority: 6},
  ])
  mockTrace = []
  for (const [name, prop] of [
    ['PostControls', 'onPressReply'],
    ['PreviewableUserAvatar', 'onBeforePress'],
    ['PostFeedReason', 'onOpenReposter'],
    ['Embed', 'onOpen'],
    ['Link', 'onBeforePress'],
  ])
    expect(call(name, prop)).toBeUndefined()
  expect(mockTrace.map(event => event[0])).toEqual([
    'send',
    'open',
    'send',
    'metric',
    'send',
    'send',
    'metric',
    'send',
    'metric',
    'cache',
    'stash',
  ])
  expect(mockTrace[0]).toEqual([
    'send',
    false,
    {
      item: uri,
      event: 'app.bsky.feed.defs#interactionReply',
      feedContext: 'context',
      reqId: 'request',
    },
  ])
  expect(mockTrace[1]).toMatchObject([
    'open',
    false,
    {
      replyTo: {uri, text: 'edited', author: props.post.author},
      logContext: 'PostReply',
    },
  ])
  expect((mockStash as {post: {post: unknown}}).post.post).toBe(shadow)
  expect(Object.keys(mockStash as object)).toEqual(['feedSourceInfo', 'post'])
  r.unmount()
})

test('deleted feed item stays absent, and show-more restores the inline thread number', () => {
  clear()
  mockShadow = mockTombstone
  const deleted = mount(make())
  expect(deleted.toJSON()).toBeNull()
  expect(last('Link')).toBeUndefined()
  deleted.unmount()
  clear()
  const r = mount(
    make(Array.from({length: 28}, (_, i) => `line ${i}`).join('\n')),
  )
  expect(last('RichText')?.numberOfLines).toBe(25)
  expect(last('RichText')?.suffix).toBeUndefined()
  act(() => {
    call('ShowMoreTextButton', 'onPress')
  })
  expect(last('RichText')?.numberOfLines).toBeUndefined()
  expect(isValidElement(last('RichText')?.suffix)).toBe(true)
  r.unmount()
})
