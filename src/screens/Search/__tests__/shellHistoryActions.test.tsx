import {renderHookAsync} from '@testing-library/react-native'

import {useHistory} from '../searchHistoryState'
import {FILTER_PARAM_KEYS, serializeHistoryEntry} from '../searchParams'
import {useActions} from '../searchShellActions'

let mockWeb = true
let mockTerms: string[] | undefined
let mockAccounts: string[] | undefined
const mockData = {profiles: [{did: 'did:1'}]}
const mockEvents: unknown[][] = []
const event =
  (name: string) =>
  (...args: unknown[]) => {
    mockEvents.push([name, ...args])
  }
const mockSetTerm = jest.fn(event('terms'))
const mockSetAccount = jest.fn(event('accounts'))
const ax = {metric: jest.fn(event('metric'))} as unknown as Parameters<
  typeof useHistory
>[0]
const profile = {did: 'did:1', handle: 'alice.test'} as unknown as Parameters<
  ReturnType<typeof useHistory>['updateProfileHistory']
>[0]
const mockScopes: unknown[][] = []
const mockQuery = jest.fn((_params: unknown) => ({data: mockData}))
const mockCache = jest.fn(event('cache'))
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('#/storage', () => ({
  account: {},
  useStorage: (_storage: unknown, keys: [string, string]) => {
    mockScopes.push(keys)
    return keys[1] === 'searchTermHistory'
      ? [mockTerms, mockSetTerm]
      : [mockAccounts, mockSetAccount]
  },
}))
jest.mock('#/state/queries/unstableProfileCache', () => {
  const original = jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  )
  return {
    ...jest.requireActual<
      typeof import('#/state/queries/unstableProfileCache')
    >('#/state/queries/unstableProfileCache'),
    unstableCacheProfileView: original.unstableCacheProfileView,
  }
})
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfilesQuery: (params: unknown) => mockQuery(params),
  unstableCacheProfileView: (...args: unknown[]) => mockCache(...args),
}))

const symbol = Symbol('extra')
const routeParams = {
  q: 'cats',
  tab: 'latest',
  lang: 'de',
  author: 'old.test',
  unrelated: 42,
  [symbol]: 'kept',
}
const makeProps = () => {
  const textInput = {
    current: {focus: jest.fn(event('focus')), blur: jest.fn(event('blur'))},
  }
  const searchTextRef = {current: 'before'}
  const queryClient = {}
  return {
    ax,
    navigation: {
      replace: jest.fn(event('replace')),
      push: jest.fn(event('push')),
      setParams: jest.fn(event('setParams')),
      navigate: jest.fn(event('navigate')),
    },
    route: {name: 'Search', params: routeParams},
    textInput,
    searchTextRef,
    queryClient,
    filters: {lang: 'de'},
    updateSearchText: jest.fn(event('text')),
    setShowAutocomplete: jest.fn(event('show')),
    updateSearchHistory: jest.fn(event('history')),
    updateProfileHistory: jest.fn(event('profileHistory')),
  }
}
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockScopes.length = 0
  mockTerms = undefined
  mockAccounts = undefined
  mockWeb = true
})
const previousWindow = Object.getOwnPropertyDescriptor(globalThis, 'window')
afterEach(() => {
  if (previousWindow)
    Object.defineProperty(globalThis, 'window', previousWindow)
  else Reflect.deleteProperty(globalThis, 'window')
  jest.restoreAllMocks()
})
const mockScroll = () =>
  Object.defineProperty(globalThis, 'window', {
    configurable: true,
    value: {scrollTo: event('scroll')},
  })
const renderActions = async () => {
  mockScroll()
  const props = makeProps()
  const hook = await renderHookAsync(() =>
    useActions(props as unknown as Parameters<typeof useActions>[0]),
  )
  return {...hook, props}
}

test('storage scope, back-compatible encoding, caps, deduplication and clear ordering', async () => {
  const {result, rerenderAsync} = await renderHookAsync(
    ({did}: {did: string | undefined}) => useHistory(ax, did),
    {initialProps: {did: undefined}},
  )
  expect(mockScopes).toEqual([
    ['pwi', 'searchTermHistory'],
    ['pwi', 'searchAccountHistory'],
  ])
  expect(result.current.termHistory).toEqual([])
  expect(result.current.accountHistory).toEqual([])
  expect(result.current.accountHistoryProfiles).toBe(mockData)
  expect(mockQuery).toHaveBeenLastCalledWith({
    handles: result.current.accountHistory,
    maintainData: true,
  })
  const filtered = serializeHistoryEntry('cats', {lang: 'de'})
  mockTerms = ['one', filtered, 'cats', 'two', 'three', 'four', 'five', 'six']
  mockAccounts = [
    'did:2',
    'did:1',
    ...Array.from({length: 11}, (_, i) => 'did:' + String(i + 3)),
  ]
  await rerenderAsync({did: 'did:me'})
  expect(mockScopes.slice(-2)).toEqual([
    ['did:me', 'searchTermHistory'],
    ['did:me', 'searchAccountHistory'],
  ])
  const h = result.current
  h.updateSearchHistory('')
  expect(mockEvents).toStrictEqual([])
  h.updateSearchHistory('cats', {lang: 'de'})
  h.updateProfileHistory(profile)
  h.deleteSearchHistoryItem(filtered)
  h.deleteProfileHistoryItem(profile)
  h.clearAllHistory()
  expect(mockEvents).toStrictEqual([
    ['terms', [filtered, 'one', 'cats', 'two', 'three', 'four']],
    ['accounts', ['did:1', 'did:2', ...mockAccounts.slice(2, 10)]],
    ['terms', mockTerms.filter(x => x !== filtered)],
    ['accounts', mockAccounts.filter(x => x !== 'did:1')],
    [
      'metric',
      'search:recent:clearAll',
      {termCount: mockTerms.length, profileCount: mockAccounts.length},
    ],
    ['terms', []],
    ['accounts', []],
  ])
  await rerenderAsync({did: 'did:me'})
  expect(result.current.updateSearchHistory).toBe(h.updateSearchHistory)
  expect(result.current.accountHistory).toBe(mockAccounts)
})

