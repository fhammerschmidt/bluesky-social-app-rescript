import {type PropsWithChildren} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {formatDateTime} from '#/lib/strings/time'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type app, type chat} from '#/lexicons'
import {ActionsWrapper} from './ActionsWrapper'
import {ActionsWrapper as WebActionsWrapper} from './ActionsWrapper.web'
import {MessageContextMenu} from './MessageContextMenu'

const mockEvents: unknown[] = []
const mockReply = jest.fn((_message: unknown) => {})
const mockDelete = jest.fn((_message: unknown) => {})
const mockReport = jest.fn((_message: unknown, _sender: unknown) => {})
const mockTranslate = jest.fn((_text: string, _language: string) =>
  Promise.resolve(),
)
const mockClipboard = jest.fn((_text: string) => Promise.resolve(true))
const mockMetric = jest.fn()
const mockToast = jest.fn((...args: unknown[]) => {
  mockEvents.push(['toast', ...args])
})
const mockOpen = jest.fn()
const mockRawPress = jest.fn()
const mockSymbol = Symbol('radix')
const mockRawGetter = jest.fn(() => 42)
const mockControl = {
  get isOpen() {
    return mockMenuOpen
  },
  open: mockOpen,
  close: jest.fn(),
  id: 'menu',
  ref: {current: null},
}
const mockMenuProps = {
  testID: 'rawMenu',
  id: 'native-menu',
  'data-state': 'closed',
  onPress: mockRawPress,
  style: 'discarded',
  get customProp() {
    return mockRawGetter()
  },
  [mockSymbol]: 'marker',
}
const mockEmojiProps = {
  testID: 'rawEmoji',
  onPress: mockRawPress,
  'data-state': 'closed',
}
let mockNative = true
let mockMenuOpen = false
let mockHovered = false
let mockPressed = false
let mockGroupDisabled = false
let mockAccount: {did: string} | undefined = {did: 'did:plc:self'}
let mockStatus = 'ready'
let mockReactionPromise: () => Promise<unknown> = () => Promise.resolve()
const mockAdd = jest.fn(function (this: unknown, id: string, emoji: string) {
  mockEvents.push(['add', id, emoji, this])
  return mockReactionPromise()
})
const mockRemove = jest.fn(function (this: unknown, id: string, emoji: string) {
  mockEvents.push(['remove', id, emoji, this])
  return mockReactionPromise()
})
const mockConvo = {
  get status() {
    return mockStatus
  },
  convo: {kind: 'direct', primaryMember: undefined},
  addReaction: mockAdd,
  removeReaction: mockRemove,
}
const mockAnalytics = {
  features: {
    GroupChatsDisable: 'group-disable',
    enabled: () => mockGroupDisabled,
  },
  metric: (...args: unknown[]) => mockMetric(...args),
}
const mockTheme = {
  atoms: {
    bg_contrast_25: {backgroundColor: '#aaa'},
    text_contrast_medium: {color: '#777'},
  },
}
const mockPan = {id: 'pan'}
type triggerChild = {
  IS_NATIVE: boolean
  control: typeof mockControl
  state: {hovered: boolean; pressed: boolean; focused: boolean}
  props: Record<PropertyKey, unknown>
}
const mockTriggerChild = (
  props: Record<PropertyKey, unknown>,
): triggerChild => ({
  IS_NATIVE: mockNative,
  control: mockControl,
  state: {hovered: mockHovered, pressed: mockPressed, focused: false},
  props,
})
type triggerProps = {
  label: string
  contentLabel: string
  swipeGesture?: unknown
  children: (trigger: triggerChild) => React.ReactNode
}
const mockTrigger = jest.fn((_props: triggerProps) => {})
const mockSwipe = jest.fn(
  (_props: {isFromSelf: boolean; onReply: () => void}) => {},
)
const mockAux = jest.fn((_props: {align: string; style: unknown}) => {})
const mockOuter = jest.fn(
  (_props: {
    label: string
    align: string
    onCloseAutoFocus: (event: {preventDefault: () => void}) => void
  }) => {},
)
const mockEmoji = jest.fn(
  (_props: {
    onEmojiSelect: (emoji: string) => void
    children?: (trigger: triggerChild) => React.ReactNode
  }) => {},
)
jest.mock('#/alf', () => ({
  atoms: {},
  platform: ({default: value}: {default: string}) => value,
  useTheme: () => mockTheme,
}))
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
  IS_INTERNAL: false,
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
}))
jest.mock('#/state/messages/convo/convoProvider', () => ({
  useConvoActive: () => mockConvo,
}))
jest.mock('#/state/cache/profileShadow', () => ({
  useMaybeProfileShadow: (x: unknown) => x,
}))
jest.mock('#/state/preferences/PreferenceProviders', () => ({
  useLanguagePrefs: () => ({primaryLanguage: 'de'}),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/components/dms/MessageOverlays', () => ({
  useMessageDialogs: () => ({
    openDeleteMessage: mockDelete,
    openReportMessage: mockReport,
  }),
}))
jest.mock('#/components/dms/MessageReplies', () => ({
  useMessageReplies: () => ({setReply: mockReply}),
}))
jest.mock('#/lib/hooks/useGoogleTranslate', () => ({
  useGoogleTranslate: () => mockTranslate,
}))
jest.mock('expo-clipboard', () => ({
  setStringAsync: (text: string) => mockClipboard(text),
}))
jest.mock('expo-localization', () => ({
  getCalendars: () => [{uses24hourClock: true}],
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockToast(...args),
}))
jest.mock('#/logger', () => ({logger: {warn: () => {}}}))
jest.mock('#/components/icons/nano', () => ({
  withNanoGlyph: (icon: unknown) => icon,
}))
jest.mock('#/components/dms/SwipeToReply', () => ({
  SwipeToReply: (props: {
    isFromSelf: boolean
    onReply: () => void
    children: (g: typeof mockPan) => React.ReactNode
  }) => {
    mockSwipe(props)
    return <MockView>{props.children(mockPan)}</MockView>
  },
}))
jest.mock('#/components/ContextMenu', () => {
  const components = {
    Root: MockView,
    AuxiliaryView: (
      props: PropsWithChildren<{align: string; style: unknown}>,
    ) => {
      mockAux(props)
      return <MockView>{props.children}</MockView>
    },
    Trigger: (props: triggerProps) => {
      mockTrigger(props)
      return (
        <MockView>{props.children(mockTriggerChild(mockMenuProps))}</MockView>
      )
    },
    Outer: (
      props: PropsWithChildren<{
        label: string
        align: string
        onCloseAutoFocus: (event: {preventDefault: () => void}) => void
      }>,
    ) => {
      mockOuter(props)
      return <MockView>{props.children}</MockView>
    },
    Item: ({
      testID,
      label,
      onPress,
      children,
    }: PropsWithChildren<{
      testID: string
      label: string
      onPress: () => void
    }>) => (
      <MockPressable
        testID={testID}
        accessibilityLabel={label}
        accessibilityHint=""
        onPress={onPress}>
        {children}
      </MockPressable>
    ),
    ItemIcon: () => null,
    ItemText: MockText,
  }
  return {
    ...components,
    RootView$make: components.Root,
    Auxiliary$make: components.AuxiliaryView,
    TriggerView$make: components.Trigger,
    OuterView$make: components.Outer,
    ItemView$make: components.Item,
    ItemIconView$make: components.ItemIcon,
    ItemTextView$make: components.ItemText,
  }
})
jest.mock('./EmojiReactionPicker', () => ({
  EmojiReactionPicker: (props: {
    onEmojiSelect: (emoji: string) => void
    children?: (trigger: triggerChild) => React.ReactNode
  }) => {
    mockEmoji(props)
    return (
      <MockView>{props.children?.(mockTriggerChild(mockEmojiProps))}</MockView>
    )
  },
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
// Resolve the already-extracted messages without adding test-only source origins.
const expectedTranslation = i18n._.bind(i18n)
const wrap = (element: React.ReactElement) => (
  <I18nProvider i18n={i18n}>{element}</I18nProvider>
)
const sender: app.bsky.actor.defs.ProfileViewBasic = {
  did: 'did:plc:other',
  handle: 'other.test',
}
const message: chat.bsky.convo.defs.MessageView = {
  id: 'm',
  rev: 'r',
  text: 'Hi',
  sender: {did: 'did:plc:other'},
  sentAt: '2026-01-01T12:00:00Z',
}
const self = {...message, sender: {did: 'did:plc:self' as const}}
const reacted: chat.bsky.convo.defs.MessageView = {
  ...message,
  reactions: ['❤️', 'a', 'b', 'c', 'd'].map(value => ({
    value,
    sender: {did: 'did:plc:self' as const},
    createdAt: message.sentAt,
  })),
}
const noop = () => <MockText>content</MockText>
beforeEach(() => {
  i18n.activate('en')
  jest.clearAllMocks()
  mockEvents.length = 0
  mockNative = true
  mockMenuOpen = false
  mockHovered = false
  mockPressed = false
  mockGroupDisabled = false
  mockAccount = {did: 'did:plc:self'}
  mockStatus = 'ready'
  mockReactionPromise = () => Promise.resolve()
})
it('retains the native swipe render prop, full accessibility control and raw message references', async () => {
  const r = await renderAsync(
    wrap(
      <ActionsWrapper
        message={message}
        senderProfile={sender}
        moderationOpts={undefined}
        isFromSelf={false}>
        <MockText>message bubble</MockText>
      </ActionsWrapper>,
    ),
  )
  expect(r.getByText('message bubble')).toBeTruthy()
  expect(mockTrigger.mock.calls.at(-1)![0]).toMatchObject({
    swipeGesture: mockPan,
    contentLabel: 'Message from @other.test: Hi',
  })
  expect(mockTrigger.mock.calls.at(-1)![0].swipeGesture).toBe(mockPan)
  act(() => mockSwipe.mock.calls.at(-1)![0].onReply())
  expect(mockReply.mock.calls.at(-1)![0]).toBe(message)
  const accessibleView = r
    .UNSAFE_getAllByType(MockView)
    .find(
      n => (n.props as {accessibilityActions?: unknown[]}).accessibilityActions,
    )!
  fireEvent(accessibleView, 'accessibilityAction', {
    nativeEvent: {actionName: 'activate'},
  })
  expect(mockOpen).toHaveBeenCalledWith('full')
  await r.unmountAsync()
})
it('keeps message menu labels, exact copy/translation/analytics and reply/report/delete arguments', async () => {
  const r = await renderAsync(
    wrap(
      <MessageContextMenu
        message={message}
        senderProfile={sender}
        moderationOpts={undefined}>
        {noop}
      </MessageContextMenu>,
    ),
  )
  expect(mockTrigger.mock.calls.at(-1)![0].contentLabel).toBe(
    'Message from @other.test: Hi',
  )
  expect(mockOuter.mock.calls.at(-1)![0]).toMatchObject({
    label: expect.stringMatching(/^Sent at /),
    align: 'left',
  })
  expect(mockAux).toHaveBeenCalledTimes(1)
  fireEvent.press(r.getByTestId('messageDropdownCopyBtn'))
  expect(mockClipboard).toHaveBeenCalledWith('Hi')
  expect(mockToast).toHaveBeenLastCalledWith('Copied to clipboard', {
    type: 'success',
  })
  fireEvent.press(r.getByTestId('messageDropdownTranslateBtn'))
  expect(mockTranslate).toHaveBeenCalledWith('Hi', 'de')
  expect(mockMetric).toHaveBeenCalledWith('translate', {
    os: 'ios',
    possibleSourceLanguages: [],
    expectedTargetLanguage: 'de',
    textLength: 2,
    googleTranslate: true,
  })
  fireEvent.press(r.getByTestId('messageDropdownReplyBtn'))
  expect(mockReply.mock.calls.at(-1)![0]).toBe(message)
  fireEvent.press(r.getByTestId('messageDropdownReportBtn'))
  expect(mockReport.mock.calls.at(-1)![0]).toBe(message)
  expect(mockReport.mock.calls.at(-1)![1]).toBe(sender)
  fireEvent.press(r.getByTestId('messageDropdownDeleteBtn'))
  expect(mockDelete.mock.calls.at(-1)![0]).toBe(message)
  await r.rerenderAsync(
    wrap(
      <MessageContextMenu
        message={{...self, text: ''}}
        moderationOpts={undefined}>
        {noop}
      </MessageContextMenu>,
    ),
  )
  expect(r.queryByTestId('messageDropdownReportBtn')).toBeNull()
  expect(r.queryByTestId('messageDropdownCopyBtn')).toBeNull()
  expect(r.queryByTestId('messageDropdownTranslateBtn')).toBeNull()
  expect(mockTrigger.mock.calls.at(-1)![0].contentLabel).toBe(
    'Message from @unknown: ',
  )
  await r.unmountAsync()
})
it('preserves raw Promise rejection reason, receiver, microtask order and synchronous throw in native menu', async () => {
  const r = await renderAsync(
    wrap(
      <MessageContextMenu message={reacted} moderationOpts={undefined}>
        {noop}
      </MessageContextMenu>,
    ),
  )
  const select = mockEmoji.mock.calls.at(-1)![0].onEmojiSelect
  const reason = {marker: Symbol('rejection')}
  let observed: unknown
  mockReactionPromise = () => {
    // The dependency can reject with arbitrary JavaScript values.
    // oxlint-disable-next-line typescript/prefer-promise-reject-errors
    const p = Promise.reject<unknown>(reason)
    const originalCatch = p.catch.bind(p)
    p.catch = handler =>
      handler == null
        ? originalCatch(handler)
        : originalCatch((e: unknown) => {
            observed = e
            return handler(e)
          })
    return p
  }
  expect(select('❤️')).toBeUndefined()
  expect(mockEvents).toEqual([['remove', 'm', '❤️', mockConvo]])
  await act(async () => {
    await Promise.resolve()
  })
  expect(observed).toBe(reason)
  expect(Object.keys(reason)).toEqual(['marker'])
  expect(mockEvents.at(-1)).toEqual([
    'toast',
    'Failed to remove emoji reaction',
  ])
  mockEvents.length = 0
  select('🧡')
  expect(mockEvents).toEqual([
    ['toast', 'You cannot add more than 5 emoji reactions', {type: 'info'}],
  ])
  mockReactionPromise = () => {
    // The dependency can throw the same arbitrary value synchronously.
    // oxlint-disable-next-line typescript/only-throw-error
    throw reason
  }
  let threw: unknown
  try {
    select('❤️')
  } catch (e) {
    threw = e
  }
  expect(threw).toBe(reason)
  await r.unmountAsync()
})
it('keeps web hover/focus controls, open Radix props, and reaction rejection behavior', async () => {
  mockNative = false
  const r = await renderAsync(
    wrap(
      <WebActionsWrapper
        message={message}
        senderProfile={sender}
        moderationOpts={undefined}
        isFromSelf={false}>
        <MockText>message bubble</MockText>
      </WebActionsWrapper>,
    ),
  )
  const getMenu = () => r.getByTestId('rawMenu', {includeHiddenElements: true})
  const getEmoji = () =>
    r.getByTestId('rawEmoji', {includeHiddenElements: true})
  const opacity = () =>
    (getMenu().props as {style: Array<{opacity?: number}>}).style[0].opacity
  const raw = getMenu().props as Record<PropertyKey, unknown>
  expect(raw.id).toBe(mockMenuProps.id)
  expect(raw['data-state']).toBe('closed')
  let forwarded = getMenu().parent
  while (
    forwarded &&
    (forwarded.props as {onPress?: unknown}).onPress !== mockRawPress
  )
    forwarded = forwarded.parent
  expect(forwarded).not.toBeNull()
  expect((forwarded?.props as Record<PropertyKey, unknown>)[mockSymbol]).toBe(
    'marker',
  )
  fireEvent.press(getMenu())
  expect(mockRawPress).toHaveBeenCalledTimes(1)
  expect(raw.customProp).toBe(42)
  expect(opacity()).toBe(0)
  expect(getEmoji()).toBeTruthy()
  const outer = r.UNSAFE_getAllByType(MockView)[0]
  fireEvent(outer, 'focus', {nativeEvent: {relatedTarget: null}})
  expect(opacity()).toBe(0)
  fireEvent(outer, 'mouseEnter')
  expect(opacity()).toBe(1)
  fireEvent(outer, 'mouseLeave')
  expect(opacity()).toBe(0)
  fireEvent(outer, 'focus', {nativeEvent: {relatedTarget: {}}})
  expect(opacity()).toBe(1)
  fireEvent(outer, 'blur')
  expect(opacity()).toBe(0)
  const reason = {marker: 'raw'}
  // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- test a raw JavaScript rejection
  mockReactionPromise = () => Promise.reject(reason)
  const select = mockEmoji.mock.calls.at(-1)![0].onEmojiSelect
  expect(select('👍')).toBeUndefined()
  expect(mockEvents).toEqual([['add', 'm', '👍', mockConvo]])
  await act(async () => {
    await Promise.resolve()
  })
  expect(mockEvents.at(-1)).toEqual([
    'toast',
    'Failed to add emoji reaction',
    {type: 'error'},
  ])
  await r.unmountAsync()
})

it('retains the translated complex placeholders and plural in German', async () => {
  i18n.activate('de')
  const r = await renderAsync(
    wrap(
      <MessageContextMenu
        message={reacted}
        senderProfile={sender}
        moderationOpts={undefined}>
        {noop}
      </MessageContextMenu>,
    ),
  )
  expect(mockTrigger.mock.calls.at(-1)![0].contentLabel).toBe(
    expectedTranslation({
      id: 'zCVGdX',
      values: {0: sender.handle, 1: reacted.text},
    }),
  )
  expect(mockOuter.mock.calls.at(-1)![0].label).toBe(
    expectedTranslation({
      id: 'YHnFDW',
      values: {
        0: formatDateTime(i18n, new Date(reacted.sentAt), {timeStyle: 'short'}),
      },
    }),
  )
  mockEmoji.mock.calls.at(-1)![0].onEmojiSelect('🧡')
  expect(mockToast).toHaveBeenLastCalledWith(
    expectedTranslation({id: 'tkQGpq', values: {EMOJI_REACTION_LIMIT: 5}}),
    {type: 'info'},
  )
  await r.unmountAsync()
})
