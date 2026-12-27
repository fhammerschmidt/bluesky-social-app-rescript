import {
  createContext as mockCreateContext,
  type ReactElement,
  useContext as mockUseContext,
} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {MyLists} from './MyLists'

type Props = Parameters<typeof MyLists>[0]
type View = {uri: string; name: string; unknown: symbol}
type Item = View | {_reactKey: string} | null | undefined
type RefreshProps = {
  refreshing: boolean
  onRefresh: () => Promise<void>
  tintColor: string
  titleColor: string
}
type ListProps = {
  testID?: string
  data: Item[]
  keyExtractor: (item: Item) => string
  renderItem: (p: {item: Item; index: number}) => ReactElement
  refreshing?: boolean
  onRefresh?: () => Promise<void>
  refreshControl?: ReactElement
  contentContainerStyle: unknown
  removeClippedSubviews: boolean
  desktopFixedHeight?: boolean
  sideBorders?: boolean
}
const mockA: View = {uri: 'at://a', name: 'A', unknown: Symbol('a')}
const mockB: View = {uri: 'at://b', name: 'B', unknown: Symbol('b')}
const mockLists = [mockA, mockB]
const mockTrace: unknown[][] = []
const mockRefetch = jest.fn((): Promise<unknown> => Promise.resolve())
const mockQueryCall = jest.fn((_filter: Props['filter']) => {})
const mockLog = jest.fn((...args: unknown[]) =>
  mockTrace.push(['log', ...args]),
)
const mockList = jest.fn((_p: ListProps) => {})
const mockFlat = jest.fn((_p: ListProps) => {})
const mockRefresh = jest.fn((_p: RefreshProps) => {})
const mockCard = jest.fn((_p: {view: unknown}) => {})
const mockError = jest.fn(
  (_p: {message: string; onPressTryAgain: () => Promise<void>}) => {},
)
const mockContent = {padding: 12}
const mockTheme = {
  atoms: {
    text_contrast_medium: {color: 'medium'},
    border_contrast_low: {borderColor: 'low'},
  },
}
const mockModeration = {}
const mockDefaults = {
  data: mockLists as View[] | null | undefined,
  isFetching: false,
  isFetched: true,
  isError: false,
  error: null as unknown,
  refetch: mockRefetch,
}
const mockContext = mockCreateContext<{
  query: typeof mockDefaults
  moderation: object | null | undefined
  renderRows: boolean
}>({
  query: mockDefaults,
  moderation: mockModeration,
  renderRows: true,
})
jest.mock('react-native', () => {
  const actual = jest.requireActual<object>('react-native')
  return Object.defineProperties(
    {},
    {
      ...Object.getOwnPropertyDescriptors(actual),
      FlatList: {
        enumerable: true,
        value: (p: ListProps) => {
          'use no memo'
          mockFlat(p)
          const {renderRows} = mockUseContext(mockContext)
          return (
            <MockView>
              {p.refreshControl}
              {renderRows &&
                p.data.map((item, index) => (
                  <MockView key={p.keyExtractor(item)}>
                    {p.renderItem({item, index})}
                  </MockView>
                ))}
            </MockView>
          )
        },
      },
      RefreshControl: {
        enumerable: true,
        value: (p: RefreshProps) => {
          'use no memo'
          mockRefresh(p)
          return null
        },
      },
      ActivityIndicator: {
        enumerable: true,
        value: () => <MockText>loading</MockText>,
      },
    },
  )
})
jest.mock('#/view/com/util/List', () => ({
  List: (p: ListProps) => {
    'use no memo'
    mockList(p)
    const {renderRows} = mockUseContext(mockContext)
    return (
      <MockView>
        {renderRows &&
          p.data.map((item, index) => (
            <MockView key={p.keyExtractor(item)}>
              {p.renderItem({item, index})}
            </MockView>
          ))}
      </MockView>
    )
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
}))
jest.mock('#/lib/hooks/usePalette', () => ({
  usePalette: () => ({colors: {text: 'palette-text'}}),
}))
jest.mock('#/lib/styles', () => ({
  get s() {
    return {contentContainer: mockContent}
  },
}))
jest.mock('#/logger', () => ({
  logger: {error: (...args: unknown[]) => mockLog(...args)},
}))
jest.mock('#/lib/strings/errors', () => ({
  cleanError: (error: unknown) => (error ? 'cleaned' : ''),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockUseContext(mockContext).moderation,
}))
jest.mock('#/state/queries/myListsQueries', () => ({
  useMyListsQuery: (filter: Props['filter']) => {
    mockQueryCall(filter)
    return mockUseContext(mockContext).query
  },
}))
jest.mock('#/view/com/util/error/ErrorMessage', () => ({
  ErrorMessage: (p: Parameters<typeof mockError>[0]) => {
    mockError(p)
    return <MockText>{p.message}</MockText>
  },
}))
jest.mock('#/components/ListCard', () => ({
  Default: (p: {view: unknown}) => {
    mockCard(p)
    return <MockText>list card</MockText>
  },
}))
jest.mock('#/components/icons/SvgIconBulletList', () => ({
  BulletList_Stroke1_Corner0_Rounded: () => <MockText>list icon</MockText>,
}))
jest.mock('#/components/Typography', () => ({
  Text: (p: {children: ReactElement}) => <MockText>{p.children}</MockText>,
}))

const context = (
  query = mockDefaults,
  moderation: object | null | undefined = mockModeration,
  renderRows = true,
) => ({query, moderation, renderRows})
const element = (props: Props = {filter: 'curate'}, ctx = context()) => (
  <I18nProvider i18n={i18n}>
    <mockContext.Provider value={ctx}>
      <MyLists {...props} />
    </mockContext.Provider>
  </I18nProvider>
)
const lastList = () => mockList.mock.lastCall![0]
const lastFlat = () => mockFlat.mock.lastCall![0]

beforeEach(() => {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockRefetch.mockResolvedValue(undefined)
  i18n.load({en, de})
  i18n.activate('en')
})

test('raw list records and custom/default rendering, app list props and exact native inline control', async () => {
  const mockRender = jest.fn(
    (
      _item: NonNullable<Props['renderItem']> extends (
        list: infer T,
        index: number,
      ) => ReactElement
        ? T
        : never,
      _index: number,
    ) => <MockText>custom</MockText>,
  )
  const rendered = await renderAsync(
    element({filter: 'curate', testID: 'lists', renderItem: mockRender}),
  )
  const p = lastList()
  expect(mockQueryCall).toHaveBeenLastCalledWith('curate')
  expect(p.testID).toBe('lists-flatlist')
  expect(p.data.map(p.keyExtractor)).toEqual(['at://a', 'at://b'])
  expect(p.data[0]).toBe(mockA)
  expect(p.data[1]).toBe(mockB)
  expect(mockRender.mock.calls[0]?.[0]).toBe(mockA)
  expect(mockRender.mock.calls[1]?.[0]).toBe(mockB)
  expect(mockRender.mock.calls.map(([, i]) => i)).toEqual([0, 1])
  expect(p.desktopFixedHeight).toBe(true)
  expect(p.sideBorders).toBe(false)
  expect(p.removeClippedSubviews).toBe(true)
  expect(p.contentContainerStyle).toEqual([mockContent])
  expect(mockCard).not.toHaveBeenCalled()
  await rendered.rerenderAsync(
    element({filter: 'mod', inline: true, testID: ''}),
  )
  expect(lastFlat().testID).toBeUndefined()
  expect(lastFlat().data[0]).toBe(mockA)
  expect(lastFlat().contentContainerStyle).toEqual([mockContent])
  expect(lastFlat().removeClippedSubviews).toBe(true)
  expect(mockCard.mock.calls[0]?.[0].view).toBe(mockA)
  expect(mockRefresh.mock.lastCall?.[0]).toMatchObject({
    refreshing: false,
    tintColor: 'palette-text',
    titleColor: 'palette-text',
  })
  await rendered.unmountAsync()
})

test.each([
  ['curate', 'Lists allow you to see content from your favorite people.'],
  ['mod', 'Public, sharable lists of users to mute or block in bulk.'],
  ['all', 'You have no lists.'],
  ['all-including-subscribed', 'You have no lists.'],
] as const)(
  'empty text for %s and exact error/loading/empty sentinel identity',
  async (filter, emptyText) => {
    const query = {
      ...mockDefaults,
      data: [],
      isError: true,
      error: new Error('bad'),
    }
    const rendered = await renderAsync(element({filter}, context(query)))
    expect(lastList().data.map(lastList().keyExtractor)).toEqual([
      '__error__',
      '__empty__',
    ])
    expect(lastList().data).toEqual([
      {_reactKey: '__error__'},
      {_reactKey: '__empty__'},
    ])
    const [err, empty] = lastList().data
    expect(rendered.getByText('cleaned')).toBeTruthy()
    expect(rendered.getByText(emptyText)).toBeTruthy()
    expect(mockError.mock.lastCall?.[0].onPressTryAgain).toBe(
      lastList().onRefresh,
    )
    await rendered.rerenderAsync(
      element(
        {filter},
        context({...query, isFetching: true, isFetched: false}, null),
      ),
    )
    expect(lastList().data).toEqual([{_reactKey: '__loading__'}])
    const loading = lastList().data[0]
    expect(rendered.getByText('loading')).toBeTruthy()
    await rendered.rerenderAsync(element({filter}, context(query, null)))
    expect(lastList().data[0]).toBe(err)
    expect(lastList().data[1]).toBe(loading)
    await rendered.rerenderAsync(element({filter}, context(query)))
    expect(lastList().data[0]).toBe(err)
    expect(lastList().data[1]).toBe(empty)
    await rendered.unmountAsync()
  },
)

test('native refresh retains raw rejection identity and refreshing order', async () => {
  const raw = {reason: Symbol('raw')}
  let reject!: (v: unknown) => void
  mockRefetch.mockImplementationOnce(
    () =>
      new Promise((_resolve, r) => {
        reject = r
      }),
  )
  const rendered = await renderAsync(element({filter: 'curate', inline: true}))
  let pending: Promise<void> | undefined
  await act(async () => {
    pending = mockRefresh.mock.lastCall?.[0].onRefresh()
    await Promise.resolve()
  })
  expect(mockRefresh.mock.lastCall?.[0].refreshing).toBe(true)
  await act(async () => {
    reject(raw)
    await pending
  })
  expect(mockRefresh.mock.lastCall?.[0].refreshing).toBe(false)
  expect(mockLog.mock.lastCall?.[0]).toBe('Failed to refresh lists')
  expect((mockLog.mock.lastCall?.[1] as {message: unknown}).message).toBe(raw)
  await rendered.unmountAsync()
})

test.each([undefined, null])(
  'preserves original raw absent data concatenation and key failure for %p in fetched+fetching state',
  async data => {
    const rendered = await renderAsync(
      element(
        {filter: 'all'},
        context(
          {...mockDefaults, data, isFetching: true, isFetched: true},
          mockModeration,
          false,
        ),
      ),
    )
    expect(lastList().data).toEqual([data])
    expect(() => lastList().keyExtractor(lastList().data[0])).toThrow(TypeError)
    await rendered.unmountAsync()
  },
)
