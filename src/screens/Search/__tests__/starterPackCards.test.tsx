import {type PropsWithChildren} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {
  act,
  fireEventAsync,
  renderAsync,
  renderHookAsync,
} from '@testing-library/react-native'

import {getStarterPackOgCard} from '#/lib/strings/starterPack'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import * as Shared from '#/components/StarterPack/StarterPackCard'
import * as Search from '../components/SearchStarterPackCard'

type View = Parameters<typeof Shared.useStarterPackLink>[0]['view']
type SearchView = Parameters<typeof Search.StarterPackCard>[0]['view']
type Profile = Parameters<typeof Search.AvatarStack>[0]['profiles'][number]
let mockOwn = false
let mockGtPhone = false
let mockModeration = true
const mockQc = {}
const mockEvents: unknown[][] = []
const mockResolved = jest.fn((...args: unknown[]) => {
  mockEvents.push(['resolved', ...args])
})
const mockPrecache = jest.fn((...args: unknown[]) => {
  mockEvents.push(['precache', ...args])
})
const mockLink = jest.fn((_props: Record<string, unknown>) => {})
const mockUseLink = jest.fn((_props: Record<string, unknown>) => {})
const mockButton = jest.fn((_props: Record<string, unknown>) => {})
const mockAvatar = jest.fn((_props: Record<string, unknown>) => {})
const mockImage = jest.fn((_props: Record<string, unknown>) => {})
const mockModerate = jest.fn((profile: Profile) => ({
  ui: (_key: string) => ({profile}),
}))
const mockOpen = jest.fn((event: unknown) => {
  mockEvents.push(['open', event])
})
const mockAtoms = new Proxy({}, {get: (_target, key) => ({atom: String(key)})})
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => ({
    atoms: {
      border_contrast_low: {borderColor: 'grey'},
      bg_contrast_25: {backgroundColor: 'gray'},
      text_contrast_medium: {color: 'silver'},
      text_contrast_low: {color: 'dark'},
    },
  }),
  useBreakpoints: () => ({gtPhone: mockGtPhone}),
  web: (style: unknown) => style,
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({
    currentAccount: mockOwn ? {did: 'did:plc:owner'} : undefined,
  }),
}))
jest.mock('@tanstack/react-query', () => ({useQueryClient: () => mockQc}))
jest.mock('#/state/queries/resolveUri', () => ({
  precacheResolvedUri: (...args: unknown[]) => mockResolved(...args),
}))
jest.mock('#/state/queries/starterPackQueries', () => ({
  precacheStarterPack: (...args: unknown[]) => mockPrecache(...args),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => (mockModeration ? {} : undefined),
}))
jest.mock('@bsky/sdk/moderation', () => ({
  moderateProfile: (profile: Profile) => mockModerate(profile),
}))
jest.mock('#/components/Link', () => ({
  useLink: (props: Record<string, unknown> & {onPress: () => void}) => {
    mockUseLink(props)
    return {
      onPress: (event: unknown) => {
        mockOpen(event)
        props.onPress()
      },
    }
  },
  Link: (
    props: Record<string, unknown> & {
      label: string
      onPress: () => void
      children:
        | React.ReactNode
        | ((state: {hovered: boolean; pressed: boolean}) => React.ReactNode)
    },
  ) => {
    mockLink(props)
    return (
      <MockPressable
        accessibilityRole="link"
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}>
        {typeof props.children === 'function'
          ? props.children({hovered: false, pressed: false})
          : props.children}
      </MockPressable>
    )
  },
}))
jest.mock('#/components/Button', () => ({
  Button: (
    props: PropsWithChildren<
      Record<string, unknown> & {label: string; onPress: () => void}
    >,
  ) => {
    mockButton(props)
    return (
      <MockPressable
        accessibilityRole="button"
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}>
        {props.children}
      </MockPressable>
    )
  },
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/SubtleHover', () => ({SubtleHover: () => null}))
jest.mock('#/components/MediaInsetBorder', () => ({
  MediaInsetBorder: () => <MockView testID="avatar-placeholder" />,
}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  UserAvatar: (props: Record<string, unknown>) => {
    mockAvatar(props)
    return <MockView testID="avatar" />
  },
}))
jest.mock('#/view/com/util/LoadingPlaceholder', () => ({
  LoadingPlaceholder: () => <MockView testID="loading" />,
}))
jest.mock('#/components/icons/SvgIconStarterPack', () => ({
  StarterPackMultiPathLarge: () => null,
}))
jest.mock('#/components/icons/SvgIconPlus', () => ({
  PlusSmall_Stroke2_Corner0_Rounded: () => <MockView testID="plus" />,
}))
jest.mock('expo-image', () => ({
  Image: (props: Record<string, unknown>) => {
    mockImage(props)
    return <MockView testID="image" />
  },
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function Wrapper({children}: PropsWithChildren) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
const profiles = Array.from({length: 12}, (_, i) => ({
  did: 'did:plc:p' + String(i),
  handle: 'p' + String(i) + '.test',
  avatar: 'https://example.test/' + String(i),
  associated: {labeler: i === 0},
})) as unknown as Profile[]
const view = {
  uri: 'at://did:plc:owner/app.bsky.graph.starterpack/pack',
  cid: 'cid',
  creator: {did: 'did:plc:owner', handle: 'owner.test'},
  record: {
    $type: 'app.bsky.graph.starterpack',
    name: 'Great pack',
    description: 'Read this pack',
    list: 'at://did:plc:owner/app.bsky.graph.list/list',
    createdAt: '2026-01-01T00:00:00Z',
  },
  joinedAllTimeCount: 50,
  list: {listItemCount: 14},
  listItemsSample: profiles.map(subject => ({subject})),
} as unknown as SearchView
const invalid = {
  ...view,
  record: {$type: 'app.bsky.feed.post', text: 'not a pack'},
} as unknown as SearchView
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockOwn = false
  mockGtPhone = false
  mockModeration = true
  i18n.activate('en')
})

test('actual starter-pack schema, AtUri route, handle fallback and ordered cache writes', async () => {
  const {result, rerenderAsync} = await renderHookAsync(
    ({pack}: {pack: View}) => Shared.useStarterPackLink({view: pack}),
    {initialProps: {pack: view}, wrapper: Wrapper},
  )
  expect(result.current.to).toBe('/starter-pack/owner.test/pack')
  expect(result.current.label).toBe('Navigate to Great pack')
  result.current.precache()
  expect(mockEvents).toEqual([
    ['resolved', mockQc, 'owner.test', 'did:plc:owner'],
    ['precache', mockQc, view],
  ])
  expect(mockPrecache.mock.calls.at(-1)?.[1]).toBe(view)
  await rerenderAsync({
    pack: {
      ...view,
      creator: {...view.creator, handle: '' as Profile['handle']},
    },
  })
  expect(result.current.to).toBe('/starter-pack/did:plc:owner/pack')
  await rerenderAsync({pack: invalid})
  expect(result.current.label).toBe('Navigate to Starter Pack')
})
test('actual shared card creator labels, description, join threshold and Embed image identity', async () => {
  const screen = await renderAsync(<Shared.Card starterPack={view} />, {
    wrapper: Wrapper,
  })
  expect(screen.getByText('Great pack')).toBeTruthy()
  expect(
    screen.getByText('Starter Pack by \u202a@owner.test\u202c'),
  ).toBeTruthy()
  expect(screen.getByText('Read this pack')).toBeTruthy()
  expect(screen.getByText('50 users have joined!')).toBeTruthy()
  mockOwn = true
  await screen.rerenderAsync(
    <Shared.Card starterPack={{...view, joinedAllTimeCount: 49}} />,
  )
  expect(screen.getByText('Starter Pack by you')).toBeTruthy()
  expect(screen.queryByText('49 users have joined!')).toBeNull()
  await screen.rerenderAsync(<Shared.Card starterPack={invalid} />)
  expect(screen.queryByText('Great pack')).toBeNull()
  await screen.unmountAsync()
  mockOwn = false
  const embed = await renderAsync(<Shared.Embed starterPack={view} />, {
    wrapper: Wrapper,
  })
  expect(mockImage.mock.calls.at(-1)?.[0].source).toBe(
    getStarterPackOgCard(view),
  )
  expect(embed.getByText('Great pack')).toBeTruthy()
  await fireEventAsync.press(
    embed.getByRole('link', {name: 'Navigate to Great pack'}),
  )
  expect(mockEvents).toEqual([
    ['resolved', mockQc, 'owner.test', 'did:plc:owner'],
    ['precache', mockQc, view],
  ])
})
test('shared Link forwards render-prop children and preserves original ignored onPress prop', async () => {
  const ignored = jest.fn()
  const screen = await renderAsync(
    <Shared.Link starterPack={view} onPress={ignored}>
      {() => <MockText>render prop</MockText>}
    </Shared.Link>,
    {wrapper: Wrapper},
  )
  expect(screen.getByText('render prop')).toBeTruthy()
  await fireEventAsync.press(
    screen.getByRole('link', {name: 'Navigate to Great pack'}),
  )
  expect(ignored).not.toHaveBeenCalled()
  expect(mockPrecache.mock.calls.at(-1)?.[1]).toBe(view)
})
test('Search card event propagation and cache/callback order; invalid schema still initializes link hook', async () => {
  const onPress = () => mockEvents.push(['press'])
  const screen = await renderAsync(
    <Search.StarterPackCard view={view} onPress={onPress} />,
    {wrapper: Wrapper},
  )
  expect(screen.getByText('Great pack')).toBeTruthy()
  expect(screen.getByText('By \u202a@owner.test\u202c')).toBeTruthy()
  expect(screen.getByText('+6')).toBeTruthy()
  const options = mockUseLink.mock.calls.at(-1)?.[0]
  expect(options).toMatchObject({
    to: '/starter-pack/owner.test/pack',
    displayText: 'Navigate to Great pack',
  })
  const event = {stopPropagation: () => mockEvents.push(['stop'])}
  const button = mockButton.mock.calls.at(-1)?.[0]
  const press = button?.onPress
  if (typeof press !== 'function') throw new Error('Expected button handler')
  act(() => {
    ;(press as (event: unknown) => void)(event)
  })
  expect(mockEvents).toEqual([
    ['stop'],
    ['open', event],
    ['resolved', mockQc, 'owner.test', 'did:plc:owner'],
    ['precache', mockQc, view],
    ['press'],
  ])
  mockEvents.length = 0
  await fireEventAsync.press(
    screen.getByRole('link', {name: 'Navigate to Great pack'}),
  )
  expect(mockEvents).toEqual([
    ['resolved', mockQc, 'owner.test', 'did:plc:owner'],
    ['precache', mockQc, view],
    ['press'],
  ])
  mockOwn = true
  mockGtPhone = true
  await screen.rerenderAsync(
    <Search.StarterPackCard view={view} onPress={onPress} />,
  )
  expect(screen.getByText('By you')).toBeTruthy()
  expect(screen.getByText('+3')).toBeTruthy()
  await screen.rerenderAsync(<Search.StarterPackCard view={invalid} />)
  expect(mockUseLink.mock.calls.at(-1)?.[0]).toMatchObject({
    displayText: 'Navigate to Starter Pack',
  })
  expect(screen.queryByText('Great pack')).toBeNull()
})
test('measured avatars, labeler flag, moderation and pending/plus layout', async () => {
  const screen = await renderAsync(
    <Search.AvatarStack
      profiles={profiles.slice(0, 8)}
      numPending={8}
      total={14}
    />,
    {wrapper: Wrapper},
  )
  expect(screen.getByText('+6')).toBeTruthy()
  expect(screen.getAllByTestId('avatar-placeholder')).toHaveLength(8)
  const layout = screen
    .UNSAFE_getAllByType(MockView)
    .find(node => typeof node.props.onLayout === 'function')
  expect(layout).toBeDefined()
  if (!layout) throw new Error('Expected avatar layout')
  await fireEventAsync(layout, 'layout', {nativeEvent: {layout: {width: 24}}})
  expect(screen.getAllByTestId('avatar')).toHaveLength(8)
  expect(mockAvatar.mock.calls[0][0]).toMatchObject({
    size: 24,
    avatar: profiles[0].avatar,
    type: 'labeler',
    moderation: {profile: profiles[0]},
  })
  expect(mockAvatar.mock.calls[1][0]).toMatchObject({type: 'user'})
  mockModeration = false
  await screen.rerenderAsync(
    <Search.AvatarStack profiles={profiles.slice(0, 8)} numPending={8} />,
  )
  expect(screen.getAllByTestId('avatar-placeholder')).toHaveLength(8)
  expect(screen.getByTestId('plus')).toBeTruthy()
  await screen.unmountAsync()
  mockGtPhone = true
  const skeleton = await renderAsync(<Search.StarterPackCardSkeleton />, {
    wrapper: Wrapper,
  })
  expect(skeleton.getAllByTestId('avatar-placeholder')).toHaveLength(11)
  expect(skeleton.getAllByTestId('loading')).toHaveLength(3)
})

test('actual German catalog preserves the named join-count plural', async () => {
  mockOwn = true
  i18n.activate('de')
  const screen = await renderAsync(<Shared.Card starterPack={view} />, {
    wrapper: Wrapper,
  })
  expect(screen.getByText('Startpaket von dir')).toBeTruthy()
  expect(screen.getByText('50 Nutzer sind beigetreten!')).toBeTruthy()
})
