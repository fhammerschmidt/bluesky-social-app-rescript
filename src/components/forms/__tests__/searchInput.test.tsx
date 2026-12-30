import {type PropsWithChildren} from 'react'
import {Pressable as MockPressable, Text as MockText} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {emitFocusSearch} from '#/state/events'
import {SearchInput} from '../SearchInput'

let mockNative = true
const mockInput = jest.fn((_props: Record<string, unknown>) => {})
const mockButton = jest.fn((_props: Record<string, unknown>) => {})
const mockIcon = jest.fn((_props: Record<string, unknown>) => {})
const mockFocus = jest.fn()
const mockTarget = {focus: mockFocus}

jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({mockAtom: String(key)})}),
  useTheme: () => ({scheme: 'dark'}),
}))
jest.mock('#/components/forms/TextField', () => {
  const Input = (props: Record<string, unknown>) => {
    mockInput(props)
    return null
  }
  const Root = ({children}: PropsWithChildren) => children
  const Icon = (props: Record<string, unknown>) => {
    mockIcon(props)
    return null
  }
  return {
    Root,
    RootComponent$make: Root,
    Icon,
    IconComponent$make: Icon,
    Input,
    InputView$make: Input,
  }
})
jest.mock('#/components/Button', () => ({
  Button: (
    props: PropsWithChildren<{
      label: string
      onPress: () => void
      testID: string
    }> &
      Record<string, unknown>,
  ) => {
    mockButton(props)
    return (
      <MockPressable
        accessibilityRole="button"
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}
        testID={props.testID}>
        {props.children}
      </MockPressable>
    )
  },
  ButtonIcon: () => <MockText>clear icon</MockText>,
}))
jest.mock('#/components/icons/SvgIconMagnifyingGlass', () => ({
  MagnifyingGlass_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconTimes', () => ({
  TimesLarge_Stroke2_Corner0_Rounded: () => null,
}))

function provider(locale: 'en' | 'de') {
  const i18n = setupI18n({locale, messages: {en, de}})
  return ({children}: PropsWithChildren) => (
    <I18nProvider i18n={i18n}>{children}</I18nProvider>
  )
}
function lastInput() {
  return mockInput.mock.lastCall![0]
}
beforeEach(() => {
  jest.clearAllMocks()
  mockNative = true
})

describe('search input', () => {
  it('keeps native defaults, caller overrides, clear callback and genuine hotkey subscription/ref cleanup', async () => {
    const cleanup = jest.fn()
    const ref = jest.fn(() => cleanup)
    const onClearText = jest.fn(),
      onChangeText = jest.fn()
    const screen = await renderAsync(
      <SearchInput
        value="cats"
        label=""
        hotkey
        ref={ref}
        onClearText={onClearText}
        onChangeText={onChangeText}
      />,
      {wrapper: provider('en')},
    )
    expect(lastInput()).toMatchObject({
      label: 'Search',
      value: 'cats',
      placeholder: 'Search',
      returnKeyType: 'search',
      keyboardAppearance: 'dark',
      selectTextOnFocus: true,
      autoFocus: false,
      accessibilityRole: 'search',
      autoCorrect: false,
      autoComplete: 'off',
      autoCapitalize: 'none',
      style: [{paddingRight: 24}],
      onChangeText,
    })
    expect(lastInput()).not.toHaveProperty('hotkey')
    expect(lastInput()).not.toHaveProperty('onClearText')
    const attach = lastInput().inputRef as (
      node: unknown,
    ) => void | (() => void)
    const release = attach(mockTarget)
    expect(ref).toHaveBeenCalledWith(mockTarget)
    act(() => emitFocusSearch())
    expect(mockFocus).toHaveBeenCalledTimes(1)
    expect(mockButton.mock.lastCall![0]).toMatchObject({
      label: 'Clear search query',
      testID: 'searchTextInputClearBtn',
      onPress: onClearText,
      hitSlop: {top: 10, bottom: 10, left: 10, right: 10},
    })
    fireEvent.press(screen.getByTestId('searchTextInputClearBtn'))
    expect(onClearText).toHaveBeenCalledTimes(1)
    if (typeof release === 'function') release()
    expect(cleanup).toHaveBeenCalledTimes(1)
    act(() => emitFocusSearch())
    expect(mockFocus).toHaveBeenCalledTimes(1)
    const style = {paddingRight: 7}
    await screen.rerenderAsync(
      <SearchInput
        value=""
        label="Find"
        placeholder="Custom"
        style={style}
        autoCorrect
        returnKeyType="done"
        onChangeText={onChangeText}
      />,
    )
    expect(lastInput()).toMatchObject({
      label: 'Find',
      placeholder: 'Custom',
      style,
      autoCorrect: true,
      returnKeyType: 'done',
      value: '',
      onChangeText,
    })
    expect(screen.queryByTestId('searchTextInputClearBtn')).toBeNull()
    ;(lastInput().inputRef as (node: unknown) => void | (() => void))(
      mockTarget,
    )
    act(() => emitFocusSearch())
    expect(mockFocus).toHaveBeenCalledTimes(1)
  })
  it('localizes web defaults and keeps clear condition tied to actual value', async () => {
    mockNative = false
    const screen = await renderAsync(<SearchInput value=" " />, {
      wrapper: provider('de'),
    })
    expect(lastInput()).toMatchObject({
      label: 'Suche',
      placeholder: 'Suche',
      selectTextOnFocus: false,
      style: [{paddingRight: 24}],
    })
    expect(screen.getByTestId('searchTextInputClearBtn')).toBeTruthy()
    await screen.rerenderAsync(<SearchInput value="" />)
    expect(screen.queryByTestId('searchTextInputClearBtn')).toBeNull()
    expect(lastInput()).toMatchObject({style: [{}]})
  })
})
