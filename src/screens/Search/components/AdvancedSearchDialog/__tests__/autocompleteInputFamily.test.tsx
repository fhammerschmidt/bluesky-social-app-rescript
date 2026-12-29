import {type PropsWithChildren} from 'react'
import {Pressable as MockPressable, Text as MockText} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as en} from '#/locale/locales/en/messages'
import {type AutocompleteItem} from '#/components/Autocomplete/types'

const {AutocompleteInput: Web} = jest.requireActual<
  typeof import('../AutocompleteInput')
>('../AutocompleteInput.res.js')
const {AutocompleteInput: Native} = jest.requireActual<
  typeof import('../AutocompleteInput')
>('../AutocompleteInput.native.res.js')

type InputProps = {
  label: string
  value: string
  onChangeText: (text: string) => void
  onFocus: () => void
  onBlur: () => void
  inputRef?: unknown
  onSubmitEditing?: () => void
  [key: string]: unknown
}

const mockInput = jest.fn((_props: InputProps) => {})
const mockUseAutocomplete = jest.fn((_query: unknown) => {})
const mockUseSift = jest.fn((_props: unknown) => {})
const mockAdd = jest.fn(
  (_event: string, _cb: () => void, _capture: boolean) => {},
)
const mockRemove = jest.fn(
  (_event: string, _cb: () => void, _capture: boolean) => {},
)
const mockAnchor = jest.fn()
const mockRefRead = jest.fn()
const mockSift = {
  targetProps: {
    get ref() {
      mockRefRead()
      return mockAnchor
    },
    role: 'combobox',
    'aria-controls': 'suggestions',
    'aria-expanded': true,
    'aria-autocomplete': 'list',
    label: 'must be overridden',
    extraProp: 'retained',
  },
}
const mockModeration = {labelers: []}
let mockModerationOpts: unknown = mockModeration
const mockPreferred = {did: 'did:plc:a' as const, handle: 'best.test' as const}
const mockOther = {did: 'did:plc:b' as const, handle: 'other.test' as const}
let mockItems: AutocompleteItem[] = [
  {type: 'profile', key: 'best', value: 'best.test', profile: mockPreferred},
  {type: 'tag', key: 'tag', value: 'tag', tag: 'tag'},
  {type: 'profile', key: 'other', value: 'other.test', profile: mockOther},
]
type AutocompleteProps = {
  sift: unknown
  data: AutocompleteItem[]
  render: (props: Record<string, unknown>) => React.ReactNode
  onSelect: (item: AutocompleteItem) => void
  onDismiss: () => void
}
const mockAutocomplete = jest.fn((_props: AutocompleteProps) => {})
const mockProfile = jest.fn((_props: Record<string, unknown>) => {})
const mockAvatar = jest.fn((_props: Record<string, unknown>) => {})

jest.mock('#/alf', () => ({
  atoms: new Proxy(
    {},
    {
      get: (_target, key) =>
        key === 'p_xs' ? {padding: 4} : {mockAtom: String(key)},
    },
  ),
  useTheme: () => ({
    scheme: 'dark',
    atoms: {bg: {}, border_contrast_low: {}, bg_contrast_25: {}},
  }),
}))
jest.mock('@bsky.app/sift', () => ({
  useSift: (props: unknown) => {
    mockUseSift(props)
    return mockSift
  },
}))
jest.mock('#/components/Autocomplete', () => {
  const Autocomplete = (props: AutocompleteProps) => {
    'use no memo'
    mockAutocomplete(props)
    return <MockText>floating autocomplete</MockText>
  }
  return {
    useAutocomplete: (query: unknown) => {
      mockUseAutocomplete(query)
      return {items: mockItems}
    },
    Autocomplete,
    make: Autocomplete,
    AutocompleteItemProfile: (props: Record<string, unknown>) => {
      mockProfile(props)
      return null
    },
  }
})
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModerationOpts,
}))
jest.mock('#/components/forms/TextField', () => ({
  Root: ({children}: PropsWithChildren) => children,
}))
jest.mock('#/components/Dialog', () => ({
  Input: (props: InputProps) => {
    mockInput(props)
    return null
  },
}))
jest.mock('#/components/ProfileCardMain', () => ({
  Header: ({children}: PropsWithChildren) => children,
  Avatar: (props: Record<string, unknown>) => {
    mockAvatar(props)
    return null
  },
  NameAndHandle: ({profile}: {profile: {handle: string}}) => (
    <MockText>{profile.handle}</MockText>
  ),
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    label,
    onPress,
    children,
  }: PropsWithChildren<{label: string; onPress: () => void}>) => (
    <MockPressable
      accessibilityRole="button"
      accessibilityLabel={label}
      accessibilityHint=""
      onPress={onPress}>
      {children}
    </MockPressable>
  ),
  ButtonIcon: () => null,
}))
jest.mock('#/components/icons/SvgIconTimes', () => ({
  TimesLarge_Stroke2_Corner0_Rounded: () => null,
}))

const i18n = setupI18n({locale: 'en', messages: {en}})
const Wrapper = ({children}: PropsWithChildren) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
const originalWindow = Object.getOwnPropertyDescriptor(globalThis, 'window')
beforeEach(() => {
  jest.clearAllMocks()
  Object.defineProperty(globalThis, 'window', {
    configurable: true,
    value: {addEventListener: mockAdd, removeEventListener: mockRemove},
  })
  mockModerationOpts = mockModeration
})
afterEach(() => {
  if (originalWindow)
    Object.defineProperty(globalThis, 'window', originalWindow)
  else Reflect.deleteProperty(globalThis, 'window')
})
function lastInput() {
  return mockInput.mock.lastCall![0]
}

