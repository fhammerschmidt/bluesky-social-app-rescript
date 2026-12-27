import {type PropsWithChildren} from 'react'
import {Pressable as MockPressable} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type DateFieldProps} from '#/components/forms/DateField/types'
import {ClearableDateField, DEFAULT_DATE} from '../ClearableDateField'
import {ClearableInput} from '../ClearableInput'

const mockDateField = jest.fn((_props: DateFieldProps) => {})
const mockInput = jest.fn((_props: Record<string, unknown>) => {})
const mockButton = jest.fn((_props: Record<string, unknown>) => {})
const mockAtoms = {
  w_full: {width: '100%'},
  relative: {position: 'relative'},
  absolute: {position: 'absolute'},
  justify_center: {justifyContent: 'center'},
  pr_2xl: {paddingRight: 32},
}
let mockScheme: 'dark' | 'light' = 'dark'
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => ({scheme: mockScheme}),
}))
jest.mock('#/components/forms/DateField', () => {
  const dateField = (props: DateFieldProps) => {
    mockDateField(props)
    return null
  }
  return {DateField: dateField, make: dateField}
})
jest.mock('#/components/forms/TextField', () => ({
  Root: ({children}: PropsWithChildren) => children,
}))
jest.mock('#/components/Dialog', () => ({
  Input: (props: Record<string, unknown>) => {
    mockInput(props)
    return null
  },
}))
jest.mock('#/components/Button', () => ({
  Button: (
    props: PropsWithChildren<{label: string; onPress: () => void}> &
      Record<string, unknown>,
  ) => {
    mockButton(props)
    return (
      <MockPressable
        accessibilityRole="button"
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}>
        {props.children}
      </MockPressable>
    )
  },
  ButtonIcon: () => null,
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

describe('advanced search clearable fields', () => {
  it('only activates a date on confirm, preserves range and clear callback', async () => {
    const onConfirm = jest.fn()
    const onClear = jest.fn()
    const screen = await renderAsync(
      <ClearableDateField
        label="Since"
        value="2024-02-29"
        active={false}
        onConfirm={onConfirm}
        onClear={onClear}
      />,
      {wrapper: provider('en')},
    )
    const initial = mockDateField.mock.lastCall![0]
    expect(initial).toEqual({
      label: 'Since',
      value: '',
      placeholder: 'Any date',
      accessibilityHint: undefined,
      maximumDate: DEFAULT_DATE,
      minimumDate: undefined,
      onChangeDate: expect.any(Function),
      onConfirm,
    })
    expect(Object.keys(initial)).toEqual([
      'label',
      'value',
      'placeholder',
      'accessibilityHint',
      'maximumDate',
      'minimumDate',
      'onChangeDate',
      'onConfirm',
    ])
    initial.onChangeDate('2024-01-01')
    expect(onConfirm).not.toHaveBeenCalled()
    initial.onConfirm?.('2024-01-02')
    expect(onConfirm).toHaveBeenCalledWith('2024-01-02')
    expect(screen.queryByRole('button')).toBeNull()
    await screen.rerenderAsync(
      <ClearableDateField
        label="Since"
        value="2024-02-29"
        active
        accessibilityHint="range"
        minimumDate="2023-01-01"
        maximumDate="2025-01-01"
        onConfirm={onConfirm}
        onClear={onClear}
      />,
    )
    expect(mockDateField.mock.lastCall![0]).toMatchObject({
      value: '2024-02-29',
      accessibilityHint: 'range',
      minimumDate: '2023-01-01',
      maximumDate: '2025-01-01',
      onConfirm,
    })
    expect(mockButton.mock.lastCall![0]).toMatchObject({
      label: 'Clear date',
      onPress: onClear,
      size: 'tiny',
      color: 'secondary',
      shape: 'round',
    })
    fireEvent.press(screen.getByRole('button', {name: 'Clear date'}))
    expect(onClear).toHaveBeenCalledTimes(1)
  })
  it('keeps text input props and clears only a nonempty string', async () => {
    const onChangeText = jest.fn()
    const onSubmitEditing = jest.fn()
    const screen = await renderAsync(
      <ClearableInput label="Search" value="" onChangeText={onChangeText} />,
      {wrapper: provider('en')},
    )
    const initial = mockInput.mock.lastCall![0]
    expect(initial).toEqual({
      label: 'Search',
      value: '',
      placeholder: undefined,
      keyboardAppearance: 'dark',
      autoCorrect: false,
      autoComplete: 'off',
      autoCapitalize: 'none',
      style: [mockAtoms.pr_2xl],
      onChangeText,
      onSubmitEditing: undefined,
    })
    expect(Object.keys(initial)).toEqual([
      'label',
      'value',
      'placeholder',
      'keyboardAppearance',
      'autoCorrect',
      'autoComplete',
      'autoCapitalize',
      'style',
      'onChangeText',
      'onSubmitEditing',
    ])
    expect(screen.queryByRole('button')).toBeNull()
    mockScheme = 'light'
    await screen.rerenderAsync(
      <ClearableInput
        label="Search"
        value=" "
        placeholder="Example"
        onChangeText={onChangeText}
        onSubmitEditing={onSubmitEditing}
      />,
    )
    expect(mockInput.mock.lastCall![0]).toMatchObject({
      value: ' ',
      placeholder: 'Example',
      keyboardAppearance: 'light',
      onSubmitEditing,
      onChangeText,
    })
    fireEvent.press(screen.getByRole('button', {name: 'Clear'}))
    expect(onChangeText).toHaveBeenCalledWith('')
    expect(onSubmitEditing).not.toHaveBeenCalled()
  })
  it('retains the translated placeholder and clear actions', async () => {
    const screen = await renderAsync(
      <>
        <ClearableDateField
          label="Since"
          value="2024-01-01"
          active
          onConfirm={() => {}}
          onClear={() => {}}
        />
        <ClearableInput label="Search" value="test" onChangeText={() => {}} />
      </>,
      {wrapper: provider('de')},
    )
    expect(mockDateField.mock.lastCall![0].placeholder).toBe('Beliebiges Datum')
    expect(screen.getByRole('button', {name: 'Datum löschen'})).toBeTruthy()
    expect(screen.getByRole('button', {name: 'Leeren'})).toBeTruthy()
  })
})
