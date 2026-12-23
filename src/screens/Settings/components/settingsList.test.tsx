import {type PropsWithChildren} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync, within} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type Props as IconProps} from '#/components/icons/common'
import * as S from './SettingsList'

const mockAtoms = new Proxy(
  {},
  {
    get: (_target, key) =>
      key === 'pl_xl'
        ? {paddingLeft: 24}
        : key === 'gap_sm'
          ? {gap: 8}
          : {atom: String(key)},
  },
)
const mockTheme = {
  palette: {
    negative_500: 'red',
    primary_500: 'blue',
    white: 'white',
    contrast_500: 'gray',
    contrast_300: 'silver',
  },
  atoms: {
    text: {color: 'black'},
    text_link: {color: 'navy'},
    text_contrast_low: {color: 'gray'},
    bg_contrast_25: {backgroundColor: 'hover'},
    border_contrast_low: {borderColor: 'edge'},
  },
}
let mockArgs = {
  hovered: false,
  pressed: false,
  focused: false,
  interacting: false,
  disabled: false,
}
type Child = React.ReactNode | ((args: typeof mockArgs) => React.ReactNode)
type ButtonProps = {
  children?: Child
  label?: string
  onPress?: (event: unknown) => void
  [key: string]: unknown
}
type TextProps = PropsWithChildren<{
  style?: unknown
  testID?: string
  [key: string]: unknown
}>
const mockLink = jest.fn((_props: ButtonProps) => {})
const mockButton = jest.fn((_props: ButtonProps) => {})
const mockButtonText = jest.fn((_props: TextProps) => {})
const mockIcon = jest.fn((_props: IconProps) => {})
const mockChevron = jest.fn((_props: IconProps) => {})
const mockHitSlop = {top: 10, bottom: 10, left: 10, right: 10}

jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
}))
jest.mock('#/lib/constants', () => ({
  get HITSLOP_10() {
    return mockHitSlop
  },
  UNREAD_NOTIFICATION_CAP: 100,
}))
jest.mock('#/components/Link', () => ({
  Link: (props: ButtonProps) => {
    mockLink(props)
    return (
      <MockView testID="link">
        {typeof props.children === 'function'
          ? props.children(mockArgs)
          : props.children}
      </MockView>
    )
  },
}))
jest.mock('#/components/Button', () => ({
  Button: (props: ButtonProps) => {
    mockButton(props)
    return (
      <MockView testID="button">
        {typeof props.children === 'function'
          ? props.children(mockArgs)
          : props.children}
      </MockView>
    )
  },
  ButtonText: (props: TextProps) => {
    mockButtonText(props)
    return <MockText testID={props.testID}>{props.children}</MockText>
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/icons/SvgIconChevron', () => ({
  ChevronRight_Stroke2_Corner0_Rounded: (props: IconProps) => {
    mockChevron(props)
    return <MockView testID="chevron" />
  },
}))

function Icon(props: IconProps) {
  mockIcon(props)
  return <MockView testID="item-icon" />
}
const i18n = setupI18n({locale: 'en', messages: {en, de}})
const Wrapper = ({children}: PropsWithChildren) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
beforeEach(() => {
  jest.clearAllMocks()
  mockArgs = {
    hovered: false,
    pressed: false,
    focused: false,
    interacting: false,
    disabled: false,
  }
  i18n.activate('en')
})
function hasStyle(style: unknown, key: string, value: unknown): boolean {
  if (Array.isArray(style))
    return style.some(item => hasStyle(item, key, value))
  return (
    !!style && typeof style === 'object' && Reflect.get(style, key) === value
  )
}

test('real portal group moves title and icon to header, preserves destructive override and inset', async () => {
  const screen = await renderAsync(
    <S.Container>
      <S.Group
        destructive
        style={{marginTop: 7}}
        contentContainerStyle={{marginBottom: 9}}>
        <S.ItemIcon icon={Icon} size="xl" />
        <S.ItemText testID="title" style={{fontWeight: 'bold'}}>
          Header title
        </S.ItemText>
        <MockText>body content</MockText>
        <S.Item destructive={false}>
          <S.ItemText testID="normal">Nested normal</S.ItemText>
        </S.Item>
        <S.Divider style={{marginTop: 3}} />
      </S.Group>
    </S.Container>,
    {wrapper: Wrapper},
  )
  const header = screen
    .UNSAFE_getAllByType(MockView)
    .find(node => hasStyle(node.props.style, 'minHeight', 42))
  expect(header).toBeDefined()
  expect(within(header!).getByText('Header title')).toBeTruthy()
  expect(within(header!).getByTestId('item-icon')).toBeTruthy()
  expect(within(header!).getByText('Nested normal')).toBeTruthy()
  expect(within(header!).queryByText('body content')).toBeNull()
  expect(screen.getAllByTestId('item-icon')).toHaveLength(1)
  expect(
    screen
      .UNSAFE_getAllByType(MockView)
      .some(
        node =>
          hasStyle(node.props.style, 'paddingLeft', 56) &&
          hasStyle(node.props.style, 'marginBottom', 9),
      ),
  ).toBe(true)
  expect(mockIcon.mock.calls.at(-1)?.[0]).toMatchObject({
    width: 28,
    style: [{color: 'red'}],
  })
  expect(
    mockButtonText.mock.calls.findLast(([p]) => p.testID === 'title')?.[0]
      .style,
  ).toEqual([
    {atom: 'text_md'},
    {atom: 'font_normal'},
    {atom: 'text_left'},
    {atom: 'flex_1'},
    {color: 'red'},
    {fontWeight: 'bold'},
  ])
  expect(
    mockButtonText.mock.calls.findLast(([p]) => p.testID === 'normal')?.[0]
      .style,
  ).toEqual([
    {atom: 'text_md'},
    {atom: 'font_normal'},
    {atom: 'text_left'},
    {atom: 'flex_1'},
    {color: 'black'},
    undefined,
  ])
  await screen.rerenderAsync(
    <S.Group destructive={false} iconInset={false}>
      <S.ItemText testID="title">New title</S.ItemText>
      <MockText>new body</MockText>
    </S.Group>,
  )
  expect(screen.queryByText('Header title')).toBeNull()
  expect(screen.getAllByText('New title')).toHaveLength(1)
  expect(screen.queryByTestId('item-icon')).toBeNull()
})

test('links and buttons forward open props, call function children with original raw interaction, and consume custom styles', async () => {
  mockArgs = {
    hovered: true,
    pressed: false,
    focused: true,
    interacting: true,
    disabled: false,
  }
  const renderChild = jest.fn((_args: unknown) => (
    <MockText>function child</MockText>
  ))
  const customStyle = {marginTop: 2}
  const hoverStyle = {opacity: 0.4}
  const onPress = jest.fn()
  const screen = await renderAsync(
    <>
      <S.LinkItem
        to="/settings"
        label="settings"
        destructive
        chevronColor="purple"
        contentContainerStyle={customStyle}
        testID="original-link">
        {renderChild}
      </S.LinkItem>
      <S.PressableItem
        label="press"
        onPress={onPress}
        hoverStyle={hoverStyle}
        contentContainerStyle={customStyle}
        testID="original-button">
        <S.ItemText>node child</S.ItemText>
      </S.PressableItem>
    </>,
    {wrapper: Wrapper},
  )
  expect(screen.getByText('function child')).toBeTruthy()
  expect(screen.getByText('node child')).toBeTruthy()
  expect(renderChild.mock.calls.at(-1)?.[0]).toBe(mockArgs)
  const link = mockLink.mock.calls.at(-1)?.[0]
  expect(link).toMatchObject({
    to: '/settings',
    label: 'settings',
    testID: 'original-link',
  })
  expect(Object.hasOwn(link ?? {}, 'destructive')).toBe(false)
  expect(Object.hasOwn(link ?? {}, 'contentContainerStyle')).toBe(false)
  expect(Object.hasOwn(link ?? {}, 'chevronColor')).toBe(false)
  const button = mockButton.mock.calls.at(-1)?.[0]
  expect(button).toMatchObject({label: 'press', testID: 'original-button'})
  expect(button?.onPress).toBe(onPress)
  expect(Object.hasOwn(button ?? {}, 'hoverStyle')).toBe(false)
  expect(Object.hasOwn(button ?? {}, 'contentContainerStyle')).toBe(false)
  expect(mockChevron.mock.calls.at(-1)?.[0]).toMatchObject({
    width: 18,
    style: [{color: 'purple'}],
  })
  expect(
    screen
      .UNSAFE_getAllByType(MockView)
      .some(
        node =>
          hasStyle(node.props.style, 'backgroundColor', 'hover') &&
          hasStyle(node.props.style, 'marginTop', 2) &&
          hasStyle(node.props.style, 'opacity', 0.4),
      ),
  ).toBe(true)
  await screen.rerenderAsync(
    <S.PressableItem label="press" onPress={onPress}>
      {renderChild}
    </S.PressableItem>,
  )
  expect(renderChild.mock.calls.at(-1)?.[0]).toBe(mockArgs)
  expect(screen.queryByTestId('chevron')).toBeNull()
})

test('badge number cutoff, stable localization, plain text and original event forwarding', async () => {
  const onPress = jest.fn()
  const screen = await renderAsync(
    <>
      <S.BadgeCount count={0} />
      <S.BadgeCount count={12} />
      <S.BadgeCount count={100} />
      <S.BadgeText>setting</S.BadgeText>
      <S.BadgeButton label="change" onPress={onPress} />
    </>,
    {wrapper: Wrapper},
  )
  expect(screen.queryByText('0')).toBeNull()
  expect(screen.getByText('12')).toBeTruthy()
  expect(screen.getByText('99+')).toBeTruthy()
  expect(screen.getByText('setting')).toBeTruthy()
  expect(screen.getByText('change')).toBeTruthy()
  const button = mockButton.mock.calls.at(-1)?.[0]
  expect(button?.hitSlop).toBe(mockHitSlop)
  const event = {nativeEvent: {target: 10}}
  button?.onPress?.(event)
  expect(onPress).toHaveBeenLastCalledWith(event)
  expect(mockButtonText.mock.calls.at(-1)?.[0].style).toEqual([
    {atom: 'text_md'},
    {atom: 'font_normal'},
    {atom: 'text_right'},
    {color: 'navy'},
  ])
  mockArgs = {
    hovered: true,
    pressed: true,
    focused: true,
    interacting: true,
    disabled: false,
  }
  await screen.rerenderAsync(
    <>
      <S.BadgeCount count={99} />
      <S.BadgeCount count={1234} />
      <S.BadgeButton label="change" onPress={onPress} />
    </>,
  )
  expect(screen.getByText('99')).toBeTruthy()
  expect(screen.getByText('99+')).toBeTruthy()
  expect(mockButtonText.mock.calls.at(-1)?.[0].style).toEqual([
    {atom: 'text_md'},
    {atom: 'font_normal'},
    {atom: 'text_right'},
    {color: 'silver'},
  ])
  act(() => {
    i18n.activate('de')
  })
  expect(screen.getByText('99+')).toBeTruthy()
})

test('open node children and all supported icon widths retain their exact representations', async () => {
  const sizes = [
    '2xs',
    'xs',
    'sm',
    'md',
    'lg',
    'xl',
    '2xl',
    '3xl',
    '4xl',
  ] as const
  const screen = await renderAsync(
    <>
      <S.PressableItem label="nodes">
        {[
          false,
          null,
          undefined,
          <MockText key="array">array child</MockText>,
          <MockText key="number">{17}</MockText>,
        ]}
      </S.PressableItem>
      {sizes.map(size => (
        <S.ItemIcon key={size} icon={Icon} size={size} color="" />
      ))}
    </>,
    {wrapper: Wrapper},
  )
  expect(screen.getByText('array child')).toBeTruthy()
  expect(screen.getByText('17')).toBeTruthy()
  expect(
    mockIcon.mock.calls.map(([props]) => [props.width, props.style]),
  ).toEqual(
    [8, 12, 16, 18, 24, 28, 32, 40, 48].map(width => [width, [{color: ''}]]),
  )
})
