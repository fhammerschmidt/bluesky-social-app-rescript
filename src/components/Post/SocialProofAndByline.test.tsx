import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {moderatePost, type ModerationOpts} from '@bsky/sdk/moderation'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {fireEvent, renderAsync} from '@testing-library/react-native'

import {PostMeta} from '#/view/com/util/PostMeta'
import {KnownLikers} from '#/components/Post/KnownLikers'
import {Features} from '#/analytics'
import {type app} from '#/lexicons'

const mockOpts: ModerationOpts = {
  userDid: 'did:plc:viewer',
  prefs: {
    adultContentEnabled: false,
    labels: {},
    labelers: [],
    mutedWords: [],
    hiddenPosts: [],
  },
}
let mockModerationOpts: ModerationOpts | undefined
let mockEnabled = true
let mockShadow: app.bsky.actor.defs.ProfileViewBasic | undefined
const mockCalls: unknown[] = []
const mockClient = {kind: 'query-client'}
const author: app.bsky.actor.defs.ProfileViewBasic = {
  did: 'did:plc:alice',
  handle: 'alice.test',
  displayName: ' Alice ✓ ',
}
const other: app.bsky.actor.defs.ProfileViewBasic = {
  did: 'did:plc:bob',
  handle: 'bob.test',
  displayName: 'Bob',
}
const blocked: app.bsky.actor.defs.ProfileViewBasic = {
  did: 'did:plc:blocked',
  handle: 'blocked.test',
  displayName: 'Blocked',
  viewer: {blocking: 'at://did:plc:viewer/app.bsky.graph.block/blocked'},
}
const post: app.bsky.feed.defs.PostView = {
  uri: 'at://did:plc:alice/app.bsky.feed.post/abc',
  cid: 'bafyabc',
  author,
  record: {text: 'example', createdAt: '2026-01-01T00:00:00.000Z'},
  indexedAt: '2026-01-01T00:00:00.000Z',
  viewer: {knownLikers: {actors: [author, other, blocked], count: 3}},
}
const local = setupI18n({
  locale: 'de',
  messages: {
    de: {xdTyQ3: ['Von ', ['1'], ' und ', ['0']], 'd+Hj8q': ['Von ', ['0']]},
  },
})
const wrap = (element: React.ReactElement) => (
  <I18nProvider i18n={local}>{element}</I18nProvider>
)

jest.mock('#/alf', () => ({
  atoms: {
    flex_row: {flexDirection: 'row'},
    align_center: {alignItems: 'center'},
    align_end: {alignItems: 'flex-end'},
    flex_shrink: {flexShrink: 1},
    text_sm: {fontSize: 12},
    text_md: {fontSize: 14},
    font_medium: {fontWeight: '500'},
    font_semi_bold: {fontWeight: '600'},
  },
  useTheme: () => ({
    atoms: {
      text: {color: '#111'},
      text_contrast_medium: {color: '#555'},
      bg_contrast_25: {backgroundColor: '#eee'},
      bg: {backgroundColor: '#fff'},
    },
  }),
  web: (value: unknown) => value,
}))
jest.mock('#/analytics', () => ({
  Features: {
    TopicsEnable: 'topics:enable',
    PostFeedKnownLikersEnable: 'post_feed:known_likers:enable',
  },
  useAnalytics: () => ({
    features: {enabled: () => mockEnabled},
    metric: (...args: unknown[]) => {
      mockCalls.push(args)
    },
  }),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModerationOpts,
}))
jest.mock('#/state/cache/profileShadow', () => ({
  useProfileShadow: (profile: app.bsky.actor.defs.ProfileViewBasic) =>
    mockShadow ?? profile,
}))
jest.mock('@tanstack/react-query', () => ({useQueryClient: () => mockClient}))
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
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  unstableCacheProfileView: (...args: unknown[]) => {
    mockCalls.push(args)
  },
}))
jest.mock('#/features/liveNow/liveNowState', () =>
  jest.requireMock<typeof import('#/features/liveNow')>('#/features/liveNow'),
)
jest.mock('#/features/liveNow', () => ({
  useActorStatus: () => ({isActive: true}),
}))
jest.mock('#/state/ShellState', () => ({
  useTickEveryMinute: () => Date.parse('2026-01-01T00:01:00Z'),
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/ProfileHoverCard', () => ({
  ProfileHoverCard: ({
    children,
    did,
  }: {
    children: React.ReactNode
    did: string
  }) => <MockView testID={`hover:${did}`}>{children}</MockView>,
}))
jest.mock('#/components/ProfileBadges', () => ({
  ProfileBadges: ({
    profile,
  }: {
    profile: app.bsky.actor.defs.ProfileViewBasic
  }) => <MockView testID={`badges:${profile.did}`} />,
  make: ({profile}: {profile: app.bsky.actor.defs.ProfileViewBasic}) => (
    <MockView testID={`badges:${profile.did}`} />
  ),
}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  UserAvatar: ({type, size}: {type: string; size: number}) => (
    <MockView testID={`avatar:${type}:${size}`} />
  ),
  PreviewableUserAvatar: ({
    profile,
    size,
    live,
  }: {
    profile: app.bsky.actor.defs.ProfileViewBasic
    size: number
    live: boolean
  }) => <MockView testID={`preview:${profile.did}:${size}:${String(live)}`} />,
}))
jest.mock('#/components/Post/PostTopic', () => ({
  PostTopic: ({value}: {value: string}) => (
    <MockText>{`topic:${value}`}</MockText>
  ),
  make: ({value}: {value: string}) => <MockText>{`topic:${value}`}</MockText>,
}))
jest.mock('#/components/Post/Edited', () => ({
  EditedIcon: ({post}: {post: {uri: string}}) => (
    <MockText>{`edited:${post.uri}`}</MockText>
  ),
}))
jest.mock('#/components/Link', () => ({
  Link: ({
    children,
    to,
    label,
    onPress,
  }: {
    children: React.ReactNode
    to: string
    label: string
    onPress: () => void
  }) => (
    <MockPressable
      testID={to}
      accessibilityLabel={label}
      accessibilityHint=""
      onPress={onPress}>
      {children}
    </MockPressable>
  ),
  InlineLinkText: ({
    children,
    to,
    label,
  }: {
    children: React.ReactNode
    to: string
    label: string
  }) => (
    <MockText testID={to} accessibilityLabel={label} accessibilityHint="">
      {children}
    </MockText>
  ),
  WebOnlyInlineLinkText: ({
    children,
    to,
    label,
    onPress,
  }: {
    children: React.ReactNode
    to: string
    label: string
    onPress?: () => void
  }) => (
    <MockText
      testID={to}
      accessibilityLabel={label}
      accessibilityHint=""
      onPress={onPress}>
      {children}
    </MockText>
  ),
}))

