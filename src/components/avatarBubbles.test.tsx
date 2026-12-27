import {
  createContext,
  type PropsWithChildren,
  useContext as mockUseContext,
  useRef as mockUseRef,
} from 'react'
import {View as MockView} from 'react-native'
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {renderAsync} from '@testing-library/react-native'

import {AvatarBubbles} from './AvatarBubbles'

const mockViewer = {
  did: 'did:plc:viewer' as const,
  handle: 'viewer.test' as const,
  avatar: 'https://example.test/viewer.jpg' as const,
}
const mockAlice = {
  did: 'did:plc:alice' as const,
  handle: 'alice.test' as const,
  avatar: 'https://example.test/alice.jpg' as const,
}
const bob = {
  did: 'did:plc:bob' as const,
  handle: 'bob.test' as const,
  avatar: 'https://example.test/bob.jpg' as const,
}
const mockShadowAlice = {
  ...mockAlice,
  avatar: 'https://example.test/shadow.jpg' as const,
}
const profiles = [mockViewer, mockAlice, bob]
const opts: ModerationOpts = {
  userDid: mockViewer.did,
  prefs: {
    adultContentEnabled: true,
    labels: {},
    labelers: [],
    mutedWords: [],
    hiddenPosts: [],
  },
}
const mockContext = createContext<ModerationOpts | undefined>(opts)
const mockEvents: unknown[] = []
let mockNextId = 0
const mockAvatar = jest.fn(
  (_props: {avatar?: string; size: number; moderation: unknown}) => {},
)
const mockIcon = jest.fn((_props: unknown) => {})
const mockAnimatedView = jest.fn((_props: {style?: unknown}) => {})
const mockTheme = {
  atoms: {
    text_inverted: {color: '#fff'},
    bg_contrast_200: {backgroundColor: '#eee'},
  },
}

jest.mock('#/alf', () => ({atoms: {}, useTheme: () => mockTheme}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockViewer}),
}))
jest.mock('#/state/cache/profileShadow', () => ({
  useMaybeProfileShadow: (profile: typeof mockAlice | undefined) =>
    profile === mockAlice ? mockShadowAlice : profile,
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockUseContext(mockContext),
}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  UserAvatar: (props: {avatar?: string; size: number; moderation: unknown}) => {
    mockAvatar(props)
    return null
  },
}))
jest.mock('#/components/icons/SvgIconPerson', () => ({
  Person_Filled_Corner2_Rounded: (props: unknown) => {
    mockIcon(props)
    return null
  },
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {
    View: (props: PropsWithChildren<{style?: unknown}>) => {
      mockAnimatedView(props)
      return <MockView>{props.children}</MockView>
    },
  },
  useSharedValue: (initial: number) => {
    const ref = mockUseRef<
      {get: () => number; set: (value: number) => void} | undefined
    >(undefined)
    if (!ref.current) {
      let value = initial
      const id = mockNextId++
      ref.current = {
        get: () => value,
        set: (next: number) => {
          mockEvents.push(['set', id, next])
          value = next
        },
      }
    }
    return ref.current
  },
  useAnimatedStyle: (f: () => unknown) => f(),
  Easing: {
    back: (value: number) => {
      mockEvents.push(['back', value])
      return {back: value}
    },
    out: (value: unknown) => {
      mockEvents.push(['out', value])
      return {out: value}
    },
  },
  withTiming: (value: number, config: unknown) => {
    mockEvents.push(['timing', value, config])
    return value
  },
  withDelay: (delay: number, value: number) => {
    mockEvents.push(['delay', delay, value])
    return value
  },
}))

const wrap = (
  children: React.ReactNode,
  moderation: ModerationOpts | undefined = opts,
) => <mockContext.Provider value={moderation}>{children}</mockContext.Provider>
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockNextId = 0
})

it('preserves filtered mockViewer, shadowed avatar identity, exact layouts, placeholder counts and true-count floor', async () => {
  const screen = await renderAsync(
    wrap(<AvatarBubbles profiles={profiles} size={56} />),
  )
  expect(mockAvatar.mock.calls.map(([p]) => [p.avatar, p.size])).toEqual([
    [mockShadowAlice.avatar, 76],
    [bob.avatar, 76],
  ])
  expect(mockAnimatedView.mock.calls.at(0)![0].style).toEqual([
    undefined,
    {height: 56, width: 56},
  ])
  expect(mockAnimatedView.mock.calls.at(1)![0].style).toEqual([
    undefined,
    undefined,
    undefined,
    {borderColor: '#fff', borderWidth: 2},
    {zIndex: 20},
    {transform: [{translateX: -2}, {translateY: -2}, {scale: 1}]},
  ])
  mockAvatar.mockClear()
  mockAnimatedView.mockClear()
  await screen.rerenderAsync(
    wrap(<AvatarBubbles profiles={profiles} self count={3} />),
  )
  expect(mockAvatar.mock.calls.map(([p]) => [p.avatar, p.size])).toEqual([
    [mockViewer.avatar, 68],
    [mockShadowAlice.avatar, 56],
    [bob.avatar, 46],
  ])
  mockAvatar.mockClear()
  mockIcon.mockClear()
  await screen.rerenderAsync(
    wrap(<AvatarBubbles profiles={[mockAlice]} count={8} />),
  )
  expect(mockAvatar.mock.calls.map(([p]) => [p.avatar, p.size])).toEqual([
    [mockShadowAlice.avatar, 68],
  ])
  expect(mockIcon.mock.calls.map(([p]) => p)).toEqual([
    {width: 28, height: 28, fill: '#fff'},
    {width: 21, height: 21, fill: '#fff'},
    {width: 16, height: 16, fill: '#fff'},
  ])
  mockAvatar.mockClear()
  mockIcon.mockClear()
  await screen.rerenderAsync(wrap(<AvatarBubbles profiles={[]} count={0} />))
  expect(mockAvatar).not.toHaveBeenCalled()
  expect(mockIcon).toHaveBeenCalledTimes(2)
})

it('preserves four staggered shared-value animations with exact native timing and easing calls', async () => {
  const screen = await renderAsync(
    wrap(<AvatarBubbles profiles={profiles} animate={false} />),
  )
  expect(mockEvents).toEqual([])
  await screen.rerenderAsync(
    wrap(<AvatarBubbles profiles={profiles} animate />),
  )
  expect(mockEvents).toEqual(
    Array.from({length: 4}, (_, i) => [
      ['set', i, 0],
      ['back', 1.75],
      ['out', {back: 1.75}],
      ['timing', 1, {duration: 250, easing: {out: {back: 1.75}}}],
      ['delay', 500 + i * 100, 1],
      ['set', i, 1],
    ]).flat(),
  )
  mockEvents.length = 0
  await screen.rerenderAsync(
    wrap(<AvatarBubbles profiles={[mockAlice]} animate count={7} />),
  )
  expect(mockEvents).toEqual([])
})
