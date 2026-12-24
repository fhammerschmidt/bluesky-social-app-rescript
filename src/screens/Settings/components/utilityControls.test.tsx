import {type PropsWithChildren} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as en} from '#/locale/locales/en/messages'
import {CopyButton} from './CopyButton'
import {OTAInfo} from './OTAInfo'

type Status = {
  data?: boolean
  isPending: boolean
  isFetching: boolean
  isError: boolean
}
let mockStatus: Status
let mockEnabled = true
let mockPending = false
let mockReduced = false
let mockScheme: 'light' | 'dark' = 'light'
const mockEvents: unknown[] = []
const mockCopy = jest.fn((value: string) => {
  mockEvents.push(['copy', value])
  return Promise.resolve()
})
const mockCheck = jest.fn(() => Promise.resolve({isAvailable: true}))
const mockFetch = jest.fn<Promise<unknown>, []>()
const mockReload = jest.fn((_options: unknown) => Promise.resolve())
const mockSplash = jest.fn((scheme: string) => ({scheme}))
const mockRefetch = jest.fn(() => Promise.resolve())
const mockMutate = jest.fn()
const mockToast = jest.fn((_text: string, _options: unknown) => {})
const mockQuery = jest.fn(
  (_options: {queryKey: unknown; queryFn: () => Promise<boolean>}) => {},
)
const mockMutation = jest.fn(
  (_options: {
    mutationFn: () => Promise<unknown>
    onError: (error: unknown) => void
  }) => {},
)
type ButtonProps = PropsWithChildren<{
  label: string
  onPress?: (event: unknown) => void
  disabled?: boolean
  style?: unknown
  testID?: string
  color?: string
  variant?: string
  size?: string
  hoverStyle?: unknown
}>
const mockButton = jest.fn((_props: ButtonProps) => {})
const mockIcon = jest.fn((_props: {icon: unknown}) => {})
const mockAnimation = {duration: jest.fn((time: number) => ({time}))}
const mockAnimated = jest.fn((_props: unknown) => {})
const mockAtoms = new Proxy({}, {get: (_target, key) => ({atom: String(key)})})
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => ({atoms: mockAtoms, scheme: mockScheme}),
}))
jest.mock('expo-updates', () => ({
  get isEnabled() {
    return mockEnabled
  },
  checkForUpdateAsync: () => mockCheck(),
  fetchUpdateAsync: () => mockFetch(),
  reloadAsync: (options: unknown) => mockReload(options),
}))
jest.mock('#/lib/hooks/useOTAUpdates', () => ({
  splash: (scheme: string) => mockSplash(scheme),
}))
jest.mock('@tanstack/react-query', () => ({
  useQuery: (options: Parameters<typeof mockQuery>[0]) => {
    mockQuery(options)
    return {...mockStatus, refetch: mockRefetch}
  },
  useMutation: (options: Parameters<typeof mockMutation>[0]) => {
    mockMutation(options)
    return {isPending: mockPending, mutate: mockMutate}
  },
}))
jest.mock('expo-clipboard', () => ({
  setStringAsync: (value: string) => mockCopy(value),
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {
    View: (props: PropsWithChildren) => {
      mockAnimated(props)
      return <MockView>{props.children}</MockView>
    },
  },
  ZoomIn: mockAnimation,
  FadeOutUp: mockAnimation,
  useReducedMotion: () => mockReduced,
}))
jest.mock('#/components/Toast', () => ({
  show: (text: string, options: unknown) => mockToast(text, options),
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Button', () => ({
  Button: (props: ButtonProps) => {
    mockButton(props)
    return (
      <MockPressable
        accessibilityLabel={props.label}
        accessibilityHint=""
        disabled={props.disabled}
        onPress={props.onPress}>
        {props.children}
      </MockPressable>
    )
  },
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
  ButtonIcon: (props: {icon: unknown}) => {
    mockIcon(props)
    return null
  },
}))
jest.mock('#/screens/Settings/components/SettingsList', () => ({
  Item: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  ItemText: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
  ItemIcon: () => null,
  ItemComponent$make: ({children}: PropsWithChildren) => (
    <MockView>{children}</MockView>
  ),
  ItemTextComponent$make: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
  ItemIconComponent$make: () => null,
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))

const i18n = setupI18n({locale: 'en', messages: {en}})
const wrapper = ({children}: PropsWithChildren) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
const devGlobal = globalThis as unknown as {__DEV__: boolean}
const wasDev = devGlobal.__DEV__
beforeEach(() => {
  jest.clearAllMocks()
  devGlobal.__DEV__ = false
  mockStatus = {isPending: false, isFetching: false, isError: false}
  mockEnabled = true
  mockPending = false
  mockReduced = false
  mockScheme = 'light'
  mockEvents.length = 0
  mockFetch.mockResolvedValue(undefined)
})
afterEach(() => {
  devGlobal.__DEV__ = wasDev
  jest.useRealTimers()
  jest.restoreAllMocks()
})

describe('utility controls', () => {
  const Copy = CopyButton,
    OTA = OTAInfo
  it('renders OTA status priority, disables duplicate requests, and refetches or mutates', async () => {
    mockEnabled = false
    const view = await renderAsync(<OTA />, {wrapper})
    expect(mockQuery.mock.lastCall![0].queryKey).toEqual(['ota-info'])
    expect(mockMutation).toHaveBeenCalled()
    expect(mockButton).not.toHaveBeenCalled()
    mockEnabled = true
    devGlobal.__DEV__ = true
    await view.rerenderAsync(<OTA />)
    expect(mockButton).not.toHaveBeenCalled()
    devGlobal.__DEV__ = false
    mockStatus = {isPending: true, isFetching: true, isError: false}
    await view.rerenderAsync(<OTA />)
    expect(view.getByText('OTA status: ...')).toBeTruthy()
    expect(mockButton.mock.lastCall![0]).toMatchObject({
      label: 'Fetch update',
      disabled: true,
      color: 'secondary_inverted',
    })
    act(() => mockButton.mock.lastCall![0].onPress?.({}))
    expect(mockRefetch).not.toHaveBeenCalled()
    mockStatus = {isPending: false, isFetching: false, isError: true}
    await view.rerenderAsync(<OTA />)
    expect(view.getByText('OTA status: Error fetching update')).toBeTruthy()
    act(() => mockButton.mock.lastCall![0].onPress?.({}))
    expect(mockRefetch).toHaveBeenCalledTimes(1)
    mockStatus = {data: true, isPending: true, isFetching: false, isError: true}
    await view.rerenderAsync(<OTA />)
    expect(view.getByText('OTA status: Available!')).toBeTruthy()
    expect(mockButton.mock.lastCall![0]).toMatchObject({
      label: 'Update',
      disabled: false,
      color: 'primary',
    })
    act(() => mockButton.mock.lastCall![0].onPress?.({}))
    expect(mockMutate).toHaveBeenCalledTimes(1)
    mockPending = true
    await view.rerenderAsync(<OTA />)
    expect(mockButton.mock.lastCall![0].disabled).toBe(true)
    act(() => mockButton.mock.lastCall![0].onPress?.({}))
    expect(mockMutate).toHaveBeenCalledTimes(1)
  })
  it('checks, downloads and reloads in order, preserving failures and error toast', async () => {
    mockScheme = 'dark'
    await renderAsync(<OTA />, {wrapper})
    expect(await mockQuery.mock.lastCall![0].queryFn()).toBe(true)
    const {mutationFn, onError} = mockMutation.mock.lastCall![0]
    let finish!: (value: unknown) => void
    mockFetch.mockReturnValueOnce(
      new Promise(resolve => {
        finish = resolve
      }),
    )
    const pending = mutationFn()
    expect(mockFetch).toHaveBeenCalledTimes(1)
    expect(mockReload).not.toHaveBeenCalled()
    expect(mockSplash).not.toHaveBeenCalled()
    finish('ignored')
    expect(await pending).toBeUndefined()
    expect(mockSplash).toHaveBeenCalledWith('dark')
    expect(mockReload).toHaveBeenCalledWith({
      reloadScreenOptions: {scheme: 'dark'},
    })
    const rejection = {message: 'offline'}
    mockFetch.mockRejectedValueOnce(rejection)
    await expect(mutationFn()).rejects.toBe(rejection)
    expect(mockReload).toHaveBeenCalledTimes(1)
    onError(rejection)
    expect(mockToast).toHaveBeenLastCalledWith('Failed to update: offline', {
      type: 'error',
    })
    const message = {
      toString: () => 'string hint',
      valueOf: () => 'default hint',
    }
    onError({message})
    expect(mockToast).toHaveBeenLastCalledWith(
      'Failed to update: string hint',
      {type: 'error'},
    )
    expect(() => onError(null)).toThrow(TypeError)
  })
  it('forwards open Button props/style and preserves clipboard then event ordering and 100ms feedback', async () => {
    jest.useFakeTimers()
    const style = {marginTop: 3}
    const hoverStyle = {opacity: 0.5}
    const press = jest.fn((event: unknown) => mockEvents.push(['press', event]))
    const event = {nativeEvent: {tag: 1}}
    const view = await renderAsync(
      <Copy
        value="test-only"
        label="Copy"
        testID="copy"
        style={style}
        hoverStyle={hoverStyle}
        color="primary"
        onPress={press}>
        <MockText>child</MockText>
      </Copy>,
      {wrapper},
    )
    const button = mockButton.mock.lastCall![0]
    expect(button).toMatchObject({
      label: 'Copy',
      testID: 'copy',
      hoverStyle,
      color: 'primary',
      style: [{atom: 'flex_1'}, {atom: 'justify_between'}, style],
    })
    expect(button).not.toHaveProperty('value')
    fireEvent.press(view.getByLabelText('Copy'), event)
    expect(mockEvents).toEqual([
      ['copy', 'test-only'],
      ['press', event],
    ])
    expect(press.mock.lastCall![0]).toBe(event)
    expect(view.getByText('Copied!')).toBeTruthy()
    expect(mockAnimation.duration).toHaveBeenCalledWith(100)
    expect(mockAnimation.duration).toHaveBeenCalledWith(2000)
    act(() => jest.advanceTimersByTime(99))
    expect(view.getByText('Copied!')).toBeTruthy()
    act(() => jest.advanceTimersByTime(1))
    expect(view.queryByText('Copied!')).toBeNull()
  })
  it('shows reduced-motion feedback for two seconds and clears timeout on unmount', async () => {
    jest.useFakeTimers()
    mockReduced = true
    const view = await renderAsync(
      <Copy value="test-only" label="Copy">
        <MockText>child</MockText>
      </Copy>,
      {wrapper},
    )
    fireEvent.press(view.getByLabelText('Copy'))
    act(() => jest.advanceTimersByTime(1999))
    expect(view.getByText('Copied!')).toBeTruthy()
    act(() => jest.advanceTimersByTime(1))
    expect(view.queryByText('Copied!')).toBeNull()
    fireEvent.press(view.getByLabelText('Copy'))
    const cleanup = jest.spyOn(globalThis, 'clearTimeout')
    await view.unmountAsync()
    expect(cleanup).toHaveBeenCalled()
  })
})
it('web OTA info returns null without touching native update hooks', () => {
  const {OTAInfo: Web} = jest.requireActual<typeof import('./OTAInfo')>(
    './OTAInfo.web.res.js',
  )
  expect(Web()).toBeNull()
  expect(mockQuery).not.toHaveBeenCalled()
})
