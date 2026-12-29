import {
  createContext,
  createElement as mockCreateElement,
  type PropsWithChildren,
  type ReactNode,
  useContext as mockUseContext,
  useLayoutEffect as mockUseLayoutEffect,
} from 'react'
import {
  Platform,
  Pressable as MockPressable,
  Text as MockText,
  TextInput as MockTextInput,
  View as MockView,
} from 'react-native'
import {i18n as globalI18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type DialogControlProps} from '#/components/Dialog'
import {GIF_CATEGORIES} from './components/GifCategoryPills'
import {GifPickerGrid} from './components/GifPickerGrid'
import {GifPickerDialog} from './GifPickerDialog'
import {type Gif} from './types'
import {gifPreviewUrl, klipyUrlToBskyGifUrl} from './utils'
function gif(
  id: string,
  width = 100,
  height = 100,
  url = 'https://media.tenor.com/a.gif',
): Gif {
  const media = {
    url,
    dims: [width, height] as [number, number],
    duration: 1,
    size: 100,
  }
  return {
    id,
    title: `GIF ${id}`,
    created: 1,
    hasaudio: false,
    media_formats: {preview: media, gif: media, tinygif: media},
    tags: [],
    content_description: '',
    itemurl: url,
    hascaption: false,
    flags: '',
    url,
  }
}
const first = gif('a', 100, 200)
const second = gif('b', 200, 100, 'https://static.klipy.com/b.gif')
const third = gif('c', 0, 0, 'https://other.invalid/c.gif')
const duplicate = gif('a', 50, 50)
const recent = gif('r')
type Data = {
  pages?: Array<{results: Gif[]}>
  recents?: Gif[]
  gtMobile?: boolean
  isPending?: boolean
  isError?: boolean
  error?: unknown
  isFetchingNextPage?: boolean
  hasNextPage?: boolean
  boundaryError?: unknown
}
const mockData = createContext<Data>({})
const mockEvents: unknown[] = []
const mockQuery = jest.fn((_query: string, _options: {enabled: boolean}) => {})
const mockFocus = jest.fn()
const mockScroll = jest.fn((_options: unknown) => {})
const mockFetch = jest.fn(() => Promise.resolve('next'))
const mockRefetch = jest.fn(() => Promise.resolve('retry'))
const mockClose = jest.fn((callback?: () => void) => {
  mockEvents.push(['close', callback])
})
const mockSelect = jest.fn((gif: Gif) => {
  mockEvents.push(['select', gif])
})
const mockAddRecent = jest.fn((gif: Gif) => {
  mockEvents.push(['recent', gif])
})
const mockMetric = jest.fn((name: string, props: unknown) => {
  mockEvents.push(['metric', name, props])
})
const mockDebug = jest.fn((_message: string) => {})
const mockControl: DialogControlProps = {
  id: 'gif',
  ref: {current: null},
  open: jest.fn(),
  close: mockClose,
}
const mockOuter = jest.fn((_props: unknown) => {})
type ListProps = {
  ref: {current: unknown} | null
  data: Gif[][][]
  renderItem: (input: {item: Gif[][]}) => ReactNode
  ListHeaderComponent: ReactNode
  ListFooterComponent?: ReactNode
  onEndReached: () => void
  keyExtractor: (item: Gif[][], index: number) => string
  keyboardDismissMode: string
  onEndReachedThreshold: number
  stickyHeaderIndices: number[]
}
const mockList = jest.fn((_props: ListProps) => {})
const mockImage = jest.fn(
  (_props: {
    source: {uri: string}
    style: Array<unknown>
    cachePolicy: string
    contentFit: string
    accessibilityLabel: string
    accessibilityHint: string
    accessibilityIgnoresInvertColors: boolean
  }) => {},
)
const mockButton = jest.fn(
  (_props: {
    label: string
    onPress: () => void
    children: ReactNode | ((input: {pressed: boolean}) => ReactNode)
    color?: string
    'aria-current'?: string
  }) => {},
)
const mockErrorScreen = jest.fn(
  (_props: {title: string; message: string; details?: string}) => {},
)
const mockTheme = {
  atoms: {
    bg: {backgroundColor: '#fff'},
    bg_contrast_25: {backgroundColor: '#eee'},
    text_contrast_low: {color: '#aaa'},
    border_contrast_low: {borderColor: '#bbb'},
    text_contrast_medium: {color: '#777'},
  },
}
let mockWeb = false
let mockPressed = false
jest.mock('#/alf', () => ({
  atoms: {},
  useTheme: () => mockTheme,
  useBreakpoints: () => ({
    gtMobile: !!mockUseContext(mockData).gtMobile,
    gtTablet: false,
  }),
  native: (p: unknown) => (mockWeb ? undefined : p),
  web: (p: unknown) => (mockWeb ? p : undefined),
  ios: (p: unknown) => (mockWeb ? undefined : p),
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: (name: string, props: unknown) => mockMetric(name, props),
  }),
}))
jest.mock('#/logger', () => ({
  logger: {debug: (message: string) => mockDebug(message)},
}))
jest.mock('#/features/gifPicker/hooks/useGifPickerData', () => ({
  useGifPickerData: (query: string, options: {enabled: boolean}) => {
    mockQuery(query, options)
    const {pages, isPending, isError, error, isFetchingNextPage, hasNextPage} =
      mockUseContext(mockData)
    return {
      data: pages ? {pages} : undefined,
      fetchNextPage: mockFetch,
      refetch: mockRefetch,
      isPending: !!isPending,
      isError: !!isError,
      error: error ?? null,
      isFetchingNextPage: !!isFetchingNextPage,
      hasNextPage: !!hasNextPage,
      isSearching: query.length > 0,
    }
  },
}))
jest.mock('#/features/gifPicker/hooks/useRecentGifs', () => ({
  useRecentGifs: () => {
    const {recents} = mockUseContext(mockData)
    return {
      getRecents: () => recents ?? [],
      addRecent: mockAddRecent,
      hasRecents: !!recents?.length,
    }
  },
}))
jest.mock('#/components/Dialog', () => ({
  Outer: (props: PropsWithChildren) => {
    mockOuter(props)
    return props.children
  },
  Handle: () => null,
  Close: () => null,
  useDialogContext: () => mockControl,
  ScrollableInner: ({children}: PropsWithChildren) => children,
  InnerFlatList: (props: ListProps) => {
    mockList(props)
    mockUseLayoutEffect(() => {
      if (props.ref) {
        props.ref.current = {scrollToOffset: mockScroll}
        return () => {
          if (props.ref) props.ref.current = null
        }
      }
    }, [props.ref])
    return mockCreateElement(
      MockView,
      null,
      props.ListHeaderComponent,
      props.data.map((item, index) =>
        mockCreateElement(
          MockView,
          {key: props.keyExtractor(item, index)},
          props.renderItem({item}),
        ),
      ),
      props.ListFooterComponent,
    )
  },
}))
jest.mock('#/view/com/util/ErrorBoundary', () => ({
  ErrorBoundary: ({
    renderError,
    children,
  }: PropsWithChildren<{renderError: (error: unknown) => ReactNode}>) => {
    const {boundaryError} = mockUseContext(mockData)
    return boundaryError ? renderError(boundaryError) : children
  },
}))
jest.mock('#/view/com/util/error/LegacyErrorScreen', () => {
  const mockComponentAlias = (props: Parameters<typeof mockErrorScreen>[0]) => {
    'use no memo'
    mockErrorScreen(props)
    return mockCreateElement(MockText, null, props.title)
  }
  return {ErrorScreen: mockComponentAlias, make: mockComponentAlias}
})
jest.mock('#/components/forms/TextField', () => ({
  Root: ({children}: PropsWithChildren) => children,
  Icon: () => null,
  Input: ({
    inputRef,
    label,
    ...props
  }: {
    inputRef: {current: unknown}
    label: string
    placeholder: string
    value: string
    onChangeText: (text: string) => void
    onKeyPress: (e: unknown) => void
  }) => {
    mockUseLayoutEffect(() => {
      inputRef.current = {focus: mockFocus}
      return () => {
        inputRef.current = null
      }
    }, [inputRef])
    return mockCreateElement(MockTextInput, {
      ...props,
      accessibilityLabel: label,
    })
  },
}))
jest.mock('#/components/Button', () => ({
  Button: (props: Parameters<typeof mockButton>[0]) => {
    mockButton(props)
    return mockCreateElement(
      MockPressable,
      {accessibilityLabel: props.label, onPress: props.onPress},
      typeof props.children === 'function'
        ? props.children({pressed: mockPressed})
        : props.children,
    )
  },
  ButtonIcon: () => null,
  ButtonText: ({children}: PropsWithChildren) =>
    mockCreateElement(MockText, null, children),
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/Loader', () => ({
  Loader: ({size}: {size: string}) =>
    mockCreateElement(MockText, null, `loading ${size}`),
}))
jest.mock('#/components/Error', () => {
  const mockComponentAlias = ({
    title,
    message,
    onRetry,
    onGoBack,
  }: {
    title: string
    message: string
    onRetry?: () => unknown
    onGoBack?: () => void
  }) =>
    mockCreateElement(
      MockView,
      null,
      mockCreateElement(MockText, null, title),
      mockCreateElement(MockText, null, message),
      mockCreateElement(MockPressable, {
        accessibilityLabel: 'retry error',
        onPress: onRetry,
      }),
      mockCreateElement(MockPressable, {
        accessibilityLabel: 'go back',
        onPress: onGoBack,
      }),
    )
  return {Error: mockComponentAlias, make: mockComponentAlias}
})
jest.mock('#/view/com/util/EmptyState', () => {
  const mockComponentAlias = ({message}: {message: string}) =>
    mockCreateElement(MockText, null, message)
  return {EmptyState: mockComponentAlias, make: mockComponentAlias}
})
jest.mock('#/view/com/util/Views', () => {
  const centeredView = ({children}: PropsWithChildren) => children
  return {CenteredView: centeredView, Centered$make: centeredView}
})
jest.mock('expo-image', () => ({
  Image: (props: Parameters<typeof mockImage>[0]) => {
    mockImage(props)
    return mockCreateElement(MockText, null, props.accessibilityLabel)
  },
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function wrap(data: Data, child: ReactNode) {
  return (
    <I18nProvider i18n={i18n}>
      <mockData.Provider value={data}>{child}</mockData.Provider>
    </I18nProvider>
  )
}
const dialog = () => (
  <GifPickerDialog control={mockControl} onSelectGif={mockSelect} />
)
const currentList = () => mockList.mock.lastCall?.[0]
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockWeb = false
  mockPressed = false
  i18n.activate('en')
  globalI18n.load({en, de})
  globalI18n.activate('en')
})
afterEach(() => {
  jest.useRealTimers()
})

test('dialog uses throttled query, immediate clear, category/recents, pagination and deferred selection identity', async () => {
  jest.useFakeTimers()
  const data = {
    pages: [{results: [first, second]}, {results: [duplicate, third]}],
    recents: [recent],
    hasNextPage: true,
  }
  const result = await renderAsync(wrap(data, dialog()))
  expect(mockQuery.mock.lastCall).toEqual(['', {enabled: true}])
  expect(mockOuter.mock.lastCall?.[0]).toMatchObject({
    nativeOptions: {bottomInset: 0, cornerRadius: undefined, fullHeight: true},
  })
  expect(currentList()?.data.flat(2)).toEqual(
    expect.arrayContaining([first, second, third]),
  )
  expect(currentList()?.data.flat(2)).toHaveLength(3)
  expect(
    currentList()
      ?.data.flat(2)
      .find(item => item.id === 'a'),
  ).toBe(first)
  expect(mockScroll).toHaveBeenLastCalledWith({offset: 0, animated: false})
  const scrollCount = mockScroll.mock.calls.length
  fireEvent.changeText(result.getByPlaceholderText('Search KLIPY'), 'cat')
  expect(mockQuery.mock.lastCall).toEqual(['', {enabled: true}])
  expect(mockScroll.mock.calls).toHaveLength(scrollCount)
  expect(result.queryByLabelText('Recent GIFs')).toBeNull()
  act(() => jest.advanceTimersByTime(750))
  expect(mockQuery.mock.lastCall).toEqual(['cat', {enabled: true}])
  expect(mockScroll.mock.calls.length).toBeGreaterThan(scrollCount)
  fireEvent.press(result.getByLabelText('Clear GIF search'))
  expect(mockQuery.mock.lastCall).toEqual(['', {enabled: true}])
  expect(mockFocus).toHaveBeenCalled()
  fireEvent.press(result.getByLabelText('Love GIFs'))
  expect(mockQuery.mock.lastCall).toEqual(['love', {enabled: true}])
  expect(
    mockButton.mock.calls.findLast(([p]) => p.label === 'Love GIFs')?.[0][
      'aria-current'
    ],
  ).toBe('true')
  fireEvent.press(result.getByLabelText('Recent GIFs'))
  expect(mockQuery.mock.lastCall).toEqual(['', {enabled: false}])
  expect(currentList()?.data.flat(2)).toEqual([recent])
  act(() => currentList()?.onEndReached())
  expect(mockFetch).not.toHaveBeenCalled()
  fireEvent.press(result.getByLabelText('Trending GIFs'))
  act(() => currentList()?.onEndReached())
  expect(mockFetch).toHaveBeenCalledTimes(1)
  await result.rerenderAsync(
    wrap({...data, isFetchingNextPage: true}, dialog()),
  )
  act(() => currentList()?.onEndReached())
  expect(mockFetch).toHaveBeenCalledTimes(1)
  await result.rerenderAsync(
    wrap({...data, error: new Error('failed')}, dialog()),
  )
  act(() => currentList()?.onEndReached())
  expect(mockFetch).toHaveBeenCalledTimes(1)
  fireEvent.press(result.getByLabelText('Select GIF "GIF a"'))
  expect(mockEvents.slice(-3).map(event => (event as unknown[])[0])).toEqual([
    'metric',
    'recent',
    'close',
  ])
  expect(mockAddRecent.mock.lastCall?.[0]).toBe(first)
  expect(mockSelect).not.toHaveBeenCalled()
  act(() => mockClose.mock.lastCall?.[0]?.())
  expect(mockSelect.mock.lastCall?.[0]).toBe(first)
  fireEvent(result.getByPlaceholderText('Search KLIPY'), 'keyPress', {
    nativeEvent: {key: 'Escape'},
  })
  expect(mockClose.mock.lastCall).toEqual([])
})

test('masonry shortest column order, forward ref, responsive key, image properties and provider URL rewrites', async () => {
  const fourth = gif('d', 100, 100)
  const items = [first, second, third, fourth]
  const ref = {current: null}
  const child = (
    <GifPickerGrid
      ref={ref}
      items={items}
      header={<MockText>header</MockText>}
      hasData
      isFetchingNextPage={false}
      error={null}
      fetchNextPage={mockFetch}
      onEndReached={() => {}}
      onSelectGif={mockSelect}
    />
  )
  const result = await renderAsync(wrap({}, child))
  expect(currentList()?.data).toEqual([[[first], [second, third, fourth]]])
  expect(currentList()?.ref).toBe(ref)
  expect(currentList()?.keyExtractor([], 7)).toBe('masonry-7')
  expect(currentList()?.keyboardDismissMode).toBe(
    Platform.OS === 'web' ? 'none' : 'on-drag',
  )
  expect(result.getByText('header')).toBeTruthy()
  const image = mockImage.mock.calls.find(
    ([p]) => p.accessibilityLabel === first.title,
  )?.[0]
  expect(image?.source.uri).toBe('https://t.gifs.bsky.app/a.gif')
  expect(image?.style.at(-1)).toEqual({
    aspectRatio: 0.5,
    opacity: 1,
    transform: [{scale: 1}],
  })
  expect(image).toMatchObject({
    cachePolicy: 'none',
    contentFit: 'cover',
    accessibilityHint: '',
    accessibilityIgnoresInvertColors: true,
  })
  expect(
    mockImage.mock.calls.find(
      ([p]) => p.accessibilityLabel === second.title,
    )?.[0].source.uri,
  ).toBe('https://k.gifs.bsky.app/b.gif')
  expect(
    mockImage.mock.calls
      .find(([p]) => p.accessibilityLabel === third.title)?.[0]
      .style.at(-1),
  ).toMatchObject({aspectRatio: 1})
  mockPressed = true
  await result.rerenderAsync(wrap({gtMobile: true}, child))
  expect(currentList()?.data).toEqual([[[first], [second, fourth], [third]]])
  expect(
    mockImage.mock.calls
      .findLast(([p]) => p.accessibilityLabel === first.title)?.[0]
      .style.at(-1),
  ).toEqual({aspectRatio: 0.5, opacity: 0.85, transform: [{scale: 0.97}]})
  await result.unmountAsync()
  const webPlatform = jest.replaceProperty(Platform, 'OS', 'web')
  try {
    mockWeb = true
    await renderAsync(wrap({gtMobile: true}, child))
    expect(currentList()?.keyboardDismissMode).toBe('none')
  } finally {
    webPlatform.restore()
  }
  expect(gifPreviewUrl('https://other.invalid/unchanged?x=1')).toBe(
    'https://other.invalid/unchanged?x=1',
  )
  expect(gifPreviewUrl('not a url')).toBe('')
  expect(klipyUrlToBskyGifUrl('https://static.klipy.com/path')).toBe(
    'https://k.gifs.bsky.app/path',
  )
  expect(klipyUrlToBskyGifUrl('not a url')).toBe('')
  expect(mockDebug.mock.calls).toEqual([
    ['invalid url passed to gifPreviewUrl()'],
    ['invalid url passed to klipyUrlToBskyGifUrl()'],
  ])
})

test('empty, loading, error boundary, German labels and raw category descriptors', async () => {
  const result = await renderAsync(wrap({isPending: true}, dialog()))
  expect(result.getByText('loading xl')).toBeTruthy()
  expect(result.queryByLabelText('Recent GIFs')).toBeNull()
  expect(GIF_CATEGORIES.map(c => [c.id, c.searchterm])).toEqual([
    ['recents', null],
    ['trending', null],
    ['love', 'love'],
    ['happy', 'happy'],
    ['sad', 'cry'],
    ['party', 'congratulations'],
    ['yes', 'yes'],
  ])
  await result.rerenderAsync(
    wrap({isError: true, error: new Error('provider')}, dialog()),
  )
  expect(result.getByText('Couldn’t load GIFs')).toBeTruthy()
  fireEvent.press(result.getByLabelText('retry error'))
  expect(mockRefetch).toHaveBeenCalledTimes(1)
  await result.rerenderAsync(wrap({}, dialog()))
  expect(
    result.getByText('No GIFs to show right now. Try again in a moment.'),
  ).toBeTruthy()
  act(() => {
    i18n.activate('de')
    globalI18n.activate('de')
  })
  // React Compiler's original category memo keys are stable across an
  // in-place locale switch; retain those keys rather than silently changing
  // the interaction/benchmark behavior. A fresh mount uses the new locale.
  expect(result.getByLabelText('Trending GIFs')).toBeTruthy()
  const translate = i18n._.bind(i18n)
  const trending = GIF_CATEGORIES.find(c => c.id === 'trending')
  if (!trending) throw new Error('test category')
  const germanTrending = translate(trending.label)
  expect(germanTrending).not.toBe('Trending GIFs')
  await result.rerenderAsync(
    wrap(
      {},
      <GifPickerDialog
        key="fresh"
        control={mockControl}
        onSelectGif={mockSelect}
      />,
    ),
  )
  expect(result.getByLabelText(germanTrending)).toBeTruthy()
  act(() => {
    i18n.activate('en')
    globalI18n.activate('en')
  })
  await result.rerenderAsync(wrap({boundaryError: new Error('boom')}, dialog()))
  expect(mockErrorScreen.mock.lastCall?.[0]).toMatchObject({
    title: 'Oh no!',
    details: 'Error: boom',
  })
  fireEvent.press(result.getByLabelText('Close dialog'))
  expect(mockClose).toHaveBeenCalledTimes(1)
})
