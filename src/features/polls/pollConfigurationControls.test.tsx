import {type PropsWithChildren, type ReactNode} from 'react'
import {
  Pressable as MockPressable,
  type PressableProps,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEventAsync, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type DialogControlProps} from '#/components/Dialog'
import {PollButton} from './PollButton'
import {PollColorBar} from './PollColorBar'
import {formatPollDuration, PollDurationDialog} from './PollDurationDialog'
import {
  day,
  hour,
  minute,
  pollDefaultDuration,
  pollDurations,
} from './pollState'
import {
  getPollThemeShades,
  type PollTheme,
  pollThemeColors,
  pollThemes,
} from './pollThemes'

const mockEvents: unknown[] = []
const mockHaptics = {selection: jest.fn(() => mockEvents.push('haptic'))}
const mockTheme = {
  name: 'light',
  palette: {contrast_800: '#888888'},
  atoms: {text_contrast_low: {color: '#cccccc'}},
}
let mockGtPhone = false
const mockAtoms = new Proxy({}, {get: (_target, key) => ({atom: String(key)})})
const mockPress = jest.fn((_props: PressableProps) => {})
const mockIcon = jest.fn((_props: unknown) => {})
const mockButton = jest.fn((_props: unknown) => {})
const mockGroup = jest.fn(
  (_props: {
    values: string[]
    onChange: (values: string[]) => void
    label: string
  }) => {},
)
const mockItem = jest.fn((_props: unknown) => {})
const mockDate = jest.fn(
  (_props: {
    value: Date
    minimumDate: Date
    onChange: (date: Date, options?: {skipped?: boolean}) => void
  }) => {},
)
const mockOuter = jest.fn((_props: unknown) => {})
const mockDialogClose = jest.fn((callback?: () => void) =>
  mockEvents.push(callback),
)
const control = {close: mockDialogClose} as unknown as DialogControlProps
const mockTime = Date.UTC(2026, 0, 1, 13, 44, 37)
let mockNow = mockTime
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
  useBreakpoints: () => ({gtPhone: mockGtPhone}),
  web: (style: unknown) => style,
}))
jest.mock('#/lib/haptics/Haptics', () => ({useHaptics: () => mockHaptics}))
function MockNativePressable(props: PressableProps) {
  mockPress(props)
  const NativePressable =
    jest.requireActual<typeof import('react-native')>('react-native').Pressable
  return <NativePressable {...props} />
}
jest.mock('react-native', () =>
  Object.defineProperties(
    {},
    {
      ...Object.getOwnPropertyDescriptors(jest.requireActual('react-native')),
      Pressable: {value: MockNativePressable, enumerable: true},
    },
  ),
)
jest.mock('#/components/icons/SvgIconPoll', () => ({
  Poll_Stroke2_Corner2_Rounded: (props: unknown) => {
    mockIcon(props)
    return null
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
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Admonition', () => ({
  Admonition: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/Dialog', () => ({
  Outer: ({children, ...props}: PropsWithChildren) => {
    mockOuter(props)
    return <MockView>{children}</MockView>
  },
  Handle: () => null,
  ScrollableInner: ({children}: PropsWithChildren) => (
    <MockView>{children}</MockView>
  ),
  Close: () => null,
}))
jest.mock('#/components/forms/Toggle', () => ({
  Group: ({
    children,
    ...props
  }: PropsWithChildren<{
    values: string[]
    onChange: (values: string[]) => void
    label: string
  }>) => {
    mockGroup(props)
    return <MockView>{children}</MockView>
  },
  Item: ({
    children,
    ...props
  }: {
    name: string
    label: string
    children: (state: {selected: boolean}) => ReactNode
  }) => {
    mockItem(props)
    const group = mockGroup.mock.lastCall?.[0]
    return (
      <MockPressable
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={() => group?.onChange([props.name])}>
        {children({selected: group?.values.includes(props.name) ?? false})}
      </MockPressable>
    )
  },
  RadioWithLabel: ({label}: {label: string}) => <MockText>{label}</MockText>,
}))
jest.mock('#/features/polls/EndDatePicker', () => {
  const Picker = (props: {
    value: Date
    minimumDate: Date
    onChange: (date: Date, options?: {skipped?: boolean}) => void
  }) => {
    'use no memo'
    mockDate(props)
    return <MockView testID="date-picker" />
  }
  return {EndDatePicker: Picker, make: Picker}
})
function translated(children: ReactNode) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockGtPhone = false
  mockTheme.name = 'light'
  mockNow = mockTime
  jest.spyOn(Date, 'now').mockImplementation(() => mockNow)
  i18n.load({en, de})
  i18n.activate('en')
})
afterEach(() => jest.restoreAllMocks())

