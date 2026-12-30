import {type ComponentType, type ReactNode} from 'react'
import {StyleSheet, Text, View} from 'react-native'
import {type ModerationOpts, type ModerationUI} from '@bsky/sdk/moderation'
import {act, render, screen} from '@testing-library/react-native'

import {type ResolvedLink} from '#/lib/api/resolve'
import {type ChatInvitePreview} from '#/state/queries/joinLinks'
import {type app} from '#/lexicons'
import {type EmbedType} from '#/types/bsky/post'
import {ChatInviteEmbed} from './ChatInviteEmbed'
import {FeedEmbed, ModeratedFeedEmbed} from './FeedEmbed'
import {JoinRequestEmbed, JoinRequestEmbedBody} from './JoinRequestEmbed'
import {LazyQuoteEmbed} from './LazyQuoteEmbed'
import {ListEmbed, ModeratedListEmbed} from './ListEmbed'
import {PostPlaceholder} from './PostPlaceholder'

type Captured = Record<string, unknown> & {children?: ReactNode}
const mockCapture = jest.fn<void, [string, Captured]>()
const mockUi = {opaque: Symbol('moderation-ui')}
const mockUiCall = jest.fn((_context: string) => mockUi)
const mockFeedModerate = jest.fn((_view: unknown, _options: unknown) => ({
  ui: mockUiCall,
}))
const mockListModerate = jest.fn((_view: unknown, _options: unknown) => ({
  ui: mockUiCall,
}))
let mockOpts: ModerationOpts | null | undefined
type InviteStatus = 'available' | 'loading' | 'error' | 'unavailable'
let mockStatus: InviteStatus = 'available'
let mockResolved: ResolvedLink | null | undefined
const mockQuery = jest.fn((_uri: string) => ({data: mockResolved}))
const mockRecord = {opaque: Symbol('record')}
const mockCreateRecord = jest.fn((_post: unknown) => mockRecord)
const mockStyle = {paddingTop: 27}
const mockPaletteText = {color: '#123456'}

jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => ({
    atoms: {
      border_contrast_low: {borderColor: 'low'},
      bg_contrast_25: {backgroundColor: 'low'},
    },
  }),
}))
jest.mock('#/lib/hooks/usePalette', () => ({
  usePalette: () => ({text: mockPaletteText}),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockOpts,
}))
jest.mock('@bsky/sdk/moderation', () => ({
  ...jest.requireActual<object>('@bsky/sdk/moderation'),
  moderateFeedGenerator: (view: unknown, options: unknown) =>
    mockFeedModerate(view, options),
  moderateUserList: (view: unknown, options: unknown) =>
    mockListModerate(view, options),
}))
function mockComponent(kind: string): ComponentType<Captured> {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const {View: Host} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return (props: Captured) => {
    mockCapture(kind, props)
    return createElement(Host, {testID: kind}, props.children)
  }
}
jest.mock('#/components/FeedCard', () => {
  const Link = mockComponent('feed-link'),
    Outer = mockComponent('feed-outer'),
    Header = mockComponent('feed-header'),
    Avatar = mockComponent('feed-avatar'),
    TitleAndByline = mockComponent('feed-title')
  return {
    Link,
    Outer,
    Header,
    Avatar,
    TitleAndByline,
    CardOuter$make: Outer,
    CardHeader$make: Header,
    CardAvatar$make: Avatar,
    Byline$make: TitleAndByline,
  }
})
jest.mock('#/components/ListCard', () => {
  const Default = mockComponent('list-card')
  return {Default, make: Default}
})
jest.mock('#/components/moderation/ContentHider', () => ({
  ContentHider: mockComponent('content-hider'),
}))
jest.mock('#/components/dms/ChatInvite/ChatInviteRoot', () => ({
  Root: mockComponent('invite-root'),
}))
jest.mock('#/components/dms/ChatInvite/ChatInviteCard', () => ({
  Card: mockComponent('invite-card'),
}))
jest.mock('#/components/dms/ChatInvite/ChatInviteJoinButton', () => ({
  JoinButton: mockComponent('invite-join'),
}))
jest.mock('#/components/dms/ChatInvite/ChatInviteLoading', () => ({
  Loading: mockComponent('invite-loading'),
}))
jest.mock('#/components/dms/ChatInvite/ChatInviteUnavailable', () => ({
  Unavailable: mockComponent('invite-unavailable'),
}))
jest.mock('#/components/dms/ChatInvite/ChatInviteContext', () => {
  const {createContext, useContext} =
    jest.requireActual<typeof import('react')>('react')
  const Context = createContext<
    'available' | 'loading' | 'error' | 'unavailable'
  >('available')
  return {
    useChatInvite: () => ({status: useContext(Context)}),
    StatusProvider: Context.Provider,
  }
})
const {StatusProvider} = jest.requireMock<{
  StatusProvider: ComponentType<{value: InviteStatus; children: ReactNode}>
}>('#/components/dms/ChatInvite/ChatInviteContext')
function statusElement(children: ReactNode) {
  return <StatusProvider value={mockStatus}>{children}</StatusProvider>
}
jest.mock('#/components/Post/Embed/ExternalEmbed/PostExternalEmbed', () => {
  const ExternalEmbed = mockComponent('external')
  return {ExternalEmbed, make: ExternalEmbed}
})
jest.mock('#/components/Post/Embed/PostEmbed', () => ({
  QuoteEmbed: mockComponent('quote'),
}))
// Isolate the query service, retaining its exact real schema predicates.
jest.mock('#/state/queries/joinLinks', () => {
  const {chat} = jest.requireActual<typeof import('#/lexicons')>('#/lexicons')
  const {isType} =
    jest.requireActual<typeof import('#/types/bsky')>('#/types/bsky')
  return {
    isKnownJoinLinkPreview: (preview: unknown) =>
      isType(chat.bsky.group.defs.joinLinkPreviewView, preview) ||
      isType(chat.bsky.group.defs.disabledJoinLinkPreviewView, preview) ||
      isType(chat.bsky.group.defs.invalidJoinLinkPreviewView, preview),
  }
})
jest.mock('#/state/queries/resolveLink', () => ({
  useResolveLinkQuery: (uri: string) => mockQuery(uri),
}))
jest.mock('#/state/queries/postgate/PostgateEmbeds', () => ({
  createEmbedViewRecordFromPost: (post: unknown) => mockCreateRecord(post),
}))
jest.mock('#/lib/LegacyIcons', () => {
  const Component = mockComponent('info-icon')
  return {InfoCircleIcon: Component, InfoCircle$make: Component}
})
jest.mock('#/view/com/util/text/Text', () => ({
  Text: mockComponent('legacy-text'),
}))

