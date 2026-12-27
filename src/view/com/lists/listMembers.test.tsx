import {createRef, type ReactElement, type ReactNode} from 'react'
import {Dimensions, Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {ListMembers} from './ListMembers'

type Item = {kind: string; _reactKey?: string; listItem?: typeof mockItem}
type ListProps = {
  testID?: string
  ref?: unknown
  data: Item[]
  keyExtractor: (item: Item) => string
  renderItem: (p: {item: Item}) => ReactElement | null
  ListHeaderComponent?: () => ReactElement
  ListFooterComponent: () => ReactElement | null
  refreshing: boolean
  onRefresh: () => void
  headerOffset: number
  contentContainerStyle: {minHeight: number}
  onScrolledDownChange: (v: boolean) => void
  onEndReached: () => void
  onEndReachedThreshold: number
  removeClippedSubviews: boolean
  desktopFixedHeight: boolean | number
}
type FooterProps = {
  hasNextPage: boolean
  error: string
  isFetchingNextPage: boolean
  onRetry: () => Promise<unknown>
  height: number
}
type EditProps = {
  testID: string
  label: string
  onPress: (event: {preventDefault: () => void}) => void
  children: ReactNode
}
const mockItem = {
  subject: {did: 'did:plc:a', handle: 'alice.test', extra: {x: 1}},
}
const mockOther = {
  subject: {did: 'did:plc:b', handle: 'bob.test', extra: {x: 2}},
}
const mockOwner = {did: 'did:plc:owner'}
const mockPage = {list: {creator: mockOwner}, items: [mockItem]}
const mockPages = {pages: [mockPage, {...mockPage, items: [mockOther]}]}
const mockTrace: unknown[][] = []
const mockLog = jest.fn((...args: unknown[]) =>
  mockTrace.push(['log', ...args]),
)
const mockRefetch = jest.fn((): Promise<unknown> => Promise.resolve())
const mockFetch = jest.fn((): Promise<unknown> => Promise.resolve())
const mockOpen = jest.fn(() => mockTrace.push(['open']))
const mockControl = {open: mockOpen}
const mockQueryCall = jest.fn((_list: string) => {})
const mockProfile = jest.fn((_p: {profile: unknown}) => {})
const mockError = jest.fn(
  (_p: {message: string; onPressTryAgain?: () => void}) => {},
)
const mockRetry = jest.fn((_p: {label: string; onPress: () => void}) => {})
const mockPlaceholder = jest.fn()
const mockFooter = jest.fn((_p: FooterProps) => {})
const mockEdit = jest.fn((_p: EditProps) => {})
const mockDialog = jest.fn((_p: {control: unknown; profile: unknown}) => {})
const mockList = jest.fn((_p: ListProps) => {})
let mockCurrentAccount: typeof mockOwner | null | undefined
let mockModeration: object | undefined
const mockQueryDefaults = {
  data: mockPages as typeof mockPages | undefined,
  isFetching: false,
  isFetched: true,
  isError: false,
  error: null as unknown,
  refetch: mockRefetch,
  fetchNextPage: mockFetch,
  hasNextPage: true,
  isFetchingNextPage: false,
}
let mockQuery = {...mockQueryDefaults}
const mockTheme = {atoms: {border_contrast_low: {borderColor: 'red'}}}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockCurrentAccount}),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModeration,
}))
jest.mock('#/state/queries/listMembersQueries', () => ({
  useListMembersQuery: (list: string) => {
    mockQueryCall(list)
    return mockQuery
  },
}))
jest.mock('#/components/Dialog', () => ({useDialogControl: () => mockControl}))
jest.mock('#/logger', () => ({
  logger: {error: (...args: unknown[]) => mockLog(...args)},
}))
jest.mock('#/lib/strings/errors', () => ({
  cleanError: (error: unknown) => (error ? 'cleaned' : ''),
}))
jest.mock('#/view/com/util/List', () => ({
  List: (p: ListProps) => {
    mockList(p)
    return (
      <MockView>
        {p.ListHeaderComponent?.()}
        {p.data.map(item => (
          <MockView key={p.keyExtractor(item)}>{p.renderItem({item})}</MockView>
        ))}
        {p.ListFooterComponent()}
      </MockView>
    )
  },
}))
jest.mock('#/components/Lists', () => {
  const component = (p: FooterProps) => {
    'use no memo'
    mockFooter(p)
    return <MockText>footer</MockText>
  }
  return {ListFooter: component, Footer$make: component}
})
jest.mock('#/components/ProfileCardMain', () => ({
  Link: (p: {profile: unknown; children: ReactNode}) => {
    mockProfile(p)
    return <MockView>{p.children}</MockView>
  },
  Outer: (p: {children: ReactNode}) => <MockView>{p.children}</MockView>,
  Header: (p: {children: ReactNode}) => <MockView>{p.children}</MockView>,
  Avatar: () => <MockText>avatar</MockText>,
  NameAndHandle: () => <MockText>name</MockText>,
  Labels: () => <MockText>labels</MockText>,
  Description: () => <MockText>description</MockText>,
}))
jest.mock('#/components/Button', () => ({
  Button: (p: EditProps) => {
    mockEdit(p)
    return <MockView>{p.children}</MockView>
  },
  ButtonText: (p: {children: ReactNode}) => <MockText>{p.children}</MockText>,
}))
jest.mock('#/view/com/util/error/ErrorMessage', () => ({
  ErrorMessage: (p: Parameters<typeof mockError>[0]) => {
    mockError(p)
    return <MockText>{p.message}</MockText>
  },
}))
jest.mock('#/view/com/util/LoadMoreRetryBtn', () => ({
  LoadMoreRetryBtn: (p: Parameters<typeof mockRetry>[0]) => {
    mockRetry(p)
    return <MockText>{p.label}</MockText>
  },
}))
jest.mock('#/view/com/util/LoadingPlaceholder', () => {
  const component = () => {
    'use no memo'
    mockPlaceholder()
    return <MockText>loading</MockText>
  }
  return {
    ProfileCardFeedLoadingPlaceholder: component,
    ProfileCardFeed$make: component,
  }
})
jest.mock('#/components/dialogs/lists/UserAddRemoveListsDialog', () => {
  const component = (p: Parameters<typeof mockDialog>[0]) => {
    'use no memo'
    mockDialog(p)
    return null
  }
  return {UserAddRemoveListsDialog: component, make: component}
})

