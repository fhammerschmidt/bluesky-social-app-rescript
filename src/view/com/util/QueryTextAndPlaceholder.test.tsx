import {Text as MockText, View as MockView} from 'react-native'
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {renderAsync} from '@testing-library/react-native'

import {FeedNameText} from '#/view/com/util/FeedInfoText'
import {
  LoadingPlaceholder,
  NotificationFeedLoadingPlaceholder,
  NotificationLoadingPlaceholder,
  ProfileCardFeedLoadingPlaceholder,
  ProfileCardLoadingPlaceholder,
} from '#/view/com/util/LoadingPlaceholder'
import {UserInfoText} from '#/view/com/util/UserInfoText'
import {AvatarStack, AvatarStackWithFetch} from '#/components/AvatarStack'
import type * as bsky from '#/types/bsky'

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
let mockProfileQuery: {data?: bsky.profile.AnyProfileView; isError: boolean} = {
  isError: false,
}
let mockFeedQuery: {data?: {displayName?: string}; isError: boolean} = {
  isError: false,
}
let mockProfilesQuery: {
  data?: {profiles?: bsky.profile.AnyProfileView[]}
  error?: Error
} = {}
let mockWeb = false
const mockCalls: unknown[] = []
const mockLogs: unknown[] = []
const profile: bsky.profile.AnyProfileView = {
  did: 'did:plc:alice',
  handle: 'Alice.test',
  displayName: ' Alice ✓ ',
  avatar: 'https://example.test/a.png',
}

jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfileQuery: (options: unknown) => {
    mockCalls.push(options)
    return mockProfileQuery
  },
  useProfilesQuery: (options: unknown) => {
    mockCalls.push(options)
    return mockProfilesQuery
  },
}))
jest.mock('#/state/queries/feedSourceInfo', () => ({
  useFeedSourceInfoQuery: (options: unknown) => {
    mockCalls.push(options)
    return mockFeedQuery
  },
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModerationOpts,
}))
jest.mock('#/logger', () => ({
  logger: {error: (...args: unknown[]) => mockLogs.push(args)},
}))
jest.mock('#/alf', () => ({
  atoms: {
    relative: {position: 'relative'},
    flex_row: {flexDirection: 'row'},
    align_center: {alignItems: 'center'},
    align_end: {alignItems: 'flex-end'},
    ml_2xs: {marginLeft: 2},
    mt_2xs: {marginTop: 2},
    pr_sm: {paddingRight: 8},
    pt_2xs: {paddingTop: 2},
  },
  useTheme: () => ({
    palette: {contrast_50: '#ddd'},
    atoms: {
      bg_contrast_25: {backgroundColor: '#eee'},
      bg: {backgroundColor: '#fff'},
    },
  }),
  platform: (value: {native: unknown; web: unknown}) =>
    mockWeb ? value.web : value.native,
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Link', () => ({
  InlineLinkText: ({
    children,
    label,
    to,
  }: {
    children: React.ReactNode
    label: string
    to: string
  }) => (
    <MockText accessibilityLabel={label} accessibilityHint="" testID={to}>
      {children}
    </MockText>
  ),
  WebOnlyInlineLinkText: ({
    children,
    label,
    to,
  }: {
    children: React.ReactNode
    label: string
    to: string
  }) => (
    <MockText accessibilityLabel={label} accessibilityHint="" testID={to}>
      {children}
    </MockText>
  ),
}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  UserAvatar: ({
    type,
    avatar,
    size,
  }: {
    type: string
    avatar?: string
    size: number
  }) => <MockView testID={`avatar:${type}:${avatar}:${size}`} />,
}))
jest.mock('#/components/icons/nano', () => ({
  withNanoGlyph: (Icon: unknown) => Icon,
}))

beforeEach(() => {
  mockModerationOpts = mockOpts
  mockProfileQuery = {isError: false}
  mockFeedQuery = {isError: false}
  mockProfilesQuery = {}
  mockWeb = false
  mockCalls.length = 0
  mockLogs.length = 0
})

it('preserves profile query options, selected attributes, fallback and error priority', async () => {
  const screen = await renderAsync(<UserInfoText did={profile.did} />)
  expect(screen.queryByText('user')).toBeNull()
  expect(mockCalls[0]).toEqual({did: profile.did, staleTime: Infinity})
  mockProfileQuery = {data: profile, isError: false}
  await screen.rerenderAsync(
    <UserInfoText did={profile.did} attr="displayName" prefix="@" />,
  )
  expect(screen.getByText('@Alice')).toBeTruthy()
  expect(screen.getByTestId('/profile/Alice.test')).toBeTruthy()
  mockProfileQuery = {data: profile, isError: true}
  await screen.rerenderAsync(<UserInfoText did={profile.did} failed="Hidden" />)
  expect(screen.getByText('Hidden')).toBeTruthy()
  expect(screen.queryByTestId('/profile/Alice.test')).toBeNull()
})

it('uses feed source name, URI fallback and platform loading style', async () => {
  const renderFeed = () =>
    renderAsync(<FeedNameText uri="at://did:plc:a/feed/name" href="/feed" />)
  const native = await renderFeed()
  const before = native.toJSON()
  await native.unmountAsync()
  mockWeb = true
  const web = await renderFeed()
  expect(web.toJSON()).not.toEqual(before)
  await web.unmountAsync()
  mockFeedQuery = {isError: true}
  const fallback = await renderFeed()
  expect(fallback.getByText('name')).toBeTruthy()
  await fallback.unmountAsync()
  mockFeedQuery = {data: {displayName: ' Feed ✓ '}, isError: false}
  const named = await renderFeed()
  expect(named.getByText('Feed')).toBeTruthy()
})

it('renders profiles with actual SDK moderation, pending rows and correct fetch errors', async () => {
  const screen = await renderAsync(
    <AvatarStack profiles={[profile]} size={20} borderWidth={1} />,
  )
  expect(
    screen.getByTestId('avatar:user:https://example.test/a.png:18'),
  ).toBeTruthy()
  mockModerationOpts = undefined
  await screen.rerenderAsync(
    <AvatarStack profiles={[profile]} numPending={3} />,
  )
  expect(
    screen.queryByTestId('avatar:user:https://example.test/a.png:18'),
  ).toBeNull()
  mockProfilesQuery = {
    error: Object.assign(new Error('aborted'), {name: 'AbortError'}),
  }
  await screen.rerenderAsync(<AvatarStackWithFetch profiles={['alice.test']} />)
  expect(screen.toJSON()).toBeNull()
  expect(mockLogs).toEqual([])
  mockProfilesQuery = {error: new Error('failed')}
  await screen.rerenderAsync(
    <AvatarStackWithFetch key="failed" profiles={['alice.test']} />,
  )
  expect(screen.toJSON()).toBeNull()
  expect(mockLogs).toHaveLength(1)
})

it('renders all loading placeholder variants without shared element keys', async () => {
  const screen = await renderAsync(
    <>
      <LoadingPlaceholder width="90%" height={undefined} />
      <NotificationLoadingPlaceholder />
      <ProfileCardLoadingPlaceholder />
      <NotificationFeedLoadingPlaceholder />
      <ProfileCardFeedLoadingPlaceholder />
    </>,
  )
  expect(screen.toJSON()).toHaveLength(25)
})