function captured(kind: string) {
  const call = mockCapture.mock.calls.filter(([name]) => name === kind).at(-1)
  expect(call).toBeDefined()
  return call![1]
}
const creator = {did: 'did:plc:owner', handle: 'owner.test'}
const feedView = {
  uri: 'at://did:plc:owner/app.bsky.feed.generator/abc',
  creator,
  displayName: 'Feed demo',
  avatar: 'image.png',
  opaque: Symbol('feed'),
}
const listView = {
  uri: 'at://did:plc:owner/app.bsky.graph.list/abc',
  creator,
  name: 'List demo',
  opaque: Symbol('list'),
}
const feed = {type: 'feed', view: feedView} as unknown as EmbedType<'feed'>
const list = {type: 'list', view: listView} as unknown as EmbedType<'list'>
const opts: ModerationOpts = {
  userDid: 'did:plc:viewer',
  prefs: {
    adultContentEnabled: true,
    labels: {},
    labelers: [],
    mutedWords: [],
    hiddenPosts: [],
  },
}
const preview = {
  $type: 'chat.bsky.group.defs#joinLinkPreviewView',
  code: 'invite-abc',
} as unknown as ChatInvitePreview
const disabled = {
  $type: 'chat.bsky.group.defs#disabledJoinLinkPreviewView',
  code: 'disabled-abc',
} as unknown as ChatInvitePreview
const future = {
  $type: 'chat.bsky.group.defs#futurePreview',
  code: 'future-abc',
} as unknown as ChatInvitePreview
const link: app.bsky.embed.external.ViewExternal = {
  uri: 'https://bsky.app/chat/abc',
  title: 'Chat',
  description: 'Invite',
}

beforeEach(() => {
  jest.clearAllMocks()
  mockOpts = undefined
  mockStatus = 'available'
  mockResolved = undefined
})

test('feed and list retain raw view and styles, creator/avatar/title fields', () => {
  const a = render(<FeedEmbed embed={feed} />)
  expect(captured('feed-link').view).toBe(feedView)
  expect(captured('feed-link').style).toEqual([
    {border: true},
    {borderColor: 'low'},
    {p_sm: true},
    {rounded_md: true},
  ])
  expect(captured('feed-avatar')).toEqual({src: feedView.avatar, size: 48})
  expect(captured('feed-title')).toEqual({
    title: feedView.displayName,
    creator,
    uri: feedView.uri,
  })
  expect(captured('feed-title').creator).toBe(creator)
  a.unmount()
  render(<ListEmbed embed={list} />)
  expect(captured('list-card')).toStrictEqual({
    view: listView,
    style: [
      {border: true},
      {borderColor: 'low'},
      {p_md: true},
      {rounded_sm: true},
    ],
  })
  expect(captured('list-card').view).toBe(listView)
})