const lastList = () => mockList.mock.lastCall![0]
const onScroll = jest.fn()
const onTryAgain = jest.fn()
const props: Parameters<typeof ListMembers>[0] = {
  list: 'at://list',
  testID: 'members',
  headerOffset: 12.5,
  desktopFixedHeightOffset: 42.5,
  scrollElRef: createRef(),
  onScrolledDownChange: onScroll,
  onPressTryAgain: onTryAgain,
  renderHeader: () => <MockText>header</MockText>,
  renderEmptyState: () => <MockText>empty</MockText>,
}
const element = (p = props) => (
  <I18nProvider i18n={i18n}>
    <ListMembers {...p} />
  </I18nProvider>
)

beforeEach(() => {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockCurrentAccount = mockOwner
  mockModeration = {}
  mockQuery = {...mockQueryDefaults}
  mockFetch.mockResolvedValue(undefined)
  mockRefetch.mockResolvedValue(undefined)
  i18n.load({en, de})
  i18n.activate('en')
})

test('renders original pages, props, ownership and edit identity', async () => {
  const rendered = await renderAsync(element())
  const p = lastList()
  expect(mockQueryCall).toHaveBeenLastCalledWith(props.list)
  expect(p.data.map(p.keyExtractor)).toEqual(['did:plc:a', 'did:plc:b'])
  expect(p.data[0]?.listItem).toBe(mockItem)
  expect(p.data[1]?.listItem).toBe(mockOther)
  expect(p.testID).toBe('members-flatlist')
  expect(p.ref === props.scrollElRef).toBe(true)
  expect(p.ListHeaderComponent).toBe(props.renderHeader)
  expect(p.onScrolledDownChange).toBe(onScroll)
  expect(p.headerOffset).toBe(12.5)
  expect(p.desktopFixedHeight).toBe(42.5)
  expect(p.contentContainerStyle.minHeight).toBe(
    Dimensions.get('window').height * 1.5,
  )
  expect(p.onEndReachedThreshold).toBe(0.6)
  expect(p.removeClippedSubviews).toBe(true)
  expect(mockFooter).toHaveBeenLastCalledWith({
    hasNextPage: true,
    error: '',
    isFetchingNextPage: false,
    onRetry: mockFetch,
    height: 192.5,
  })
  expect(mockProfile.mock.calls[0]?.[0].profile).toBe(mockItem.subject)
  expect(mockDialog.mock.lastCall?.[0].profile).toBeUndefined()
  expect(mockEdit.mock.calls.map(([p]) => p.testID)).toEqual([
    'user-alice.test-editBtn',
    'user-bob.test-editBtn',
  ])
  await act(async () => {
    mockEdit.mock.calls[1][0].onPress({
      preventDefault: () => mockTrace.push(['prevent']),
    })
    await Promise.resolve()
  })
  expect(mockTrace).toEqual([['prevent'], ['open']])
  expect(mockDialog.mock.lastCall?.[0].profile).toBe(mockOther.subject)
  expect(mockDialog.mock.lastCall?.[0].control).toBe(mockControl)
  await rendered.unmountAsync()
})

