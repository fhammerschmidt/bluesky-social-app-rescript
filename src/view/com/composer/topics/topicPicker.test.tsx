import {
  createContext,
  createElement as mockCreateElement,
  type PropsWithChildren,
  useContext as mockUseContext,
  useEffect,
} from 'react'
import {
  Keyboard,
  Pressable as MockPressable,
  Text as MockText,
  TextInput as MockInput,
  View as MockView,
} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type DialogControlProps} from '#/components/Dialog'
import {type app} from '#/lexicons'
import {
  getRecentTopics,
  rememberPublishedTopics,
  useRecentTopic,
} from './recentTopics'
import {TopicButton} from './TopicButton'

type Topic = app.bsky.feed.searchTopics.$OutputBody['topics'][number]
type Query = {
  data?: Topic[]
  isFetching: boolean
  isError: boolean
  isPending: boolean
  refetch: () => Promise<unknown>
}
type QueryOptions = {limit?: number; staleTime?: number}
const mockRefetch = jest.fn(() => Promise.resolve(undefined))
const mockQueries = createContext<Record<string, Query>>({})
const mockQuery = jest.fn(
  (_q: string, _enabled: boolean, _opts?: QueryOptions) => {},
)
const mockEvents: string[] = []
let mockNative = false
const mockOpen = jest.fn(() => {
  mockEvents.push('open')
})
const mockClose = jest.fn((_cb?: () => void) => {
  mockEvents.push('close')
})
const mockControl: DialogControlProps = {
  id: 'topic',
  ref: {current: null},
  open: mockOpen,
  close: mockClose,
}
const mockOuter = jest.fn(
  (_props: {
    control: DialogControlProps
    onOpen: () => void
    onClose: () => void
    nativeOptions: {fullHeight: boolean}
  }) => {},
)
const mockRead = jest.fn(
  (_key: [string, string]): string[] | undefined => undefined,
)
const mockWrite = jest.fn((_key: [string, string], _value: string[]) => {})
const mockSelect = jest.fn((_value?: string) => {})
const mockButton = jest.fn(
  (_props: {
    testID?: string
    label: string
    disabled?: boolean
    onPress: () => void
  }) => {},
)
const mockTheme = {
  atoms: {
    text_contrast_medium: {color: 'gray'},
    text_contrast_high: {color: 'black'},
    text_contrast_low: {color: 'silver'},
    bg: {backgroundColor: 'white'},
    bg_contrast_50: {backgroundColor: 'gray'},
    border_contrast_low: {borderColor: 'silver'},
    text: {color: 'black'},
  },
  palette: {contrast_500: 'gray'},
}
const mockInteraction = {hovered: false, pressed: false, focused: false}
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/alf', () => ({
  atoms: {},
  useTheme: () => mockTheme,
  native: (s: unknown) => (mockNative ? s : undefined),
  web: (s: unknown) => (mockNative ? undefined : s),
}))
jest.mock('#/storage', () => ({
  account: {
    get: (key: [string, string]) => mockRead(key),
    set: (key: [string, string], v: string[]) => mockWrite(key, v),
  },
}))
jest.mock('#/state/queries/search-topics', () => ({
  useSearchTopicsQuery: (q: string, enabled: boolean, opts?: QueryOptions) => {
    mockQuery(q, enabled, opts)
    const result = mockUseContext(mockQueries)[q]
    return (
      result ?? {
        data: undefined,
        isFetching: false,
        isError: false,
        isPending: false,
        refetch: mockRefetch,
      }
    )
  },
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => mockControl,
  Outer: (props: PropsWithChildren<Parameters<typeof mockOuter>[0]>) => {
    mockOuter(props)
    return props.children
  },
  Handle: () => null,
  Close: () => null,
  ScrollableInner: ({
    header,
    children,
  }: PropsWithChildren<{header: React.ReactNode}>) =>
    mockCreateElement(MockView, null, header, children),
  Input: (props: React.ComponentProps<typeof MockInput> & {label: string}) =>
    mockCreateElement(MockInput, {...props, accessibilityLabel: props.label}),
}))
jest.mock('#/components/Button', () => ({
  Button: (
    props: Omit<
      React.PropsWithChildren<Parameters<typeof mockButton>[0]>,
      'children'
    > & {
      children?:
        | React.ReactNode
        | ((interaction: typeof mockInteraction) => React.ReactNode)
    },
  ) => {
    mockButton(props)
    return mockCreateElement(
      MockPressable,
      {
        testID: props.testID,
        accessibilityLabel: props.label,
        disabled: props.disabled,
        onPress: props.onPress,
      },
      typeof props.children === 'function'
        ? props.children(mockInteraction)
        : props.children,
    )
  },
  ButtonText: ({children}: PropsWithChildren) =>
    mockCreateElement(MockText, null, children),
}))
jest.mock('#/components/Typography', () => ({Text: MockText, H2: MockText}))
jest.mock('#/components/forms/TextField', () => ({
  Root: ({children}: PropsWithChildren) => children,
  Icon: () => null,
}))
jest.mock('#/components/Pressable', () => ({
  Pressable: ({
    children,
    accessibilityLabel,
    onPress,
  }: PropsWithChildren<{accessibilityLabel: string; onPress: () => void}>) =>
    mockCreateElement(MockPressable, {accessibilityLabel, onPress}, children),
}))
const record = (value: string, postCount = 1, postCountWindow = 0): Topic => ({
  value,
  postCount,
  postCountWindow,
})
const result = (data?: Topic[], extra: Partial<Query> = {}): Query => ({
  data,
  isFetching: false,
  isPending: false,
  isError: false,
  refetch: mockRefetch,
  ...extra,
})
const did = 'did:plc:a'
const defaultQueries = {
  '': result([record('Café', 4), record('Other', 4, 1), record('More', 2345)]),
  Café: result([record('Café', 4)]),
}
function wrap(
  children: React.ReactNode,
  queries: Record<string, Query> = defaultQueries,
) {
  return (
    <I18nProvider i18n={i18n}>
      <mockQueries.Provider value={queries}>{children}</mockQueries.Provider>
    </I18nProvider>
  )
}
function button(value?: string, disabled = false) {
  return (
    <TopicButton
      did={did}
      value={value}
      disabled={disabled}
      onSelect={mockSelect}
    />
  )
}
function outer() {
  const p = mockOuter.mock.lastCall?.[0]
  if (!p) throw new Error('test outer')
  return p
}
beforeEach(() => {
  jest.clearAllMocks()
  mockRead.mockReset()
  mockNative = false
  mockEvents.length = 0
  i18n.load('en', en)
  i18n.load('de', de)
  i18n.activate('en')
})
afterEach(() => {
  jest.restoreAllMocks()
  jest.useRealTimers()
})

