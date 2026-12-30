import {type PropsWithChildren, useRef as mockUseRef} from 'react'
import {
  type PressableProps,
  Text as MockText,
  View as MockView,
  type ViewProps,
} from 'react-native'
import {type SharedValue} from 'react-native-reanimated'
import {i18n as globalI18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {fireEvent, renderAsync} from '@testing-library/react-native'

import {
  ScaleAndFadeIn,
  ScaleAndFadeOut,
} from '#/lib/custom-animations/ScaleAndFade'
import {messages as en} from '#/locale/locales/en/messages'
import {type SystemMessageGroupItem} from '#/screens/Messages/components/groupSystemMessages'
import {MessageItemEmbed} from './MessageItemEmbed'
import {MessageItemInviteEmbed} from './MessageItemInviteEmbed'
import {NewMessagesPill} from './NewMessagesPill'
import {SystemMessageGroup} from './SystemMessageGroup'

const mockTiming = jest.fn((n: number, _options?: {duration: number}) => n)
const mockInterpolate = jest.fn(
  (n: number, _bounds: number[], colors: string[]) => colors[n ? 1 : 0],
)
const mockTap = jest.fn()
const mockSchedule = jest.fn((f: () => void) => f())
const mockEmbed = jest.fn((_props: {embed: unknown}) => {})
const mockRoot = jest.fn((_props: {initialPreview: unknown}) => {})
let mockWeb = false
let mockStatus = 'loading'
const mockTheme = {
  atoms: {
    text_contrast_medium: {color: '#777'},
    text: {color: '#000'},
    bg: {backgroundColor: '#fff'},
    border_contrast_low: {borderColor: '#bbb'},
  },
  palette: {
    primary_50: '#aaa',
    contrast_50: '#bbb',
    primary_300: '#ccc',
    primary_100: '#ddd',
  },
}
function mockBuilder(name: string) {
  return {duration: (n: number) => ({name, duration: n})}
}
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {
    View: MockView,
    createAnimatedComponent: () =>
      function MockAnimatedPressable(
        props: ViewProps &
          Pick<PressableProps, 'onPress' | 'onPressIn' | 'onPressOut'>,
      ) {
        return <MockView {...props} testID="animatedPill" />
      },
  },
  withTiming: (...args: Parameters<typeof mockTiming>) => mockTiming(...args),
  interpolateColor: (...args: Parameters<typeof mockInterpolate>) =>
    mockInterpolate(...args),
  useSharedValue: (n: number) => {
    const ref = mockUseRef(n)
    return {
      get: () => ref.current,
      set: (v: number) => {
        ref.current = v
      },
    }
  },
  useDerivedValue: (f: () => number) => ({get: () => f()}),
  useAnimatedStyle: (f: () => unknown) => f(),
  FadeIn: mockBuilder('in'),
  FadeOut: mockBuilder('out'),
  LinearTransition: mockBuilder('layout'),
}))
jest.mock('react-native-worklets', () => ({
  scheduleOnRN: (f: () => void) => mockSchedule(f),
}))
jest.mock('react-native-safe-area-context', () => ({
  useSafeAreaInsets: () => ({bottom: 12}),
}))
jest.mock('#/alf', () => ({
  atoms: {},
  useTheme: () => mockTheme,
  native: (x: unknown) => (mockWeb ? undefined : x),
  web: (x: unknown) => (mockWeb ? x : undefined),
}))
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('#/lib/haptics/Haptics', () => ({useHaptics: () => ({tap: mockTap})}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/icons/SvgIconChevron', () => ({
  ChevronBottom_Stroke2_Corner0_Rounded: MockView,
}))
jest.mock('#/components/icons/SvgIconArrow', () => ({
  ArrowBottom_Stroke2_Corner0_Rounded: MockView,
}))
jest.mock('./SystemMessageItem', () => ({
  SystemMessageItem: ({item}: {item: {key: string}}) => (
    <MockText>{item.key}</MockText>
  ),
}))
jest.mock('#/components/Post/Embed/PostEmbed', () => {
  const mockComponent = (p: {embed: unknown}) => {
    mockEmbed(p)
    return <MockView testID="embed" />
  }
  return {
    PostEmbedViewContext: {ChatMessage: 'chat'},
    Embed: mockComponent,
    make: mockComponent,
  }
})
jest.mock('#/components/dms/ChatInvite', () => ({
  Root: (p: PropsWithChildren<{initialPreview: unknown}>) => {
    mockRoot(p)
    return <MockView>{p.children}</MockView>
  },
  useChatInvite: () => ({status: mockStatus}),
  Loading: () => <MockText>loading</MockText>,
  Unavailable: () => <MockText>unavailable</MockText>,
  Card: () => <MockText>card</MockText>,
  JoinButton: () => <MockText>join</MockText>,
}))
jest.mock('#/state/messages/convo/convoProvider', () => ({
  useConvoActive: () => ({convo: {view: {id: 'conversation'}}}),
}))
jest.mock('#/state/queries/joinLinks', () => ({
  isKnownJoinLinkPreview: (x: {code?: string}) => typeof x.code === 'string',
}))
const local = setupI18n({locale: 'en', messages: {en}})
beforeEach(() => {
  mockWeb = false
  mockStatus = 'loading'
  jest.clearAllMocks()
  globalI18n.load('en', en)
  globalI18n.activate('en')
})
it('preserves both layout worklets and one-argument timing calls', () => {
  expect(ScaleAndFadeIn()).toEqual({
    animations: {opacity: 1, transform: [{scale: 1}]},
    initialValues: {opacity: 0, transform: [{scale: 0.7}]},
  })
  expect(ScaleAndFadeOut()).toEqual({
    animations: {opacity: 0, transform: [{scale: 0.7}]},
    initialValues: {opacity: 1, transform: [{scale: 1}]},
  })
  expect(mockTiming.mock.calls).toEqual([[1], [1], [0], [0.7]])
})
it('groups updates, toggles exact keys and times the chevron', async () => {
  const item: SystemMessageGroupItem = {
    type: 'system-message-group',
    key: 'group',
    items: [
      {
        type: 'system-message',
        key: 'child',
        message: {
          id: 'm',
          rev: 'r',
          sentAt: '2026-01-01T00:00:00.000Z',
          data: {$type: 'chat.bsky.convo.defs#systemMessageDataCreateJoinLink'},
        },
      },
    ],
  }
  const onToggle = jest.fn()
  const relatedProfiles = new Map()
  const tree = await renderAsync(
    <I18nProvider i18n={local}>
      <SystemMessageGroup
        item={item}
        expanded
        onToggle={onToggle}
        relatedProfiles={relatedProfiles}
      />
    </I18nProvider>,
  )
  expect(tree.getByText('1 chat update')).toBeTruthy()
  expect(tree.getByText('child')).toBeTruthy()
  expect(mockTiming).toHaveBeenCalledWith(-180, {duration: 200})
  fireEvent.press(tree.getByTestId('systemMessageGroupToggle'))
  expect(onToggle).toHaveBeenCalledWith('group')
  await tree.rerenderAsync(
    <I18nProvider i18n={local}>
      <SystemMessageGroup
        item={item}
        expanded={false}
        onToggle={onToggle}
        relatedProfiles={relatedProfiles}
      />
    </I18nProvider>,
  )
  expect(tree.queryByText('child')).toBeNull()
  expect(mockTiming).toHaveBeenCalledWith(0, {duration: 200})
  await tree.unmountAsync()
})
it('presses the pill with native timing and original haptic callback', async () => {
  const onPress = jest.fn()
  const r = await renderAsync(<NewMessagesPill onPress={onPress} />)
  const press = r.getByTestId('animatedPill')
  fireEvent(press, 'pressIn')
  fireEvent(press, 'pressOut')
  fireEvent.press(press)
  expect(mockTiming.mock.calls).toEqual([
    [1.075, {duration: 100}],
    [1, {duration: 100}],
  ])
  expect(mockSchedule).toHaveBeenCalledWith(mockTap)
  expect(onPress).toHaveBeenCalledTimes(1)
  mockTiming.mockClear()
  mockWeb = true
  fireEvent(press, 'pressIn')
  fireEvent(press, 'pressOut')
  expect(mockTiming).not.toHaveBeenCalled()
  await r.unmountAsync()
})
it('keeps embed reference, corner shape and native interpolation', async () => {
  const embed = {
    $type: 'app.bsky.embed.record#view',
    record: {
      $type: 'app.bsky.embed.record#viewNotFound',
      uri: 'at://did:plc:a/app.bsky.feed.post/x',
      notFound: true,
    },
  } as const
  const highlightSV = {get: () => 1} as SharedValue<number>
  const tree = await renderAsync(
    <MessageItemEmbed
      embed={embed}
      highlightSV={highlightSV}
      isFromSelf
      isGroupChat
      squaredTopCorner
      squaredBottomCorner={false}
    />,
  )
  expect(mockEmbed.mock.calls[0][0]).toMatchObject({
    embed,
    allowNestedQuotes: true,
    viewContext: 'chat',
    style: [
      undefined,
      undefined,
      undefined,
      {borderBottomRightRadius: 20, borderTopRightRadius: 4},
    ],
  })
  expect(mockEmbed.mock.calls[0][0].embed).toBe(embed)
  expect(mockInterpolate).toHaveBeenCalledWith(1, [0, 1], ['#aaa', '#ccc'])
  await tree.unmountAsync()
})
it('passes known invite preview through unchanged and selects actual status branch', async () => {
  const joinLinkPreview = {code: 'code'}
  const embed = {
    $type: 'chat.bsky.embed.joinLink#view',
    joinLinkPreview,
  } as Parameters<typeof MessageItemInviteEmbed>[0]['embed']
  const highlightSV = {get: () => 0} as SharedValue<number>
  const props = {
    embed,
    highlightSV,
    isFromSelf: false,
    isGroupChat: true,
    squaredTopCorner: false,
    squaredBottomCorner: true,
  }
  const r = await renderAsync(<MessageItemInviteEmbed {...props} />)
  expect(r.getByText('loading')).toBeTruthy()
  expect(mockRoot.mock.calls[0][0]).toMatchObject({
    code: 'code',
    currentConvoId: 'conversation',
    hasFixedHeight: false,
  })
  expect(mockRoot.mock.calls[0][0].initialPreview).toBe(joinLinkPreview)
  expect(mockInterpolate).toHaveBeenCalledWith(0, [0, 1], ['#bbb', '#ddd'])
  await r.unmountAsync()
  mockStatus = 'available'
  const available = await renderAsync(<MessageItemInviteEmbed {...props} />)
  expect(available.getByText('card')).toBeTruthy()
  expect(available.getByText('join')).toBeTruthy()
  await available.unmountAsync()
  mockStatus = 'unavailable'
  const unavailable = await renderAsync(<MessageItemInviteEmbed {...props} />)
  expect(unavailable.getByText('unavailable')).toBeTruthy()
  await unavailable.unmountAsync()
})