test.each([null, undefined, {did: 'did:plc:else'}])(
  'hides owner controls for %p and skips moderated rows without options',
  async account => {
    mockCurrentAccount = account
    const rendered = await renderAsync(element())
    expect(mockEdit).not.toHaveBeenCalled()
    expect(rendered.getAllByText('name')).toHaveLength(2)
    mockModeration = undefined
    await rendered.rerenderAsync(element())
    expect(lastList().data).toHaveLength(2)
    expect(rendered.queryAllByText('name')).toHaveLength(0)
    await rendered.unmountAsync()
  },
)

test('retains loading and empty/error sentinels, keys, header and footer gating', async () => {
  mockQuery = {
    ...mockQuery,
    data: undefined,
    isFetching: true,
    isFetched: false,
  }
  const defaultProps = {
    ...props,
    testID: '',
    headerOffset: undefined,
    desktopFixedHeightOffset: 0,
  }
  const rendered = await renderAsync(element(defaultProps))
  expect(lastList().data.map(lastList().keyExtractor)).toEqual(['__loading__'])
  const loading = lastList().data[0]
  expect(mockPlaceholder).toHaveBeenCalled()
  expect(lastList().testID).toBeUndefined()
  expect(lastList().headerOffset).toBe(0)
  expect(lastList().desktopFixedHeight).toBe(true)
  await rendered.rerenderAsync(element(defaultProps))
  expect(lastList().data[0]).toBe(loading)
  mockQuery = {
    ...mockQuery,
    isFetching: false,
    isFetched: true,
    isError: true,
    error: new Error('test'),
  }
  await rendered.rerenderAsync(element(defaultProps))
  expect(lastList().data.map(lastList().keyExtractor)).toEqual([
    '__error__',
    '__empty__',
  ])
  expect(lastList().ListHeaderComponent).toBeUndefined()
  expect(lastList().ListFooterComponent()).toBeNull()
  expect(mockError).toHaveBeenLastCalledWith({
    message: 'cleaned',
    onPressTryAgain: onTryAgain,
  })
  expect(rendered.getByText('empty')).toBeTruthy()
  await rendered.unmountAsync()
})

test('retains load-more retry and exact German translation', async () => {
  i18n.activate('de')
  mockQuery = {
    ...mockQuery,
    isError: true,
    error: new Error('test'),
    isFetchingNextPage: true,
  }
  const rendered = await renderAsync(element())
  expect(lastList().data.map(lastList().keyExtractor)).toEqual([
    'did:plc:a',
    'did:plc:b',
    '__load_more_error__',
  ])
  const retry = mockRetry.mock.lastCall![0]
  expect(retry.label).not.toBe(
    'There was an issue fetching the list. Tap here to try again.',
  )
  await act(async () => {
    lastList().onEndReached()
    await Promise.resolve()
  })
  expect(mockFetch).not.toHaveBeenCalled()
  retry.onPress()
  expect(mockFetch).toHaveBeenCalledTimes(1)
  expect(mockFooter.mock.lastCall?.[0].onRetry).toBe(mockFetch)
  await rendered.unmountAsync()
})

test('preserves refresh order, original raw rejection identity and pagination gates', async () => {
  const raw = {arbitrary: Symbol('error')}
  let reject!: (e: unknown) => void
  mockRefetch.mockImplementationOnce(
    () =>
      new Promise((_resolve, r) => {
        reject = r
      }),
  )
  const rendered = await renderAsync(element())
  await act(async () => {
    expect(lastList().onRefresh()).toBeUndefined()
    await Promise.resolve()
  })
  expect(lastList().refreshing).toBe(true)
  await act(async () => {
    reject(raw)
    await Promise.resolve()
  })
  expect(lastList().refreshing).toBe(false)
  expect(mockLog.mock.lastCall?.[0]).toBe('Failed to refresh lists')
  expect((mockLog.mock.lastCall?.[1] as {message: unknown}).message).toBe(raw)
  // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- Upstream catches arbitrary JS rejection values by identity.
  mockFetch.mockRejectedValueOnce(raw)
  await act(async () => {
    lastList().onEndReached()
    await Promise.resolve()
  })
  expect(mockLog.mock.lastCall?.[0]).toBe('Failed to load more lists')
  expect((mockLog.mock.lastCall?.[1] as {message: unknown}).message).toBe(raw)
  for (const skip of [
    {isFetching: true},
    {hasNextPage: false},
    {isError: true},
  ]) {
    mockQuery = {...mockQueryDefaults, ...skip}
    await rendered.rerenderAsync(element())
    lastList().onEndReached()
  }
  expect(mockFetch).toHaveBeenCalledTimes(1)
  await rendered.unmountAsync()
})
