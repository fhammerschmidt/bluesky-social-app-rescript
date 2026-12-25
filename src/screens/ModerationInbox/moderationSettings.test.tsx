import {i18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {ModerationInboxSettingsScreen as Port} from './ModerationInboxSettings'
type ToggleProps = {
  name: string
  label: string
  value: boolean
  disabled: boolean
  onChange: (value: boolean) => void
  children: React.ReactNode
  testID: string
  type: string
}
let mockQuery: {
  data?: unknown
  isError: boolean
  isLoading: boolean
  refetch: () => Promise<unknown>
}
let mockMutation: {
  isPending: boolean
  variables?: unknown
  mutate: (input: unknown) => void
}
let mockToggles: ToggleProps[] = []
const mockEvents: unknown[] = []
const mockTheme = {
  atoms: {
    text_contrast_low: {color: '#aaa'},
    text_contrast_medium: {color: '#333'},
  },
}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
}))
jest.mock('#/state/queries/moderationInboxQueries', () => ({
  useModerationInboxNotificationPreferencesQuery: () => mockQuery,
  useUpdateModerationInboxNotificationPreferencesMutation: () => mockMutation,
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Layout', () => {
  const {View, Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Screen: View,
    Content: View,
    Header: {
      Outer: View,
      BackButton: View,
      Content: View,
      TitleText: Text,
      Slot: View,
    },
  }
})
jest.mock('#/screens/Settings/components/SettingsList', () => {
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Container: View,
    Item: View,
    ContainerComponent$make: View,
    ItemComponent$make: View,
  }
})
jest.mock('#/components/Loader', () => ({
  Loader: () =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native').View,
        {testID: 'loading'},
      ),
}))
jest.mock('#/components/forms/Toggle', () => ({
  Item: (props: ToggleProps) => {
    mockToggles.push(props)
    const React = jest.requireActual<typeof import('react')>('react')
    const {View} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return React.createElement(
      View,
      {
        testID: props.testID,
        accessibilityState: {checked: props.value, disabled: props.disabled},
        accessibilityLabel: props.label,
      },
      props.children,
    )
  },
  Platform: () =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native').View,
        {testID: 'platform'},
      ),
}))
jest.mock('#/view/com/util/error/ErrorMessage', () => ({
  ErrorMessage: (p: {message: string; onPressTryAgain: () => void}) =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native')
          .Pressable,
        {testID: 'retry', onPress: p.onPressTryAgain},
        jest
          .requireActual<typeof import('react')>('react')
          .createElement(
            jest.requireActual<typeof import('react-native')>('react-native')
              .Text,
            null,
            p.message,
          ),
      ),
}))
const locales = [
  setupI18n({locale: 'en', messages: {en: {}}}),
  setupI18n({locale: 'de', messages: {de}}),
]
const wrapper = (local = locales[0]) =>
  function LocalWrapper({children}: {children: React.ReactNode}) {
    return <I18nProvider i18n={local}>{children}</I18nProvider>
  }
const refetch = () => {
  mockEvents.push('retry')
  return Promise.resolve()
}
const mutate = (input: unknown) => {
  mockEvents.push(['mutate', input])
}
beforeEach(() => {
  i18n.loadAndActivate({locale: 'en', messages: {}})
  mockToggles = []
  mockEvents.length = 0
})
it('preserves translated loading accessibility and avoids controls until preferences load', () => {
  mockQuery = {isError: false, isLoading: true, refetch}
  mockMutation = {isPending: false, mutate}
  const r = render(<Port />, {wrapper: wrapper(locales[1])})
  expect(mockToggles).toHaveLength(0)
  for (const name of ['reports', 'account', 'labels']) {
    expect(r.getByTestId(name + '-notifications').props).toMatchObject({
      accessible: true,
      accessibilityState: {busy: true},
    })
  }
  expect(r.getAllByTestId('loading')).toHaveLength(3)
  expect(mockEvents).toEqual([])
  r.unmount()
})
it('sends one precise preference key when enabled and disables mutation during pending/error state', () => {
  const preferences = {reports: true, account: false, labels: true}
  mockQuery = {data: {preferences}, isError: false, isLoading: false, refetch}
  mockMutation = {isPending: false, mutate}
  const r = render(<Port />, {wrapper: wrapper()})
  expect(mockToggles.map(p => [p.name, p.value, p.disabled])).toEqual([
    ['reports-notifications', true, false],
    ['account-notifications', false, false],
    ['labels-notifications', true, false],
  ])
  act(() => {
    for (const t of mockToggles) t.onChange(!t.value)
  })
  expect(mockEvents).toEqual([
    ['mutate', {reports: false}],
    ['mutate', {account: true}],
    ['mutate', {labels: false}],
  ])
  mockToggles = []
  mockEvents.length = 0
  mockMutation = {
    isPending: true,
    variables: {account: true, reports: undefined},
    mutate,
  }
  r.rerender(<Port />)
  expect(mockToggles.map(p => [p.value, p.disabled])).toEqual([
    [false, true],
    [true, true],
    [true, true],
  ])
  act(() => {
    for (const t of mockToggles) t.onChange(!t.value)
  })
  expect(mockEvents).toEqual([])
  r.unmount()
})
it('retains native spread getter order, including enumerable symbols, and retries query on failure', () => {
  const symbol = Symbol('open')
  const prefs = {
    get reports() {
      mockEvents.push('reports')
      return true
    },
    get account() {
      mockEvents.push('account')
      return false
    },
    labels: true,
    get [symbol]() {
      mockEvents.push('symbol')
      return 1
    },
  }
  const variables = {
    get reports() {
      mockEvents.push('override reports')
      return undefined
    },
    get [symbol]() {
      mockEvents.push('override symbol')
      return 2
    },
  }
  mockQuery = {
    data: {preferences: prefs},
    isError: true,
    isLoading: false,
    refetch,
  }
  mockMutation = {variables, isPending: true, mutate}
  const r = render(<Port />, {wrapper: wrapper()})
  expect(mockEvents).toEqual([
    'reports',
    'account',
    'symbol',
    'override reports',
    'override symbol',
  ])
  expect(mockToggles.map(p => p.value)).toEqual([false, false, true])
  fireEvent.press(r.getByTestId('retry'))
  expect(mockEvents.at(-1)).toBe('retry')
  r.unmount()
})
