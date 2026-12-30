import {
  createContext,
  type PropsWithChildren,
  useContext as mockUseContext,
} from 'react'
import {
  Modal,
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {EmojiPicker} from '@bsky.app/expo-emoji-picker'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as en} from '#/locale/locales/en/messages'
import {type TriggerChildProps} from '#/components/Menu/types'
import {type chat} from '#/lexicons'
import {EmojiPopup} from './EmojiPopup'
import {EmojiPopup as AndroidEmojiPopup} from './EmojiPopup.android'
import {EmojiReactionPicker} from './EmojiReactionPicker'
import {EmojiReactionPicker as WebEmojiReactionPicker} from './EmojiReactionPicker.web'

const mockEvents: string[] = []
const mockClose = jest.fn(() => mockEvents.push('close'))
const mockPicked = jest.fn((emoji: string) => mockEvents.push(emoji))
const mockPicker = jest.fn(
  (_props: {onEmojiSelected: (emoji: string) => void}) => {},
)
type position = {x: number; y: number; width: number; height: number}
type nativeItem = {
  position: position
  label: string
  disabled: boolean
  onPress: () => void
  children: (hovered: boolean) => React.ReactNode
}
const mockItem = jest.fn((_props: nativeItem) => {})
const mockTheme = {
  scheme: 'light',
  atoms: {
    bg: {backgroundColor: '#fff'},
    bg_contrast_25: {backgroundColor: '#ccc'},
    bg_contrast_50: {backgroundColor: '#bbb'},
    bg_contrast_100: {backgroundColor: '#aaa'},
    border_contrast_low: {borderColor: '#ddd'},
    text_contrast_medium: {color: '#777'},
  },
  palette: {
    negative_100: '#bad',
    primary_500: '#b00',
    primary_200: '#c00',
    contrast_1000: '#000',
  },
}
let mockMeasurement: position | null = {x: 100, y: 120, width: 50, height: 25}
let mockAlign: 'left' | 'right' = 'left'
let mockHover = false
let mockOpen = true
const mockWebControl = {
  id: 'control',
  ref: {current: null},
  get isOpen() {
    return mockOpen
  },
  open: jest.fn(),
  close: mockClose,
}
const mockMenuContext = createContext({control: mockWebControl})
const MockMenuContext = mockMenuContext
const mockTriggerChild: TriggerChildProps = {
  IS_NATIVE: false,
  control: mockWebControl,
  state: {hovered: false, focused: false, pressed: false},
  props: {
    ref: {current: null},
    id: 'trigger',
    type: 'button',
    disabled: false,
    'data-disabled': false,
    'data-state': 'open',
    onKeyDown: undefined,
    onPointerDown: undefined,
    onPress: jest.fn(),
    onFocus: jest.fn(),
    onBlur: jest.fn(),
    onMouseEnter: jest.fn(),
    onMouseLeave: jest.fn(),
    accessibilityLabel: 'picker',
    accessibilityRole: 'button',
  },
}
const mockRoot = jest.fn(
  (_props: {onEmojiSelect: (emoji: {native: string}) => void}) => {},
)
const mockOuter = jest.fn(
  (_props: {
    onCloseAutoFocus: (event: {preventDefault: () => void}) => void
  }) => {},
)
const mockRadixItem = jest.fn(
  (_props: {className: string; onSelect?: () => void}) => {},
)
const mockFullPicker = jest.fn((_props: {keepOpenWhenShiftHeld: boolean}) => {})
jest.mock('#/alf', () => ({
  atoms: {},
  tokens: {space: {xs: 4}},
  platform: ({default: value}: {default: string}) => value,
  useTheme: () => mockTheme,
  flatten: (x: unknown) => x,
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: {did: 'did:plc:self'}}),
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/icons/nano', () => ({
  withNanoGlyph: (icon: unknown) => icon,
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    label,
    onPress,
    children,
  }: PropsWithChildren<{label: string; onPress: () => void}>) => (
    <MockPressable
      accessibilityLabel={label}
      accessibilityHint=""
      onPress={onPress}>
      {children}
    </MockPressable>
  ),
  ButtonIcon: () => null,
}))
jest.mock('react-native-safe-area-context', () => ({SafeAreaView: MockView}))
jest.mock('@bsky.app/expo-emoji-picker', () => ({
  EmojiPicker: (
    props: PropsWithChildren<{onEmojiSelected: (emoji: string) => void}>,
  ) => {
    mockPicker(props)
    return <MockView testID="nativeEmojiPicker">{props.children}</MockView>
  },
}))
jest.mock('#/components/ContextMenu/ContextMenuContext', () => ({
  useContextMenuContext: () => ({
    measurement: mockMeasurement,
    close: mockClose,
  }),
  useContextMenuMenuContext: () => ({align: mockAlign, xOffset: 8}),
}))
jest.mock('#/components/ContextMenu', () => {
  const components = {
    Item: (props: nativeItem) => {
      mockItem(props)
      return (
        <MockPressable
          accessibilityLabel={props.label}
          accessibilityHint=""
          disabled={props.disabled}
          onPress={props.onPress}>
          {props.children(mockHover)}
        </MockPressable>
      )
    },
  }
  return {...components, ItemView$make: components.Item}
})
jest.mock('#/components/EmojiPicker/EmojiPicker', () => ({
  Root: (
    props: PropsWithChildren<{
      onEmojiSelect: (emoji: {native: string}) => void
    }>,
  ) => {
    mockRoot(props)
    return <MockView>{props.children}</MockView>
  },
  Trigger: ({
    label,
    children,
  }: {
    label: string
    children: (props: TriggerChildProps) => React.ReactNode
  }) => (
    <MockView accessibilityLabel={label} accessibilityHint="">
      {children(mockTriggerChild)}
    </MockView>
  ),
  Picker: (props: {keepOpenWhenShiftHeld: boolean}) => {
    mockFullPicker(props)
    return <MockView testID="fullPicker" />
  },
}))
jest.mock('#/components/Menu', () => ({
  useMenuContext: () => mockUseContext(mockMenuContext),
  Outer: (
    props: PropsWithChildren<{
      onCloseAutoFocus: (event: {preventDefault: () => void}) => void
    }>,
  ) => {
    mockOuter(props)
    return <MockView>{props.children}</MockView>
  },
}))
jest.mock('@radix-ui/react-dropdown-menu', () => ({
  Item: (
    props: PropsWithChildren<{
      className: string
      onSelect?: () => void
      asChild?: boolean
    }>,
  ) => {
    mockRadixItem(props)
    return props.asChild ? (
      props.children
    ) : (
      <MockPressable testID={props.className} onPress={props.onSelect}>
        {props.children}
      </MockPressable>
    )
  },
}))
const i18n = setupI18n({locale: 'en', messages: {en}})
const wrap = (element: React.ReactElement) => (
  <MockMenuContext.Provider
    value={{control: {...mockWebControl, isOpen: mockOpen}}}>
    <I18nProvider i18n={i18n}>{element}</I18nProvider>
  </MockMenuContext.Provider>
)
const message: chat.bsky.convo.defs.MessageView = {
  id: 'm',
  rev: 'r',
  text: 'Hi',
  sender: {did: 'did:plc:self'},
  sentAt: '2026-01-01T00:00:00Z',
}
const reacted: chat.bsky.convo.defs.MessageView = {
  ...message,
  reactions: ['❤️', 'a', 'b', 'c', 'd'].map(value => ({
    value,
    sender: {did: 'did:plc:self' as const},
    createdAt: message.sentAt,
  })),
}
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockMeasurement = {x: 100, y: 120, width: 50, height: 25}
  mockAlign = 'left'
  mockHover = false
  mockOpen = true
})
it('keeps the default native export as the exact module component', () => {
  expect(EmojiPopup).toBe(EmojiPicker)
})
it('opens and closes the Android modal, forwarding selection after hiding', async () => {
  const r = await renderAsync(
    wrap(
      <AndroidEmojiPopup onEmojiSelected={mockPicked}>
        <MockText>Open</MockText>
      </AndroidEmojiPopup>,
    ),
  )
  expect(r.UNSAFE_getByType(Modal).props.visible).toBe(false)
  fireEvent.press(r.getByLabelText('Open full emoji list'))
  expect(r.UNSAFE_getByType(Modal).props.visible).toBe(true)
  expect(r.getByText('Add Reaction')).toBeTruthy()
  act(() => mockPicker.mock.calls.at(-1)![0].onEmojiSelected('💙'))
  expect(r.UNSAFE_getByType(Modal).props.visible).toBe(false)
  expect(mockPicked).toHaveBeenCalledWith('💙')
  fireEvent.press(r.getByLabelText('Open full emoji list'))
  fireEvent.press(r.getByLabelText('Close'))
  expect(r.UNSAFE_getByType(Modal).props.visible).toBe(false)
  fireEvent.press(r.getByLabelText('Open full emoji list'))
  fireEvent(r.UNSAFE_getByType(Modal), 'requestClose')
  expect(r.UNSAFE_getByType(Modal).props.visible).toBe(false)
  await r.unmountAsync()
})
it('preserves native reaction limits, measurement and full picker callback order', async () => {
  const r = await renderAsync(
    wrap(<EmojiReactionPicker message={reacted} onEmojiSelect={mockPicked} />),
  )
  expect(
    mockItem.mock.calls.slice(-5).map(([p]) => [p.label, p.disabled]),
  ).toEqual([
    ['React with ❤️', false],
    ['React with 👍', true],
    ['React with 😂', true],
    ['React with 👀', true],
    ['React with 😭', true],
  ])
  expect(mockItem.mock.calls.at(-1)![0].position).toStrictEqual({
    x: 108,
    y: 116,
    width: 0,
    height: 0,
  })
  const root = r.UNSAFE_getAllByType(MockView)[0]
  fireEvent(root, 'layout', {
    nativeEvent: {layout: {width: 40, height: 30, x: 4, y: 5}},
  })
  expect(mockItem.mock.calls.at(-1)![0].position).toStrictEqual({
    x: 108,
    y: 86,
    width: 40,
    height: 30,
  })
  mockAlign = 'right'
  await r.rerenderAsync(
    wrap(<EmojiReactionPicker message={reacted} onEmojiSelect={mockPicked} />),
  )
  expect(mockItem.mock.calls.at(-1)![0].position).toStrictEqual({
    x: 110,
    y: 86,
    width: 40,
    height: 30,
  })
  fireEvent.press(r.getByLabelText('React with ❤️'))
  expect(mockEvents).toEqual(['❤️'])
  act(() => mockPicker.mock.calls.at(-1)![0].onEmojiSelected('🧡'))
  expect(mockEvents).toEqual(['❤️', 'close', '🧡'])
  await r.unmountAsync()
})
it('preserves web render props, selected classes, close order and expansion reset', async () => {
  const trigger = jest.fn((_props: TriggerChildProps) => (
    <MockText>trigger</MockText>
  ))
  const r = await renderAsync(
    wrap(
      <WebEmojiReactionPicker message={reacted} onEmojiSelect={mockPicked}>
        {trigger}
      </WebEmojiReactionPicker>,
    ),
  )
  expect(trigger).toHaveBeenCalledWith(mockTriggerChild)
  expect(mockRadixItem.mock.calls.slice(-6).map(([p]) => p.className)).toEqual([
    'EmojiReactionPicker__Pressable __selected __disabled',
    ...Array(4).fill('EmojiReactionPicker__Pressable __disabled'),
    'EmojiReactionPicker__PickerButton',
  ])
  act(() => mockRadixItem.mock.calls.at(-6)![0].onSelect?.())
  expect(mockEvents).toEqual(['close', '❤️'])
  act(() => mockRoot.mock.calls.at(-1)![0].onEmojiSelect({native: '💛'}))
  expect(mockEvents).toEqual(['close', '❤️', '💛'])
  const button = r.getAllByRole('button').at(-1)!
  fireEvent.press(button)
  expect(r.getByTestId('fullPicker')).toBeTruthy()
  expect(mockFullPicker).toHaveBeenLastCalledWith({
    keepOpenWhenShiftHeld: false,
  })
  mockOpen = false
  await r.rerenderAsync(
    wrap(
      <WebEmojiReactionPicker message={reacted} onEmojiSelect={mockPicked}>
        {trigger}
      </WebEmojiReactionPicker>,
    ),
  )
  expect(r.queryByTestId('fullPicker')).toBeNull()
  const old = Object.getOwnPropertyDescriptor(globalThis, 'document')
  const body = {}
  const preventDefault = jest.fn()
  try {
    Object.defineProperty(globalThis, 'document', {
      configurable: true,
      value: {body, activeElement: body},
    })
    mockOuter.mock.calls.at(-1)![0].onCloseAutoFocus({preventDefault})
    expect(preventDefault).not.toHaveBeenCalled()
    Object.defineProperty(globalThis, 'document', {
      configurable: true,
      value: {body, activeElement: {}},
    })
    mockOuter.mock.calls.at(-1)![0].onCloseAutoFocus({preventDefault})
    expect(preventDefault).toHaveBeenCalledTimes(1)
  } finally {
    if (old) Object.defineProperty(globalThis, 'document', old)
    else Reflect.deleteProperty(globalThis, 'document')
  }
  await r.unmountAsync()
})
it('rejects a missing web render prop with the same JavaScript Error', async () => {
  await expect(
    renderAsync(
      wrap(
        <WebEmojiReactionPicker message={message} onEmojiSelect={mockPicked} />,
      ),
    ),
  ).rejects.toThrow('EmojiReactionPicker requires the children prop on web')
})
