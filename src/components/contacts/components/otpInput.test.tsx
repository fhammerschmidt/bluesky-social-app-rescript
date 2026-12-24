import {type PropsWithChildren, type Ref, useImperativeHandle} from 'react'
import {Text as MockText, type TextInput, View as MockView} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEventAsync, renderAsync} from '@testing-library/react-native'

import {messages as en} from '#/locale/locales/en/messages'
import {OTPInput} from './OTPInput'
let mockPlatform: 'ios' | 'android' | 'web' = 'ios'
const mockEvents: unknown[] = []
const mockTarget = {
  focus: jest.fn(() => mockEvents.push('focus')),
  blur: jest.fn(() => mockEvents.push('blur')),
}
const mockAtoms = new Proxy({}, {get: (_target, key) => ({atom: String(key)})})
const mockTheme = {
  scheme: 'dark',
  palette: {primary_500: 'selected'},
  atoms: {bg_contrast_50: {backgroundColor: 'normal'}},
}
type InputProps = {
  ref: Ref<typeof mockTarget>
  onChangeText: (text: string) => void
  onLayout?: () => unknown
  onSelectionChange: (event: {
    nativeEvent: {selection: {start: number; end: number}}
  }) => void
  onFocus: () => void
  onBlur: () => void
  value: string
  style: unknown
  [key: string]: unknown
}
const mockInput = jest.fn((_props: InputProps) => {})
function MockInput({ref, ...rest}: InputProps) {
  useImperativeHandle(ref, () => mockTarget, [])
  mockInput({ref, ...rest})
  return <MockView testID="native-input" />
}
jest.mock('react-native', () =>
  Object.defineProperties(
    {},
    {
      ...Object.getOwnPropertyDescriptors(jest.requireActual('react-native')),
      TextInput: {value: MockInput, enumerable: true},
    },
  ),
)
jest.mock('#/env', () => ({
  get IS_IOS() {
    return mockPlatform === 'ios'
  },
  get IS_ANDROID() {
    return mockPlatform === 'android'
  },
}))
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
  platform: (options: Record<string, unknown>) => options[mockPlatform],
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => (
    <MockText testID="otp-digit">{children}</MockText>
  ),
}))
const i18n = setupI18n({locale: 'en', messages: {en}})
describe('OTP input', () => {
  beforeEach(() => {
    jest.clearAllMocks()
    mockEvents.length = 0
    mockPlatform = 'ios'
    jest.useFakeTimers()
  })
  afterEach(() => jest.useRealTimers())
  test('controlled value, filtering and completion ordering, delayed iOS focus and native ref', async () => {
    const onChange = jest.fn((text: string) =>
        mockEvents.push(['change', text]),
      ),
      onComplete = jest.fn((text: string) =>
        mockEvents.push(['complete', text]),
      )
    const ref = {current: null as React.ComponentRef<typeof TextInput> | null}
    const make = (value: string) => (
      <I18nProvider i18n={i18n}>
        <OTPInput
          label="Code"
          value={value}
          onChange={onChange}
          onComplete={onComplete}
          ref={ref}
        />
      </I18nProvider>
    )
    const tree = await renderAsync(make('1😀'))
    expect(
      tree.getAllByTestId('otp-digit').map(row => row.props.children),
    ).toEqual(['1', '😀', ' ', ' ', ' '])
    expect(ref.current).toBe(mockTarget)
    const props = mockInput.mock.calls.at(-1)![0]
    expect(props).toEqual(
      expect.objectContaining({
        autoFocus: false,
        keyboardAppearance: 'dark',
        inputMode: 'numeric',
        keyboardType: 'number-pad',
        textContentType: 'oneTimeCode',
        autoComplete: 'one-time-code',
        maxLength: 6,
        caretHidden: true,
        clearTextOnFocus: true,
        value: '1😀',
      }),
    )
    expect(props.style).toEqual(
      expect.arrayContaining([{opacity: 0.02, color: 'transparent'}]),
    )
    act(() => {
      props.onLayout?.()
    })
    await act(async () => {
      await jest.advanceTimersByTimeAsync(99)
    })
    expect(mockEvents).toEqual([])
    await act(async () => {
      await jest.advanceTimersByTimeAsync(1)
    })
    expect(mockEvents).toEqual(['focus'])
    mockEvents.length = 0
    act(() => props.onChangeText('1a2-3 😀4 5 6 7'))
    expect(mockEvents).toEqual([
      ['change', '123456'],
      ['complete', '123456'],
      'blur',
    ])
    await tree.rerenderAsync(make('123456'))
    expect(
      tree.getAllByTestId('otp-digit').map(row => row.props.children),
    ).toEqual('123456'.split(''))
    const current = mockInput.mock.calls.at(-1)![0]
    act(() => current.onFocus())
    act(() =>
      current.onSelectionChange({nativeEvent: {selection: {start: 1, end: 3}}}),
    )
    const json = JSON.stringify(tree.toJSON())
    expect(json.match(/"borderColor":"selected"/g)).toHaveLength(2)
    act(() =>
      current.onSelectionChange({nativeEvent: {selection: {start: 3, end: 3}}}),
    )
    expect(
      JSON.stringify(tree.toJSON()).match(/"borderColor":"selected"/g),
    ).toHaveLength(1)
    act(() => current.onBlur())
    expect(JSON.stringify(tree.toJSON())).not.toContain(
      '"borderColor":"selected"',
    )
    mockEvents.length = 0
    await fireEventAsync.press(tree.getByLabelText('Focus code input'))
    expect(mockEvents).toEqual(['focus', ['change', '']])
    await tree.unmountAsync()
    expect(ref.current).toBeNull()
  })
  test('Android autofill, exact fractional number length and no completion while truncated', async () => {
    mockPlatform = 'android'
    const onChange = jest.fn((text: string) =>
        mockEvents.push(['change', text]),
      ),
      onComplete = jest.fn()
    const tree = await renderAsync(
      <I18nProvider i18n={i18n}>
        <OTPInput
          label="Code"
          value=""
          numberOfDigits={3.5}
          onChange={onChange}
          onComplete={onComplete}
        />
      </I18nProvider>,
    )
    const props = mockInput.mock.calls.at(-1)![0]
    expect(props).toEqual(
      expect.objectContaining({
        autoFocus: true,
        onLayout: undefined,
        autoComplete: 'sms-otp',
        maxLength: 3.5,
        caretHidden: false,
      }),
    )
    expect(props.style).toEqual(expect.arrayContaining([{opacity: 0}]))
    expect(tree.getAllByTestId('otp-digit')).toHaveLength(3)
    act(() => props.onChangeText('12-no34'))
    expect(mockEvents).toEqual([['change', '123']])
    expect(onComplete).not.toHaveBeenCalled()
    await tree.unmountAsync()
  })
})
