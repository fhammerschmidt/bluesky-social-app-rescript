import {type PropsWithChildren} from 'react'
import {
  Pressable as MockPressable,
  TextInput as MockTextInput,
  View as MockView,
} from 'react-native'
import {i18n as globalI18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type chat} from '#/lexicons'
import {MessageComposer} from './MessageComposer'
import {type MessageEmbedState} from './MessageInputEmbed'

type Event = {preventDefault: () => void}
type ComposerProps = {
  internalApiRef: React.Ref<unknown>
  defaultValue: string
  editable: boolean
  onChange: (text: string) => void
  onFacetCommitted: (facet: {type: string; value: string}) => void
  onRequestSubmit: (req: {
    platform: string
    shiftKey?: boolean
    nativeEvent: Event
  }) => void
}
const mockEvents: unknown[] = []
let mockDraft = ''
let mockIos = false
let mockWeb = false
let mockLocked = false
let mockReply:
  | (chat.bsky.convo.defs.MessageView & {
      [key: symbol]: unknown
      extra?: unknown
    })
  | null = null
let mockEmbed: MessageEmbedState | undefined
const mockSetParams = (...args: unknown[]) =>
  mockEvents.push(['params', ...args])
const mockNav = {setParams: mockSetParams}
const mockClear = () => mockEvents.push(['clear'])
const mockFocus = () => mockEvents.push(['focus'])
const mockBlur = () => mockEvents.push(['blur'])
const mockComposer = jest.fn((_props: ComposerProps) => {})
const mockGradient = jest.fn((_props: {style: unknown}) => {})
const mockKeyboard = jest.fn(
  (_props: {onEnd: (evt: {progress: number}) => void}) => {},
)
const mockSchedule = jest.fn((f: () => void) => f())
const mockTheme = {
  name: 'light',
  atoms: {
    bg: {backgroundColor: '#fff'},
    bg_contrast_50: {backgroundColor: '#eee'},
    text_contrast_high: {color: '#111'},
  },
  palette: {
    contrast_50: '#aaa',
    contrast_100: '#bbb',
    primary_500: '#ccc',
    white: '#fff',
  },
}
const mockDraftApi = {
  getDraft: () => mockDraft,
  clearDraft: () => mockEvents.push(['clear-draft']),
}
const mockHaptics = {
  confirm() {
    mockEvents.push(['haptics', this === mockHaptics])
  },
}
const mockClearReply = () => mockEvents.push(['clear-reply'])
const mockSetEmbed = jest.fn(function (
  this: unknown,
  value: string | undefined,
) {
  mockEvents.push(['embed', value, this === undefined || this === globalThis])
})
const mockSend = jest.fn(function (this: unknown, ...args: unknown[]) {
  mockEvents.push(['send', this === undefined || this === globalThis, ...args])
})