describe.each([
  [
    'rescript',
    PollButton,
    PollColorBar,
    PollDurationDialog,
    formatPollDuration,
  ],
])('%s poll configuration', (_name, Button, Colors, Duration, format) => {
  test('toolbar forwards disabled/default icon state and exact callback', async () => {
    const onPress = jest.fn()
    const tree = await renderAsync(translated(<Button onPress={onPress} />))
    expect(mockButton.mock.lastCall?.[0]).toMatchObject({
      label: 'Add poll',
      onPress,
      disabled: false,
    })
    expect(mockIcon.mock.lastCall?.[0]).toEqual({size: 'lg', style: false})
    await fireEventAsync.press(tree.getByLabelText('Add poll'))
    expect(onPress).toHaveBeenCalledTimes(1)
    await tree.rerenderAsync(translated(<Button onPress={onPress} disabled />))
    expect(mockButton.mock.lastCall?.[0]).toMatchObject({
      onPress,
      disabled: true,
    })
    expect(mockIcon.mock.lastCall?.[0]).toEqual({
      size: 'lg',
      style: mockTheme.atoms.text_contrast_low,
    })
    await tree.unmountAsync()
  })
  test('all color swatches, checked state and haptic ordering across responsive/color mode', async () => {
    const onChange = (value: PollTheme) => mockEvents.push(value)
    const tree = await renderAsync(
      translated(<Colors value="blue" onChange={onChange} />),
    )
    expect(mockPress.mock.calls.map(([p]) => p.testID)).toEqual(
      ['default', ...pollThemes].map(theme => 'pollColor-' + theme),
    )
    const blue = mockPress.mock.calls.find(
      ([p]) => p.testID === 'pollColor-blue',
    )?.[0]
    expect(blue?.accessibilityState).toEqual({checked: true, selected: true})
    expect(blue?.['aria-checked']).toBe(true)
    if (typeof blue?.style !== 'function')
      throw new Error('missing press style')
    expect(blue.style({pressed: true})).toEqual([
      {atom: 'align_center'},
      {atom: 'justify_center'},
      {atom: 'rounded_full'},
      {
        width: 36,
        height: 36,
        borderWidth: 2,
        borderColor: getPollThemeShades(pollThemeColors.blue, true).line,
        opacity: 0.7,
      },
    ])
    await fireEventAsync.press(tree.getByTestId('pollColor-blue'))
    expect(mockEvents).toEqual([])
    await fireEventAsync.press(tree.getByTestId('pollColor-red'))
    expect(mockEvents).toEqual(['haptic', 'red'])
    mockGtPhone = true
    mockTheme.name = 'dark'
    mockPress.mockClear()
    await tree.rerenderAsync(
      translated(<Colors value="default" onChange={onChange} />),
    )
    const selected = mockPress.mock.calls.find(
      ([p]) => p.testID === 'pollColor-default',
    )?.[0]
    expect(selected?.accessibilityState).toEqual({
      checked: true,
      selected: true,
    })
    if (typeof selected?.style !== 'function')
      throw new Error('missing press style')
    expect(selected.style({pressed: false})).toMatchObject([
      {atom: 'align_center'},
      {atom: 'justify_center'},
      {atom: 'rounded_full'},
      {borderColor: '#888888', opacity: 1},
    ])
    await tree.unmountAsync()
  })
  test('duration presets localize, custom date is next whole minute and close precedes change', async () => {
    expect(format(hour)).toBe('1 hour')
    expect(format(4 * hour)).toBe('4 hours')
    expect(format(day)).toBe('1 day')
    expect(format(3 * day)).toBe('3 days')
    i18n.activate('de')
    expect(format(hour)).toBe('1 Stunde')
    expect(format(4 * hour)).toBe('4 Stunden')
    i18n.activate('en')
    const onChangeEnd = jest.fn()
    const tree = await renderAsync(
      translated(
        <Duration
          control={control}
          end={{duration: hour}}
          onChangeEnd={onChangeEnd}
        />,
      ),
    )
    expect(mockOuter.mock.lastCall?.[0]).toEqual({
      control,
      nativeOptions: {preventExpansion: true},
    })
    expect(mockGroup.mock.lastCall?.[0]?.values).toEqual([String(hour)])
    expect(mockItem.mock.calls).toHaveLength(pollDurations.length + 1)
    await fireEventAsync.press(tree.getByLabelText('Custom date and time'))
    expect(mockDate.mock.lastCall?.[0]?.minimumDate.getTime()).toBe(
      Math.floor(mockTime / minute) * minute + minute,
    )
    expect(mockDate.mock.lastCall?.[0]?.value.getTime()).toBe(
      Math.ceil((mockTime + hour) / minute) * minute,
    )
    const date = new Date(mockTime + day)
    act(() => mockDate.mock.lastCall?.[0]?.onChange(date, {skipped: true}))
    expect(
      tree.getByText(
        'That time doesn’t exist in your time zone because of a clock change. Choose another time.',
      ),
    ).toBeTruthy()
    await fireEventAsync.press(tree.getByLabelText('Save poll duration'))
    expect(mockDialogClose).not.toHaveBeenCalled()
    act(() => mockDate.mock.lastCall?.[0]?.onChange(new Date(mockTime - 1)))
    expect(tree.getByText('Choose a time in the future.')).toBeTruthy()
    act(() => mockDate.mock.lastCall?.[0]?.onChange(date))
    expect(tree.queryByText('Choose a time in the future.')).toBeNull()
    mockNow = date.getTime() + 1
    await fireEventAsync.press(tree.getByLabelText('Save poll duration'))
    expect(mockDialogClose).not.toHaveBeenCalled()
    expect(tree.getByText('Choose a time in the future.')).toBeTruthy()
    const future = new Date(mockNow + hour)
    act(() => mockDate.mock.lastCall?.[0]?.onChange(future))
    await fireEventAsync.press(tree.getByLabelText('Save poll duration'))
    expect(onChangeEnd).not.toHaveBeenCalled()
    mockDialogClose.mock.lastCall?.[0]?.()
    expect(onChangeEnd).toHaveBeenLastCalledWith({endsAt: future.toISOString()})
    await fireEventAsync.press(tree.getByLabelText(format(day)))
    expect(tree.queryByTestId('date-picker')).toBeNull()
    await fireEventAsync.press(tree.getByLabelText('Save poll duration'))
    mockDialogClose.mock.lastCall?.[0]?.()
    expect(onChangeEnd).toHaveBeenLastCalledWith({duration: day})
    await tree.unmountAsync()
  })
  test('saved past date clamps to next whole minute and switching preset keeps picked date', async () => {
    const tree = await renderAsync(
      translated(
        <Duration
          control={control}
          end={{endsAt: new Date(mockTime - day).toISOString()}}
          onChangeEnd={jest.fn()}
        />,
      ),
    )
    expect(mockGroup.mock.lastCall?.[0]?.values).toEqual(['custom'])
    const earliest = Math.floor(mockTime / minute) * minute + minute
    expect(mockDate.mock.lastCall?.[0].value.getTime()).toBe(earliest)
    const chosen = new Date(mockTime + 5 * day)
    act(() => mockDate.mock.lastCall?.[0]?.onChange(chosen))
    await fireEventAsync.press(tree.getByLabelText(format(pollDefaultDuration)))
    await fireEventAsync.press(tree.getByLabelText('Custom date and time'))
    expect(mockDate.mock.lastCall?.[0].value).toBe(chosen)
    await tree.unmountAsync()
  })
})