test('moderation uses exact raw view/opts, memoizes by identity, and passes contentList result', () => {
  const a = render(<ModeratedFeedEmbed embed={feed} />)
  expect(mockFeedModerate).not.toHaveBeenCalled()
  expect(captured('content-hider').modui).toBeUndefined()
  mockOpts = opts
  a.rerender(<ModeratedFeedEmbed embed={feed} />)
  expect(mockFeedModerate).toHaveBeenCalledTimes(1)
  expect(mockFeedModerate.mock.calls[0][0]).toBe(feedView)
  expect(mockFeedModerate.mock.calls[0][1]).toBe(opts)
  expect(mockUiCall).toHaveBeenLastCalledWith('contentList')
  expect(captured('content-hider').modui).toBe(
    mockUi as unknown as ModerationUI,
  )
  expect(captured('content-hider').childContainerStyle).toEqual([{pt_xs: true}])
  a.rerender(<ModeratedFeedEmbed embed={{...feed}} />)
  expect(mockFeedModerate).toHaveBeenCalledTimes(1)
  mockOpts = null
  a.rerender(<ModeratedFeedEmbed embed={feed} />)
  expect(captured('content-hider').modui).toBeUndefined()
  a.unmount()
  mockOpts = opts
  const b = render(<ModeratedListEmbed embed={list} />)
  expect(mockListModerate).toHaveBeenCalledTimes(1)
  expect(mockListModerate.mock.calls[0][0]).toBe(listView)
  expect(mockListModerate.mock.calls[0][1]).toBe(opts)
  expect(captured('content-hider').modui).toBe(mockUi)
  b.rerender(<ModeratedListEmbed embed={{...list}} />)
  expect(mockListModerate).toHaveBeenCalledTimes(1)
  const replacement = {...list, view: {...list.view}}
  b.rerender(<ModeratedListEmbed embed={replacement} />)
  expect(mockListModerate).toHaveBeenCalledTimes(2)
})

test('join code selection preserves explicit empty, preview fallback, and known/unknown variants', () => {
  const onOpen = jest.fn()
  const a = render(
    <JoinRequestEmbed preview={preview} style={mockStyle} onOpen={onOpen} />,
  )
  expect(captured('invite-root').code).toBe('invite-abc')
  expect(captured('invite-root').initialPreview).toBe(preview)
  expect(captured('invite-root').hasFixedHeight).toBe(true)
  expect(captured('invite-join').onPress).toBe(onOpen)
  expect(captured('invite-card')).toEqual({size: 'large'})
  a.rerender(<JoinRequestEmbed code="explicit" preview={preview} />)
  expect(captured('invite-root').code).toBe('explicit')
  a.rerender(<JoinRequestEmbed code="" preview={preview} />)
  expect(screen.queryByTestId('invite-root')).toBeNull()
  a.rerender(<JoinRequestEmbed preview={future} />)
  expect(screen.queryByTestId('invite-root')).toBeNull()
  a.rerender(<JoinRequestEmbed preview={disabled} />)
  expect(captured('invite-root').code).toBe('disabled-abc')
  expect(captured('invite-root').initialPreview).toBe(disabled)
})

test('join body preserves loading/unavailable/available nested style arrays and exact open callback', () => {
  const box = [
    {border: true},
    {rounded_lg: true},
    {borderColor: 'low'},
    {height: 140},
  ]
  mockStatus = 'loading'
  const onOpen = jest.fn()
  const v = render(
    statusElement(<JoinRequestEmbedBody style={mockStyle} onOpen={onOpen} />),
  )
  expect(captured('invite-loading').style).toStrictEqual([
    box,
    {p_lg: true},
    mockStyle,
  ])
  for (const status of ['error', 'unavailable'] as const) {
    mockStatus = status
    v.rerender(statusElement(<JoinRequestEmbedBody style={mockStyle} />))
    expect(captured('invite-unavailable').style).toStrictEqual([
      box,
      {p_lg: true},
      {backgroundColor: 'low'},
      mockStyle,
    ])
  }
  mockStatus = 'available'
  v.rerender(
    statusElement(<JoinRequestEmbedBody style={mockStyle} onOpen={onOpen} />),
  )
  expect(captured('invite-card').size).toBe('large')
  const join = captured('invite-join').onPress
  expect(join).toBe(onOpen)
  act(onOpen)
  expect(onOpen).toHaveBeenCalledTimes(1)
  const root = v
    .UNSAFE_getAllByType(View)
    .find(
      node => Array.isArray(node.props.style) && node.props.style.length === 5,
    )
  expect(root?.props.style).toStrictEqual([
    {justify_between: true},
    {p_lg: true},
    {gap_lg: true},
    box,
    mockStyle,
  ])
})

