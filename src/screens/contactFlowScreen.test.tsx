import {type PropsWithChildren} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as en} from '#/locale/locales/en/messages'
import {type State} from '#/components/contacts/contactsFlowState'
import {FindContactsFlowScreen} from './FindContactsFlowScreen'
let mockNative = true
let mockState: State = {
  step: '2: verify number',
  phoneCountryCode: 'DE',
  phoneNumber: '123',
  lastSentAt: null,
}
const mockDispatch = jest.fn()
const mockPrevent = jest.fn((_value: boolean, _callback: () => void) => {})
const mockMinimal = jest.fn()
const mockAnimation = jest.fn((_props: unknown) => {})
const mockTransition = jest.fn((_props: unknown) => {})
const mockFlow = jest.fn(
  (_props: {onCancel: () => void; [key: string]: unknown}) => {},
)
const mockError = jest.fn((_props: unknown) => {})
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/components/contacts/contactsFlowState', () => ({
  useFindContactsFlowState: () => [mockState, mockDispatch],
}))
jest.mock('@react-navigation/native', () => ({
  usePreventRemove: (value: boolean, callback: () => void) =>
    mockPrevent(value, callback),
}))
jest.mock('#/state/ShellState', () => ({
  useEnableMinimalShellMode: () => mockMinimal(),
}))
jest.mock('#/components/contacts/FindContactsFlow', () => {
  const component = (props: {onCancel: () => void; [key: string]: unknown}) => {
    mockFlow(props)
    return null
  }
  return {FindContactsFlow: component, make: component}
})
jest.mock('#/components/Layout', () => ({
  Screen: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
}))
jest.mock('react-native-reanimated', () => ({
  LayoutAnimationConfig: ({
    children,
    ...props
  }: PropsWithChildren<Record<string, unknown>>) => {
    mockAnimation(props)
    return <MockView>{children}</MockView>
  },
}))
jest.mock('#/components/ScreenTransition', () => ({
  ScreenTransition: ({
    children,
    ...props
  }: PropsWithChildren<Record<string, unknown>>) => {
    mockTransition(props)
    return <MockView>{children}</MockView>
  },
}))
jest.mock('#/view/com/util/error/LegacyErrorScreen', () => {
  const mockComponentAlias = (props: {
    title: string
    message: string
    showHeader: boolean
  }) => {
    'use no memo'
    mockError(props)
    return <MockText>{props.title}</MockText>
  }
  return {ErrorScreen: mockComponentAlias, make: mockComponentAlias}
})
const i18n = setupI18n({locale: 'en', messages: {en}})
describe('standalone contacts flow', () => {
  beforeEach(() => {
    jest.clearAllMocks()
    mockNative = true
    mockState = {
      step: '2: verify number',
      phoneCountryCode: 'DE',
      phoneNumber: '123',
      lastSentAt: null,
    }
    jest.useFakeTimers()
  })
  afterEach(() => jest.useRealTimers())
  test('native back prevention, exact dispatch and reset, standalone cancel navigation', async () => {
    const navigation = {
      canGoBack: jest.fn(() => true),
      goBack: jest.fn(),
      navigate: jest.fn(),
    }
    const props = {navigation} as unknown as React.ComponentProps<
      typeof FindContactsFlowScreen
    >
    const tree = await renderAsync(
      <I18nProvider i18n={i18n}>
        <FindContactsFlowScreen {...props} />
      </I18nProvider>,
    )
    expect(mockPrevent.mock.calls.at(-1)![0]).toBe(true)
    expect(mockFlow).toHaveBeenLastCalledWith(
      expect.objectContaining({
        state: mockState,
        dispatch: mockDispatch,
        context: 'Standalone',
      }),
    )
    expect(mockAnimation).toHaveBeenLastCalledWith({
      skipEntering: true,
      skipExiting: true,
    })
    const callback = mockPrevent.mock.calls.at(-1)![1]
    act(() => callback())
    expect(mockDispatch).toHaveBeenLastCalledWith({type: 'BACK'})
    expect(mockTransition).toHaveBeenLastCalledWith({direction: 'Backward'})
    await act(async () => {
      await jest.runAllTimersAsync()
    })
    expect(mockTransition).toHaveBeenLastCalledWith({direction: 'Forward'})
    act(() => mockFlow.mock.calls.at(-1)![0].onCancel())
    expect(navigation.goBack).toHaveBeenCalledTimes(1)
    navigation.canGoBack.mockReturnValue(false)
    act(() => mockFlow.mock.calls.at(-1)![0].onCancel())
    expect(navigation.navigate).toHaveBeenCalledWith(
      'FindContactsFlow',
      undefined,
      {pop: true},
    )
    expect(mockMinimal).toHaveBeenCalled()
    await tree.unmountAsync()
  })
  test('web error, native child never invoked', async () => {
    mockNative = false
    mockState = {step: '1: phone input'}
    const tree = await renderAsync(
      <I18nProvider i18n={i18n}>
        <FindContactsFlowScreen
          {...({navigation: {}} as unknown as React.ComponentProps<
            typeof FindContactsFlowScreen
          >)}
        />
      </I18nProvider>,
    )
    expect(mockError).toHaveBeenLastCalledWith({
      title: 'Not available on this platform.',
      message: 'Please use the native app to sync your contacts.',
      showHeader: true,
    })
    expect(mockPrevent.mock.calls.at(-1)![0]).toBe(false)
    expect(mockFlow).not.toHaveBeenCalled()
    await tree.unmountAsync()
  })
})