beforeEach(() => {
  mockModerationOpts = mockOpts
  mockEnabled = true
  mockShadow = undefined
  mockCalls.length = 0
})

it('filters blocked likers and renders reordered translated React component values', async () => {
  const screen = await renderAsync(
    wrap(
      <KnownLikers post={post} feature={Features.PostFeedKnownLikersEnable} />,
    ),
  )
  expect(screen.getByTestId('hover:did:plc:alice')).toBeTruthy()
  expect(screen.getByTestId('hover:did:plc:bob')).toBeTruthy()
  expect(screen.queryByTestId('hover:did:plc:blocked')).toBeNull()
  expect(screen.getByText('Alice')).toBeTruthy()
  expect(screen.getByText('Bob')).toBeTruthy()
  const rendered = JSON.stringify(screen.toJSON())
  expect(rendered.indexOf('hover:did:plc:bob')).toBeLessThan(
    rendered.indexOf('hover:did:plc:alice'),
  )
  fireEvent.press(screen.getByTestId('/profile/alice.test/post/abc/liked-by'))
  expect(mockCalls).toEqual([['post:likedBy:click', {}]])
  await screen.unmountAsync()
  mockEnabled = false
  const hidden = await renderAsync(
    wrap(
      <KnownLikers post={post} feature={Features.PostFeedKnownLikersEnable} />,
    ),
  )
  expect(hidden.toJSON()).toBeNull()
})

it('uses the shadow profile and preserves author cache-before-open and post cache-only actions', async () => {
  mockShadow = {...author, handle: 'alias.test', displayName: 'Alias'}
  const screen = await renderAsync(
    wrap(
      <PostMeta
        author={author}
        moderation={moderatePost(post, mockOpts)}
        postHref="/post"
        postUri={post.uri}
        timestamp={post.indexedAt}
        topic="topic"
        editedAt={post.indexedAt}
        showAvatar
        onOpenAuthor={() => {
          mockCalls.push('opened')
        }}
      />,
    ),
  )
  expect(screen.getByTestId('preview:did:plc:alice:16:true')).toBeTruthy()
  expect(screen.getByText('topic:topic')).toBeTruthy()
  expect(screen.getByText(`edited:${post.uri}`)).toBeTruthy()
  const links = screen.getAllByTestId('/profile/alias.test')
  fireEvent.press(links[0])
  fireEvent.press(screen.getByTestId('/post'))
  expect(mockCalls).toEqual([
    [mockClient, mockShadow],
    'opened',
    [mockClient, mockShadow],
  ])
})

it('hides the post topic when actual moderation blurs content', async () => {
  const moderated = moderatePost(
    {
      ...post,
      labels: [
        {
          src: 'did:plc:labeler',
          uri: post.uri,
          val: '!warn',
          cts: post.indexedAt,
        },
      ],
    },
    {
      ...mockOpts,
      prefs: {
        ...mockOpts.prefs,
        labelers: [{did: 'did:plc:labeler', labels: {}}],
      },
    },
  )
  expect(
    moderated.ui('contentList').blur || moderated.ui('contentView').blur,
  ).toBe(true)
  const screen = await renderAsync(
    wrap(
      <PostMeta
        author={author}
        moderation={moderated}
        postHref="/post"
        postUri={post.uri}
        timestamp={post.indexedAt}
        topic="topic"
      />,
    ),
  )
  expect(screen.queryByText('topic:topic')).toBeNull()
})