test('web clear, cancel, current submit ref, and advanced push preserve unrelated route fields', async () => {
  const {result, props} = await renderActions()
  const a = result.current
  a.onPressClearQuery()
  expect(mockEvents).toStrictEqual([
    ['scroll', 0, 0],
    ['replace', 'Search', {unrelated: 42, [symbol]: 'kept'}],
    ['focus'],
  ])
  mockEvents.length = 0
  a.onPressCancelSearch()
  expect(mockEvents).toStrictEqual([
    ['scroll', 0, 0],
    ['blur'],
    ['show', false],
    ['replace', 'Search', {unrelated: 42, [symbol]: 'kept'}],
  ])
  mockEvents.length = 0
  const submit = a.onSubmit('typed')
  props.searchTextRef.current = 'updated'
  submit()
  expect(mockEvents).toStrictEqual([
    ['metric', 'search:query', {source: 'typed', filterCount: 1}],
    ['scroll', 0, 0],
    ['show', false],
    ['history', 'updated', {lang: 'de'}],
    [
      'push',
      'Search',
      {
        q: 'updated',
        tab: 'latest',
        unrelated: 42,
        [symbol]: 'kept',
        lang: 'de',
      },
    ],
  ])
  mockEvents.length = 0
  a.onSubmitAdvanced('hello', {author: 'new.test'})
  expect(mockEvents).toStrictEqual([
    ['scroll', 0, 0],
    ['show', false],
    ['text', 'hello'],
    ['history', 'hello', {author: 'new.test'}],
    ['metric', 'search:query', {source: 'typed', filterCount: 1}],
    [
      'push',
      'Search',
      {
        q: 'hello',
        tab: 'latest',
        unrelated: 42,
        [symbol]: 'kept',
        author: 'new.test',
      },
    ],
  ])
})

test('native explicit undefined route resets, focus/blur, history restore and tab handling', async () => {
  mockWeb = false
  const {result} = await renderActions()
  const a = result.current
  const emptyFilters = Object.fromEntries(
    FILTER_PARAM_KEYS.map(key => [key, undefined]),
  )
  a.onPressClearQuery()
  a.onPressCancelSearch()
  a.onSoftReset()
  a.onAutocompleteResultPress()
  a.onSearchInputFocus()
  a.focusSearchInput('latest')
  expect(mockEvents).toStrictEqual([
    ['text', ''],
    ['setParams', {...emptyFilters, q: ''}],
    ['focus'],
    ['blur'],
    ['show', false],
    ['text', ''],
    ['setParams', {...emptyFilters, q: '', tab: undefined}],
    ['text', ''],
    ['setParams', {...emptyFilters, q: '', tab: undefined}],
    ['focus'],
    ['blur'],
    ['show', true],
    ['focus'],
    ['setParams', {tab: 'latest'}],
  ])
  mockEvents.length = 0
  a.handleHistoryItemClick(serializeHistoryEntry('fish', {lang: 'en'}))
  expect(mockEvents).toStrictEqual([
    ['text', 'fish'],
    ['show', false],
    ['history', 'fish', {lang: 'en'}],
    ['blur'],
    ['setParams', {...emptyFilters, lang: 'en', q: 'fish'}],
  ])
})

test('web deferred focus and profile-history write preserve callback order', async () => {
  const {result, props} = await renderActions()
  const delay = jest.spyOn(globalThis, 'setTimeout')
  let frame: FrameRequestCallback | undefined
  jest
    .spyOn(globalThis, 'requestAnimationFrame')
    .mockImplementation(callback => {
      frame = callback
      return 7
    })
  result.current.onSearchInputFocus()
  expect(mockEvents).toStrictEqual([])
  frame?.(0)
  expect(mockEvents).toStrictEqual([['show', true]])
  mockEvents.length = 0
  result.current.onSelectProfile(profile, 3)
  expect(mockEvents).toStrictEqual([
    ['metric', 'search:autocomplete:press', {profileDid: 'did:1', position: 3}],
    ['text', ''],
    ['cache', props.queryClient, profile],
    ['navigate', 'Profile', {name: 'alice.test'}],
  ])
  const call = delay.mock.calls.find(args => args[1] === 400)
  expect(call).toBeDefined()
  const index = delay.mock.calls.indexOf(call!)
  clearTimeout(delay.mock.results[index].value)
  if (typeof call?.[0] === 'function') call[0]()
  expect(mockEvents.at(-1)).toEqual(['profileHistory', profile])
  mockEvents.length = 0
  result.current.focusSearchInput('latest')
  expect(mockEvents).toStrictEqual([['focus'], ['setParams', routeParams]])
})