describe('advanced search autocomplete platform family', () => {
  it('web preserves input anchor/rest props, scroll dismissal, callback identities, and selection', async () => {
    const onChangeText = jest.fn()
    const onSubmitEditing = jest.fn()
    const screen = await renderAsync(
      <Web
        label="Handle"
        value="first be"
        onChangeText={onChangeText}
        onSubmitEditing={onSubmitEditing}
      />,
      {wrapper: Wrapper},
    )
    expect(mockUseSift).toHaveBeenLastCalledWith({
      offset: 4,
      placement: 'bottom-start',
      dynamicWidth: true,
    })
    expect(mockUseAutocomplete).toHaveBeenLastCalledWith({
      type: 'profile',
      query: 'be',
    })
    expect(lastInput()).toMatchObject({
      label: 'Handle',
      value: 'first be',
      inputRef: mockAnchor,
      role: 'combobox',
      'aria-controls': 'suggestions',
      'aria-expanded': true,
      'aria-autocomplete': 'list',
      extraProp: 'retained',
      onSubmitEditing,
    })
    expect(lastInput()).not.toHaveProperty('ref')
    expect(mockRefRead).toHaveBeenCalledTimes(1)
    expect(screen.queryByText('floating autocomplete')).toBeNull()
    act(() => lastInput().onFocus())
    expect(screen.getByText('floating autocomplete')).toBeTruthy()
    expect(mockAdd).toHaveBeenCalledTimes(1)
    const [event, callback, capture] = mockAdd.mock.lastCall!
    expect([event, capture]).toEqual(['scroll', true])
    const popup = mockAutocomplete.mock.lastCall![0]
    expect(popup.sift).toBe(mockSift)
    expect(popup.data).toBe(mockItems)
    const renderData = {item: mockItems[0], index: 1, extra: 'passed'}
    await renderAsync(<>{popup.render(renderData)}</>, {wrapper: Wrapper})
    expect(mockProfile).toHaveBeenLastCalledWith(renderData)
    popup.onSelect(mockItems[1])
    expect(onChangeText).not.toHaveBeenCalled()
    popup.onSelect(mockItems[0])
    expect(onChangeText).toHaveBeenLastCalledWith('first best.test ')
    act(() => callback())
    expect(screen.queryByText('floating autocomplete')).toBeNull()
    expect(mockRemove).toHaveBeenCalledWith('scroll', callback, true)
    act(() => lastInput().onChangeText('first oth'))
    expect(onChangeText).toHaveBeenLastCalledWith('first oth')
    expect(screen.getByText('floating autocomplete')).toBeTruthy()
    const nextListener = mockAdd.mock.lastCall![1]
    act(() => lastInput().onBlur())
    expect(mockRemove).toHaveBeenLastCalledWith('scroll', nextListener, true)
    expect(screen.queryByText('floating autocomplete')).toBeNull()
    await screen.rerenderAsync(
      <Web label="Handle" value="first " onChangeText={onChangeText} />,
    )
    act(() => lastInput().onFocus())
    expect(screen.queryByText('floating autocomplete')).toBeNull()
    await screen.rerenderAsync(
      <Web label="Handle" value="first be" onChangeText={onChangeText} />,
    )
    const lastListener = mockAdd.mock.lastCall![1]
    await screen.unmountAsync()
    expect(mockRemove).toHaveBeenLastCalledWith('scroll', lastListener, true)
  })
  it('native reverses only displayed profiles, keeps original item and moderation identity, and hides on blur', async () => {
    const onChangeText = jest.fn()
    const onSubmitEditing = jest.fn()
    const screen = await renderAsync(
      <Native
        label="Handle"
        value="first be"
        onChangeText={onChangeText}
        onSubmitEditing={onSubmitEditing}
      />,
      {wrapper: Wrapper},
    )
    expect(lastInput().onChangeText).toBe(onChangeText)
    expect(lastInput().onSubmitEditing).toBe(onSubmitEditing)
    expect(mockUseSift).not.toHaveBeenCalled()
    expect(screen.queryByText('best.test')).toBeNull()
    act(() => lastInput().onFocus())
    expect(mockAvatar.mock.calls.map(([p]) => p.profile)).toEqual([
      mockOther,
      mockPreferred,
    ])
    expect(
      mockAvatar.mock.calls.every(
        ([p]) =>
          p.disabledPreview === true && p.moderationOpts === mockModeration,
      ),
    ).toBe(true)
    expect(mockItems.map(item => item.key)).toEqual(['best', 'tag', 'other'])
    fireEvent.press(screen.getByText('other.test'))
    expect(onChangeText).toHaveBeenLastCalledWith('first other.test ')
    act(() => lastInput().onBlur())
    expect(screen.queryByText('best.test')).toBeNull()
    mockModerationOpts = undefined
    act(() => lastInput().onFocus())
    expect(screen.queryByText('best.test')).toBeNull()
    expect(mockAdd).not.toHaveBeenCalled()
    fireEvent.press(screen.getByRole('button', {name: 'Clear'}))
    expect(onChangeText).toHaveBeenLastCalledWith('')
  })
})

// The canonical query module exposes the same original mock.
jest.mock('#/components/Autocomplete/AutocompleteQuery', () =>
  jest.requireMock('#/components/Autocomplete'),
)