it('preserves storage key, first spelling and recency/dedup/truncation', () => {
  expect(getRecentTopics(did)).toEqual([])
  expect(mockRead).toHaveBeenLastCalledWith([did, 'recentPostTopics'])
  const old = ['Café', 'Other', 'Another', 'Ignored']
  mockRead.mockReturnValue(old)
  expect(getRecentTopics(did)).toEqual(old.slice(0, 3))
  rememberPublishedTopics(did, [])
  expect(mockWrite).not.toHaveBeenCalled()
  rememberPublishedTopics(did, ['Café', 'CAFÉ', 'Fresh'])
  expect(mockWrite).toHaveBeenLastCalledWith(
    [did, 'recentPostTopics'],
    ['Café', 'Fresh', 'Other'],
  )
  expect(old).toEqual(['Café', 'Other', 'Another', 'Ignored'])
})

it('keeps canonical lookup and raw topic object, fetching and error boundaries', async () => {
  const canonical = record('Café', 5),
    queries = {café: result([record('Not this'), canonical])}
  // The actual hook is invoked through the real React renderer and a context query.
  const observe = jest.fn((_topic: Topic | undefined) => {})
  function Probe() {
    const seen = useRecentTopic('café')
    useEffect(() => {
      observe(seen)
    }, [seen])
    return null
  }
  const r = await renderAsync(wrap(<Probe />, queries))
  expect(observe.mock.lastCall?.[0]).toBe(canonical)
  expect(mockQuery).toHaveBeenLastCalledWith('café', true, {
    limit: 100,
    staleTime: 0,
  })
  await r.rerenderAsync(
    wrap(<Probe />, {café: result([canonical], {isFetching: true})}),
  )
  expect(observe.mock.lastCall?.[0]).toBeUndefined()
  await r.rerenderAsync(
    wrap(<Probe />, {café: result([canonical], {isError: true})}),
  )
  expect(observe.mock.lastCall?.[0]).toBeUndefined()
  await r.rerenderAsync(wrap(<Probe />, {café: result([record('other')])}))
  expect(observe.mock.lastCall?.[0]).toBeUndefined()
})