jest.mock('#/env', () => ({
  get IS_ANDROID() {
    return !mockIos && !mockWeb
  },
  get IS_IOS() {
    return mockIos
  },
  get IS_WEB() {
    return mockWeb
  },
  get IS_NATIVE() {
    return !mockWeb
  },
  IS_LIQUID_GLASS: false,
}))
jest.mock('@react-navigation/native', () => ({
  useRoute: () => ({params: {conversation: 'c'}}),
  useNavigation: () => mockNav,
}))
jest.mock('#/state/emailVerification', () => ({
  useEmail: () => ({needsEmailVerification: mockLocked}),
}))
jest.mock('#/state/messages/MessageDrafts', () => ({
  useMessageDraft: () => mockDraftApi,
  useSaveMessageDraft: () => {},
}))
jest.mock('#/components/dms/MessageReplies', () => ({
  useMessageReplies: () => ({replyTo: mockReply, clearReply: mockClearReply}),
}))
jest.mock('#/lib/haptics/Haptics', () => ({useHaptics: () => mockHaptics}))
jest.mock('#/lib/custom-animations/PressableScale', () => ({
  PressableScale: MockPressable,
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: () => ({})}),
  useTheme: () => mockTheme,
  native: () => undefined,
  platform: (p: {native?: unknown; web?: unknown; default?: unknown}) =>
    mockWeb ? (p.web ?? p.default) : (p.native ?? p.default),
  tokens: {space: {sm: 8, lg: 16}},
  utils: {alpha: () => '#000'},
}))
jest.mock('#/components/GlassView', () => ({GlassView: MockView}))
jest.mock('#/components/EmojiPicker/EmojiPicker', () => ({
  Root: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Trigger: () => null,
  Picker: () => null,
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockEvents.push(['toast', ...args]),
}))
jest.mock('#/components/icons/SvgIconEmoji', () => ({
  EmojiArc_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconPaperPlane', () => ({
  PaperPlaneVertical_Filled_Stroke2_Corner1_Rounded: () => null,
}))
jest.mock('expo-glass-effect', () => ({GlassContainer: MockView}))
jest.mock('expo-linear-gradient', () => ({
  LinearGradient: (props: PropsWithChildren<{style: unknown}>) => {
    mockGradient(props)
    return <MockView>{props.children}</MockView>
  },
}))
jest.mock('@bsky.app/expo-scroll-edge-effect', () => ({
  ScrollEdgeEffect: ({children}: PropsWithChildren) => children,
}))
jest.mock('react-native-keyboard-controller', () => ({
  useKeyboardHandler: (props: {onEnd: (evt: {progress: number}) => void}) =>
    mockKeyboard(props),
  useReanimatedKeyboardAnimation: () => ({progress: {get: () => 0}}),
}))
jest.mock('react-native-worklets', () => ({
  scheduleOnRN: (f: () => void) => mockSchedule(f),
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {View: MockView},
  Extrapolation: {CLAMP: 'clamp'},
  interpolate: () => 0,
  useAnimatedStyle: (f: () => unknown) => f(),
}))
jest.mock('#/components/Composer/ComposerEditor', () => {
  const {useImperativeHandle, useRef, useState} =
    jest.requireActual<typeof import('react')>('react')
  const Composer = (props: ComposerProps) => {
    'use no memo'
    mockComposer(props)
    const [value, setValue] = useState(props.defaultValue)
    useImperativeHandle(props.internalApiRef, () => ({
      clear: () => {
        mockClear()
        setValue('')
        props.onChange('')
      },
      insert: (text: string) => {
        setValue(text)
        props.onChange(text)
      },
      setAutocompleteAnchor: () => {},
      input: {focus: mockFocus, blur: mockBlur, element: 'input'},
    }))
    return (
      <MockTextInput
        testID="input"
        accessibilityLabel="input"
        accessibilityHint=""
        value={value}
        editable={props.editable}
        onChangeText={next => {
          setValue(next)
          props.onChange(next)
        }}
      />
    )
  }
  return {
    useComposerInternalApiRef: () => useRef(null),
    Composer,
    make: Composer,
  }
})
const local = setupI18n({locale: 'en', messages: {en, de}})
const wrap = () => (
  <I18nProvider i18n={local}>
    <MessageComposer
      onSendMessage={mockSend}
      setEmbed={mockSetEmbed}
      messageEmbed={mockEmbed}
    />
  </I18nProvider>
)
const composer = () => mockComposer.mock.calls.at(-1)![0]
beforeEach(() => {
  jest.useFakeTimers()
  jest.clearAllMocks()
  mockEvents.length = 0
  mockDraft = ''
  mockIos = false
  mockWeb = false
  mockLocked = false
  mockReply = null
  mockEmbed = undefined
  local.activate('en')
  globalI18n.load('en', en)
  globalI18n.activate('en')
})
afterEach(() => jest.useRealTimers())

