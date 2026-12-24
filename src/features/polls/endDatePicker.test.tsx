import {type PropsWithChildren, type ReactElement} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEventAsync, renderAsync} from '@testing-library/react-native'

import {messages as en} from '#/locale/locales/en/messages'
import {EndDatePicker} from './EndDatePicker'

const {EndDatePicker: AndroidPicker} = jest.requireActual<
  typeof import('./EndDatePicker')
>('./EndDatePicker.android.res.js')
const {EndDatePicker: WebPicker} = jest.requireActual<
  typeof import('./EndDatePicker')
>('./EndDatePicker.web.res.js')
type NativeProps = {
  testID?: string
  value: Date
  minimumDate: Date
  mode: string
  display?: string
  themeVariant: string
  locale?: string
  is24Hour?: boolean
  onValueChange: (event: unknown, date: Date) => void
  onDismiss?: () => void
}
const mockNative = jest.fn((_props: NativeProps) => {})
const mockTheme = {scheme: 'dark'}
const mockAtoms = new Proxy({}, {get: (_target, key) => ({atom: String(key)})})
let mockCalendars: Array<{uses24hourClock?: boolean | null} | null> = []
const mockGetCalendars = jest.fn(() => mockCalendars)
const mockButton = jest.fn((_props: unknown) => {})
const mockFocus = jest.fn(),
  mockBlur = jest.fn()