test('chat invite error uses the exact original external record; loading keeps one root', () => {
  const onOpen = jest.fn()
  mockStatus = 'error'
  const v = render(
    statusElement(
      <ChatInviteEmbed
        code="abc"
        link={link}
        style={mockStyle}
        onOpen={onOpen}
      />,
    ),
  )
  expect(captured('invite-root').code).toBe('abc')
  expect(captured('external')).toStrictEqual({link, onOpen, style: mockStyle})
  expect(captured('external').link).toBe(link)
  expect(screen.queryByTestId('invite-loading')).toBeNull()
  mockStatus = 'loading'
  v.rerender(
    statusElement(
      <ChatInviteEmbed
        code="abc"
        link={link}
        style={mockStyle}
        onOpen={onOpen}
      />,
    ),
  )
  expect(screen.getAllByTestId('invite-root')).toHaveLength(1)
  expect(screen.queryByTestId('external')).toBeNull()
  expect(captured('invite-loading').style).toStrictEqual([
    [{border: true}, {rounded_lg: true}, {borderColor: 'low'}, {height: 140}],
    {p_lg: true},
    [{mt_sm: true}, mockStyle],
  ])
})

test('quote only resolves matching post records, preserves identity and memoizes', () => {
  const uri = 'at://did:plc:owner/app.bsky.feed.post/abc'
  const v = render(<LazyQuoteEmbed uri={uri} linkDisabled />)
  expect(mockQuery).toHaveBeenCalledWith(uri)
  expect(mockCreateRecord).not.toHaveBeenCalled()
  expect(screen.queryByTestId('quote')).toBeNull()
  mockResolved = {
    type: 'record',
    kind: 'feed',
    view: feedView,
  } as unknown as ResolvedLink
  v.rerender(<LazyQuoteEmbed uri={uri} />)
  expect(mockCreateRecord).not.toHaveBeenCalled()
  const post = {uri, opaque: Symbol('raw-post')}
  mockResolved = {
    type: 'record',
    kind: 'post',
    view: post,
  } as unknown as ResolvedLink
  v.rerender(<LazyQuoteEmbed uri={uri} linkDisabled />)
  expect(mockCreateRecord).toHaveBeenCalledTimes(1)
  expect(mockCreateRecord.mock.calls[0][0]).toBe(post)
  expect(captured('quote')).toStrictEqual({
    embed: {type: 'post', view: mockRecord},
    linkDisabled: true,
  })
  expect((captured('quote').embed as {view: unknown}).view).toBe(mockRecord)
  v.rerender(<LazyQuoteEmbed uri={uri} linkDisabled={false} />)
  expect(mockCreateRecord).toHaveBeenCalledTimes(1)
  expect(captured('quote').linkDisabled).toBe(false)
  mockResolved = null
  v.rerender(<LazyQuoteEmbed uri={uri} />)
  expect(screen.queryByTestId('quote')).toBeNull()
  const view = v.UNSAFE_getByType(View)
  expect(view.props.style).toStrictEqual([
    {w_full: true},
    {rounded_md: true},
    {backgroundColor: 'low'},
    {height: 68},
  ])
})

test('placeholder keeps original hairline geometry, palette and text child', () => {
  const child = <Text>unavailable</Text>
  const v = render(<PostPlaceholder>{child}</PostPlaceholder>)
  expect(captured('info-icon')).toStrictEqual({
    size: 18,
    style: mockPaletteText,
  })
  expect(captured('legacy-text')).toStrictEqual({
    type: 'lg',
    style: mockPaletteText,
    children: child,
  })
  expect(screen.getByText('unavailable')).toBeTruthy()
  const root = v
    .UNSAFE_getAllByType(View)
    .find(node => Array.isArray(node.props.style))
  expect(root?.props.style).toStrictEqual([
    {
      flexDirection: 'row',
      alignItems: 'center',
      gap: 4,
      borderRadius: 8,
      marginTop: 8,
      paddingVertical: 14,
      paddingHorizontal: 14,
      borderWidth: StyleSheet.hairlineWidth,
    },
    {border: true},
    {borderColor: 'low'},
  ])
})
