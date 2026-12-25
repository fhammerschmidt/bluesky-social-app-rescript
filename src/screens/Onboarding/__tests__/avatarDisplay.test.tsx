import {type PropsWithChildren, type ReactElement, useState} from 'react'
import {
  Pressable as MockPressable,
  type StyleProp,
  StyleSheet,
  Text as MockText,
  View as MockView,
  View,
  type ViewStyle,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEventAsync, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type Avatar} from '../StepProfile'
import {AvatarCircle} from '../StepProfile/AvatarCircle'
import {AvatarCreatorCircle} from '../StepProfile/AvatarCreatorCircle'
import {AvatarCreatorItems} from '../StepProfile/AvatarCreatorItems'
import {
  avatarColors,
  emojiItems,
  emojiNames,
} from '../StepProfile/OnboardingAvatarTypes'

type ButtonProps = {
  label: string
  onPress: () => unknown
  children:
    | React.ReactNode
    | ((ctx: {hovered: boolean; pressed: boolean}) => React.ReactNode)
  color?: string
}
const flatten = (style: unknown) =>
  StyleSheet.flatten(style as StyleProp<ViewStyle>)
const mockButton = jest.fn((_props: ButtonProps) => {})
const mockImage = jest.fn((_props: Record<string, unknown>) => {})
const mockIcon = jest.fn((_props: Record<string, unknown>) => {})
const mockAtoms = new Proxy({}, {get: (_t, key) => ({atom: String(key)})})
const mockTheme = {
  atoms: {
    border_contrast_low: {borderColor: 'grey'},
    border_contrast_high: {borderColor: 'black'},
    bg_contrast_25: {backgroundColor: 'gray'},
    text_contrast_medium: {color: 'silver'},
  },
  palette: {contrast_200: '#aaa', white: '#fff', primary_500: '#0085ff'},
}
let mockAvatar: Avatar
let mockHovered = false
let mockPressed = false
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  tokens: {gradients: {}},
  useTheme: () => mockTheme,
}))
jest.mock('#/screens/Onboarding/StepProfile/onboardingAvatarUi', () => ({
  ...jest.requireActual('#/screens/Onboarding/StepProfile/onboardingAvatarUi'),
  useAvatar: () => ({avatar: mockAvatar}),
}))
jest.mock('#/components/Button', () => ({
  Button: (props: ButtonProps) => {
    mockButton(props)
    return (
      <MockPressable
        accessibilityRole="button"
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}>
        {typeof props.children === 'function'
          ? props.children({hovered: mockHovered, pressed: mockPressed})
          : props.children}
      </MockPressable>
    )
  },
  ButtonIcon: ({icon}: {icon: unknown}) => {
    mockIcon({icon})
    return null
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('expo-image', () => ({
  Image: (props: Record<string, unknown>) => {
    mockImage(props)
    return <MockView testID="image" />
  },
}))
jest.mock('#/components/icons/nano', () => ({
  withNanoGlyph: (Icon: unknown) => Icon,
}))
jest.mock('react-native-svg', () => {
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    __esModule: true,
    default: View,
    Path: () => null,
    Circle: () => null,
    Rect: () => null,
  }
})
const i18n = setupI18n({locale: 'en', messages: {en, de}})
const Wrapper = ({children}: PropsWithChildren) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
const avatar: Avatar = {
  placeholder: emojiItems.arc,
  backgroundColor: avatarColors[0],
  useCreatedAvatar: true,
}
beforeEach(() => {
  mockAvatar = avatar
  mockHovered = false
  mockPressed = false
  jest.clearAllMocks()
  i18n.activate('en')
})

test('creator circle uses default and explicit sizing with actual selected SVG and background', async () => {
  const screen = await renderAsync(<AvatarCreatorCircle avatar={avatar} />, {
    wrapper: Wrapper,
  })
  const container = screen
    .UNSAFE_getAllByType(View)
    .find(
      node =>
        flatten(node.props.style)?.backgroundColor === avatar.backgroundColor,
    )
  expect(flatten(container?.props.style)).toMatchObject({
    width: 125,
    height: 125,
    borderColor: 'black',
  })
  await screen.rerenderAsync(
    <AvatarCreatorCircle
      avatar={{...avatar, backgroundColor: avatarColors[1]}}
      size={200}
    />,
  )
  const updated = screen
    .UNSAFE_getAllByType(View)
    .find(
      node => flatten(node.props.style)?.backgroundColor === avatarColors[1],
    )
  expect(flatten(updated?.props.style)).toMatchObject({
    width: 200,
    height: 200,
    borderColor: 'black',
  })
})

test('avatar circle selects created, library image, or placeholder and forwards callback identity', async () => {
  const openLibrary = jest.fn()
  const openCreator = jest.fn()
  const screen = await renderAsync(
    <AvatarCircle openLibrary={openLibrary} openCreator={openCreator} />,
    {wrapper: Wrapper},
  )
  expect(mockImage).not.toHaveBeenCalled()
  expect(mockButton.mock.calls.at(-1)?.[0].onPress).toBe(openCreator)
  await fireEventAsync.press(screen.getByLabelText('Select an avatar'))
  expect(openCreator).toHaveBeenCalledTimes(1)
  mockAvatar = {
    ...avatar,
    useCreatedAvatar: false,
    image: {
      path: '/photo.jpg',
      mime: 'image/jpeg',
      size: 10,
      width: 20,
      height: 20,
    },
  }
  await screen.rerenderAsync(
    <AvatarCircle openLibrary={openLibrary} openCreator={openCreator} />,
  )
  expect(mockImage.mock.calls.at(-1)?.[0]).toMatchObject({
    source: '/photo.jpg',
    accessibilityIgnoresInvertColors: true,
    transition: {duration: 300, effect: 'cross-dissolve'},
  })
  expect(flatten(mockImage.mock.calls.at(-1)?.[0].style)).toMatchObject({
    height: 200,
    width: 200,
    backgroundColor: 'gray',
    borderColor: 'grey',
  })
  expect(mockButton.mock.calls.at(-1)?.[0].onPress).toBe(openLibrary)
  await fireEventAsync.press(screen.getByLabelText('Select an avatar'))
  expect(openLibrary).toHaveBeenCalledTimes(1)
  mockImage.mockClear()
  mockAvatar = {...avatar, useCreatedAvatar: false}
  await screen.rerenderAsync(
    <AvatarCircle openLibrary={openLibrary} openCreator={openCreator} />,
  )
  expect(mockImage).not.toHaveBeenCalled()
  expect(mockButton.mock.calls.at(-1)?.[0].onPress).toBe(openLibrary)
  act(() => {
    i18n.activate('de')
  })
  expect(screen.getByLabelText('Ein Profilbild auswählen')).toBeTruthy()
})

test('emoji picker retains ordering, exact false child, selected color border and updater identity', async () => {
  const marker = Symbol('avatar')
  const original = {...avatar, [marker]: 42}
  let value: Avatar = original
  const Host = () => {
    const [current, setAvatar] = useState<Avatar>(original)
    value = current
    return (
      <AvatarCreatorItems
        type="emojis"
        avatar={current}
        setAvatar={setAvatar}
      />
    )
  }
  const screen = await renderAsync(<Host />, {wrapper: Wrapper})
  expect(mockButton.mock.calls.map(([p]) => p.label)).toEqual(
    emojiNames.map(name => `Select the ${name} emoji as your avatar`),
  )
  expect(mockIcon.mock.calls.map(([p]) => p.icon)).toEqual(
    emojiNames.map(name => emojiItems[name].component),
  )
  const unselected = mockButton.mock.calls[0]?.[0].children as React.ReactNode[]
  expect(unselected[1]).toBe(false)
  expect(screen.getByText('Select an emoji')).toBeTruthy()
  await fireEventAsync.press(
    screen.getByLabelText('Select the heartEyes emoji as your avatar'),
  )
  expect(value.placeholder).toBe(emojiItems.heartEyes)
  expect(value.backgroundColor).toBe(original.backgroundColor)
  expect(Object.getOwnPropertyDescriptor(value, marker)?.value).toBe(42)
  expect(original.placeholder).toBe(emojiItems.arc)
  act(() => {
    i18n.activate('de')
  })
  expect(screen.getByText('Ein Emoji auswählen')).toBeTruthy()
  expect(
    screen.getByLabelText('Das Emoji heartEyes als dein Profilbild auswählen'),
  ).toBeTruthy()
})

test('color picker render prop preserves selected border, hover opacity, fragment and immutable updater', async () => {
  let value = avatar
  const Host = () => {
    const [current, setAvatar] = useState(avatar)
    value = current
    return (
      <AvatarCreatorItems
        type="colors"
        avatar={current}
        setAvatar={setAvatar}
      />
    )
  }
  const screen = await renderAsync(<Host />, {wrapper: Wrapper})
  expect(
    screen.getAllByLabelText('Choose this color as your avatar'),
  ).toHaveLength(6)
  expect(screen.getByText('Select a color')).toBeTruthy()
  const renderColor = mockButton.mock.calls[1]?.[0].children as (ctx: {
    hovered: boolean
    pressed: boolean
  }) => ReactElement<{children: React.ReactNode[]}>
  const fragment = renderColor({hovered: true, pressed: false})
  expect(fragment.type).toBe(Symbol.for('react.fragment'))
  expect(fragment.props.children[1]).toBe(false)
  const swatch = fragment.props.children[0] as ReactElement<{style: unknown}>
  expect(flatten(swatch.props.style)).toMatchObject({
    opacity: 0.8,
    backgroundColor: avatarColors[1],
  })
  await fireEventAsync.press(
    screen.getAllByLabelText('Choose this color as your avatar')[1],
  )
  expect(value.backgroundColor).toBe(avatarColors[1])
  expect(value.placeholder).toBe(avatar.placeholder)
  act(() => {
    i18n.activate('de')
  })
  expect(screen.getByText('Wähle eine Farbe')).toBeTruthy()
  expect(
    screen.getAllByLabelText('Diese Farbe als dein Profilbild verwenden'),
  ).toHaveLength(6)
})