it('preserves lazy recents, suggested dedup, singular/plural count, native dialog and deferred choice', async () => {
  mockNative = true
  mockRead.mockReturnValue(['Café'])
  jest.spyOn(Keyboard, 'dismiss').mockImplementation(() => {
    mockEvents.push('dismiss')
  })
  const r = await renderAsync(wrap(button()))
  expect(mockRead).not.toHaveBeenCalled()
  expect(r.getByTestId('composerTopicButton').props.accessibilityLabel).toBe(
    'Add topic',
  )
  fireEvent.press(r.getByTestId('composerTopicButton'))
  expect(mockEvents).toEqual(['dismiss', 'open'])
  expect(outer().nativeOptions.fullHeight).toBe(true)
  act(() => outer().onOpen())
  expect(mockRead).toHaveBeenCalledTimes(1)
  expect(r.getByText('Recent topics')).toBeTruthy()
  expect(r.getByText('Suggested topics')).toBeTruthy()
  expect(r.getAllByText('Café')).toHaveLength(1)
  expect(r.getByText('4 posts')).toBeTruthy()
  expect(r.getByText('1 recent post')).toBeTruthy()
  fireEvent.press(r.getByLabelText('Café, 4 posts'))
  expect(mockSelect).not.toHaveBeenCalled()
  const afterClose = mockClose.mock.lastCall?.[0]
  if (!afterClose) throw new Error('test close callback')
  act(() => afterClose())
  expect(mockSelect).toHaveBeenLastCalledWith('Café')
  act(() => outer().onClose())
  expect(r.queryByTestId('composerTopicSearchInput')).toBeNull()
})

it('preserves actual 250ms debounce, validator, create/duplicate boundary, errors/refetch and removal', async () => {
  jest.useFakeTimers()
  const queries = {
    '': result([]),
    New: result([]),
    café: result([record('Café', 3)]),
    Oops: result(undefined, {isError: true}),
  }
  const r = await renderAsync(wrap(button('Old'), queries))
  expect(r.getByTestId('composerTopicButton').props.accessibilityLabel).toBe(
    'Change topic: Old',
  )
  fireEvent.press(r.getByTestId('composerTopicButton'))
  act(() => outer().onOpen())
  fireEvent.changeText(r.getByTestId('composerTopicSearchInput'), '  New  ')
  expect(mockQuery).toHaveBeenLastCalledWith('New', false, undefined)
  expect(r.getByLabelText('Loading topics')).toBeTruthy()
  act(() => jest.advanceTimersByTime(249))
  expect(r.queryByText('Create new topic')).toBeNull()
  act(() => jest.advanceTimersByTime(1))
  expect(mockQuery).toHaveBeenLastCalledWith('New', true, undefined)
  expect(r.getByText('Create new topic')).toBeTruthy()
  fireEvent.press(r.getByLabelText('New, Create new topic'))
  let afterClose = mockClose.mock.lastCall?.[0]
  if (!afterClose) throw new Error('test close callback')
  act(() => afterClose?.())
  expect(mockSelect).toHaveBeenLastCalledWith('New')
  fireEvent.changeText(r.getByTestId('composerTopicSearchInput'), 'café')
  act(() => jest.advanceTimersByTime(250))
  expect(r.queryByText('Create new topic')).toBeNull()
  expect(r.getByLabelText('Café, 3 posts')).toBeTruthy()
  fireEvent.changeText(
    r.getByTestId('composerTopicSearchInput'),
    'x'.repeat(101),
  )
  act(() => jest.advanceTimersByTime(250))
  expect(r.getByText('Enter a shorter topic name.')).toBeTruthy()
  expect(mockQuery).toHaveBeenLastCalledWith('x'.repeat(101), false, undefined)
  fireEvent.changeText(r.getByTestId('composerTopicSearchInput'), 'Oops')
  act(() => jest.advanceTimersByTime(250))
  expect(r.getByText('Couldn’t load topics.')).toBeTruthy()
  fireEvent.press(r.getByLabelText('Try again'))
  expect(mockRefetch).toHaveBeenCalledTimes(1)
  fireEvent.press(r.getByTestId('removeComposerTopicButton'))
  afterClose = mockClose.mock.lastCall?.[0]
  if (!afterClose) throw new Error('test remove callback')
  act(() => afterClose?.())
  expect(mockSelect.mock.lastCall?.[0]).toBeUndefined()
})

it('preserves disabled button and German provider with global plural localization', async () => {
  i18n.activate('de')
  const r = await renderAsync(
    wrap(button(undefined, true), {'': result([record('Beispiel', 2, 1)])}),
  )
  expect(
    r.getByTestId('composerTopicButton').props.accessibilityState,
  ).toMatchObject({disabled: true})
  expect(mockButton.mock.lastCall?.[0].disabled).toBe(true)
  act(() => outer().onOpen())
  const translated = i18n._.bind(i18n)
  expect(
    r.getByText(
      translated({
        id: 'MZ67mg',
        message:
          '{count, plural, one {{formatted} recent post} other {{formatted} recent posts}}',
        values: {count: 1, formatted: '1'},
      }),
    ),
  ).toBeTruthy()
})