type WebChange = {target: {value: string}}
type WebBaseProps = {
  accessibilityLabel: string
  accessibilityHint?: string
  testID: string
  value: string
  onChange: (event: WebChange) => void
  onFocus: () => void
  onBlur: () => void
  min: string
  max?: string
  style: unknown
}
type WebProps = {
  type: string
  'aria-label': string
  testID: string
  value: string
  onChange: (event: WebChange) => void
  onFocus: () => void
  onBlur: () => void
  min: string
  max?: string
  style: unknown
}
const mockWeb = jest.fn((_kind: string, _props: WebProps) => {})
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
}))
jest.mock('expo-localization', () => ({getCalendars: () => mockGetCalendars()}))
jest.mock('@expo/ui/community/datetime-picker', () => ({
  DateTimePicker: (props: NativeProps) => {
    mockNative(props)
    return <MockView testID="native-date-picker" />
  },
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    children,
    label,
    onPress,
    ...props
  }: PropsWithChildren<{label: string; onPress: () => void}>) => {
    mockButton({label, onPress, ...props})
    return (
      <MockPressable
        accessibilityLabel={label}
        accessibilityHint=""
        onPress={onPress}>
        {children}
      </MockPressable>
    )
  },
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/icons/SvgIconCalendarDays', () => ({
  CalendarDays_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('react-native-web', () => ({
  unstable_createElement: (kind: string, props: WebProps) => {
    mockWeb(kind, props)
    return <MockView testID={props.testID} />
  },
}))
jest.mock('#/components/forms/TextField', () => ({
  Root: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Icon: () => null,
  createInput:
    (Component: (props: WebBaseProps) => ReactElement) =>
    ({
      label,
      ...props
    }: {
      label: string
      testID: string
      value: string
      min: string
      onChange: (event: WebChange) => void
    }) => (
      <Component
        {...props}
        accessibilityLabel={label}
        accessibilityHint=""
        style={[{color: 'red'}, {paddingTop: 4}]}
        onFocus={mockFocus}
        onBlur={mockBlur}
      />
    ),
}))
function translated(children: React.ReactNode, locale = 'en') {
  return (
    <I18nProvider i18n={setupI18n({locale, messages: {[locale]: en}})}>
      {children}
    </I18nProvider>
  )
}
const value = new Date(2026, 0, 1, 13, 44, 0)
const minimumDate = new Date(2026, 0, 1, 12, 1, 0)
beforeEach(() => {
  jest.clearAllMocks()
  mockCalendars = []
})
describe.each([['rescript', EndDatePicker, AndroidPicker, WebPicker]])(
  '%s platform date picker',
  (_name, IOS, Android, Web) => {
    test('iOS preserves spinner props, Apple locale and one-date callback', async () => {
      const onChange = jest.fn(
        (_date: Date, _options?: {skipped?: boolean}) => {},
      )
      const tree = await renderAsync(
        translated(
          <IOS value={value} minimumDate={minimumDate} onChange={onChange} />,
          'pt-BR',
        ),
      )
      expect(mockNative.mock.lastCall?.[0]).toMatchObject({
        testID: 'pollEndDatePicker',
        style: [{atom: 'w_full'}],
        value,
        mode: 'datetime',
        display: 'spinner',
        minimumDate,
        themeVariant: 'dark',
        locale: 'pt_BR',
      })
      expect(mockNative.mock.lastCall?.[0].value).toBe(value)
      const next = new Date(2026, 0, 2, 13, 44)
      act(() => mockNative.mock.lastCall?.[0].onValueChange({}, next))
      expect(onChange.mock.calls).toEqual([[next]])
      await tree.unmountAsync()
    })
    test('Android device clock settings, separate date/time mode, close and single-argument callbacks', async () => {
      mockCalendars = [{uses24hourClock: false}]
      const onChange = jest.fn(
        (_date: Date, _options?: {skipped?: boolean}) => {},
      )
      const tree = await renderAsync(
        translated(
          <Android
            value={value}
            minimumDate={minimumDate}
            onChange={onChange}
          />,
        ),
      )
      expect(tree.queryByTestId('native-date-picker')).toBeNull()
      expect(tree.getByText('1:44 PM')).toBeTruthy()
      await fireEventAsync.press(tree.getByLabelText(/^End date:/))
      expect(mockNative.mock.lastCall?.[0]).toMatchObject({
        mode: 'date',
        value,
        minimumDate,
        is24Hour: false,
        themeVariant: 'dark',
      })
      act(() => mockNative.mock.lastCall?.[0].onDismiss?.())
      expect(tree.queryByTestId('native-date-picker')).toBeNull()
      expect(onChange).not.toHaveBeenCalled()
      mockCalendars = [{uses24hourClock: true}]
      await fireEventAsync.press(tree.getByLabelText(/^End time:/))
      expect(mockNative.mock.lastCall?.[0]).toMatchObject({
        mode: 'time',
        is24Hour: true,
      })
      // The pinned TS's React Compiler cache retains a stable-input display.
      // A changed Date reference makes both implementations use the new clock setting.
      expect(tree.getByText('1:44 PM')).toBeTruthy()
      await tree.rerenderAsync(
        translated(
          <Android
            value={new Date(value)}
            minimumDate={minimumDate}
            onChange={onChange}
          />,
        ),
      )
      expect(tree.getByText('13:44')).toBeTruthy()
      const next = new Date(2026, 0, 1, 15, 2)
      act(() => mockNative.mock.lastCall?.[0].onValueChange({}, next))
      expect(onChange.mock.calls).toEqual([[next]])
      expect(tree.queryByTestId('native-date-picker')).toBeNull()
      for (const calendars of [[], [null], [{uses24hourClock: null}]]) {
        mockCalendars = calendars
        await fireEventAsync.press(tree.getByLabelText(/^End time:/))
        expect(mockNative.mock.lastCall?.[0]).toHaveProperty(
          'is24Hour',
          undefined,
        )
        act(() => mockNative.mock.lastCall?.[0].onDismiss?.())
      }
      await tree.unmountAsync()
    })
    test('web preserves local datetime input props, no invalid callback and reports DST skipped local time', async () => {
      const onChange = jest.fn(
        (_date: Date, _options?: {skipped?: boolean}) => {},
      )
      const tree = await renderAsync(
        translated(
          <Web value={value} minimumDate={minimumDate} onChange={onChange} />,
        ),
      )
      expect(mockWeb.mock.lastCall?.[0]).toBe('input')
      expect(mockWeb.mock.lastCall?.[1]).toMatchObject({
        type: 'datetime-local',
        'aria-label': 'Poll end date and time',
        testID: 'pollEndDateInput',
        value: '2026-01-01T13:44',
        min: '2026-01-01T12:01',
        max: undefined,
        onFocus: mockFocus,
        onBlur: mockBlur,
        style: [
          {color: 'red', paddingTop: 4},
          {background: 'transparent', border: 0},
        ],
      })
      const event = mockWeb.mock.lastCall?.[1].onChange
      event?.({target: {value: ''}})
      event?.({target: {value: 'not a date'}})
      expect(onChange).not.toHaveBeenCalled()
      event?.({target: {value: '2026-01-01T14:00'}})
      expect(onChange.mock.lastCall).toEqual([
        new Date(2026, 0, 1, 14, 0),
        {skipped: false},
      ])
      const gap = '2026-03-08T02:30'
      event?.({target: {value: gap}})
      const parsed = new Date(gap)
      expect(onChange.mock.lastCall).toEqual([
        parsed,
        {skipped: parsed.getHours() !== 2},
      ])
      if (
        Intl.DateTimeFormat().resolvedOptions().timeZone === 'America/New_York'
      )
        expect(onChange.mock.lastCall?.[1]).toEqual({skipped: true})
      const ancient = new Date('0007-02-03T04:05')
      await tree.rerenderAsync(
        translated(
          <Web value={ancient} minimumDate={minimumDate} onChange={onChange} />,
        ),
      )
      expect(mockWeb.mock.lastCall?.[1].value).toBe('0007-02-03T04:05')
      await tree.unmountAsync()
    })
  },
)