it('preserves guard against reentry, raw open reply spread and exactly ordered deferred send', () => {
  const marker = Symbol('reply')
  const getter = jest.fn(() => 42)
  mockReply = {
    $type: 'chat.bsky.convo.defs#messageView',
    id: 'm',
    rev: 'r',
    sender: {did: 'did:plc:a'},
    text: 'reply',
    sentAt: '2026-01-01T00:00:00.000Z',
    [marker]: 'symbol',
    get extra() {
      return getter()
    },
  }
  mockDraft = 'hello'
  const screen = render(wrap())
  mockEvents.length = 0
  const send = screen.getByLabelText('Send message')
  act(() => {
    fireEvent.press(send)
    fireEvent.press(send)
  })
  expect(mockEvents).toEqual([
    ['clear-draft'],
    ['haptics', true],
    ['embed', undefined, true],
    ['clear-reply'],
    ['clear'],
  ])
  expect(mockSend).not.toHaveBeenCalled()
  act(() => jest.advanceTimersByTime(16))
  expect(mockSend).toHaveBeenCalledTimes(1)
  expect(mockSend.mock.calls[0]).toStrictEqual([
    'hello',
    undefined,
    {...mockReply, $type: 'chat.bsky.convo.defs#messageView'},
  ])
  expect(
    mockSend.mock.contexts[0] === undefined ||
      mockSend.mock.contexts[0] === globalThis,
  ).toBe(true)
  // One getter read during the actual send, one in the independent expected-object construction.
  expect(getter).toHaveBeenCalledTimes(2)
  expect(2 in (mockGradient.mock.calls[0][0].style as unknown[])).toBe(false)
})

it('preserves iOS corrected-text race and 20ms timeout fallback', () => {
  mockIos = true
  mockDraft = 'typo'
  const screen = render(wrap())
  fireEvent.press(screen.getByLabelText('Send message'))
  expect(mockSend).not.toHaveBeenCalled()
  fireEvent.changeText(screen.getByTestId('input'), 'corrected')
  act(() => jest.advanceTimersByTime(60))
  expect(mockSend.mock.calls.map(args => args[0])).toEqual(['corrected'])
  fireEvent.changeText(screen.getByTestId('input'), 'plain')
  fireEvent.press(screen.getByLabelText('Send message'))
  act(() => jest.advanceTimersByTime(19))
  expect(mockSend).toHaveBeenCalledTimes(1)
  act(() => jest.advanceTimersByTime(40))
  expect(mockSend.mock.calls.map(args => args[0])).toEqual([
    'corrected',
    'plain',
  ])
})

it('preserves grapheme limit, submit event gating, actual URL facet classification and embed-only send', () => {
  mockDraft = 'x'.repeat(1001)
  const screen = render(wrap())
  fireEvent.press(screen.getByLabelText('Send message'))
  expect(mockEvents.at(-1)).toEqual([
    'toast',
    'Message is too long (1001/1000)',
    {type: 'error'},
  ])
  expect(mockSend).not.toHaveBeenCalled()
  fireEvent.changeText(screen.getByTestId('input'), '')
  const preventDefault = jest.fn()
  act(() =>
    composer().onRequestSubmit({
      platform: 'web',
      shiftKey: true,
      nativeEvent: {preventDefault},
    }),
  )
  expect(preventDefault).not.toHaveBeenCalled()
  act(() =>
    composer().onFacetCommitted({
      type: 'url',
      value: 'https://example.test/other',
    }),
  )
  expect(mockSetEmbed).not.toHaveBeenCalled()
  const url = 'https://bsky.app/chat/AbC1234'
  act(() => composer().onFacetCommitted({type: 'url', value: url}))
  expect(mockSetEmbed).toHaveBeenLastCalledWith(url)
  mockEmbed = {type: 'invite', code: 'AbC1234'}
  screen.rerender(wrap())
  act(() =>
    composer().onRequestSubmit({
      platform: 'native',
      nativeEvent: {preventDefault},
    }),
  )
  expect(preventDefault).toHaveBeenCalledTimes(1)
  act(() => jest.advanceTimersByTime(16))
  expect(mockSend.mock.calls.at(-1)).toStrictEqual(['', mockEmbed, undefined])
})
