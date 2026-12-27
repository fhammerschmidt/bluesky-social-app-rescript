import {createElement} from 'react'
import {act, cleanup, render, renderHook} from '@testing-library/react-native'

import {type FeedDescriptor} from '#/state/queries/LegacyPostFeedQuery'
import * as SelectedFeed from '#/state/shell/selectedFeed'

let mockWeb = false
let mockCurrentAccount: {did: string} | undefined
const mockTrace: unknown[][] = []
const mockAccountGet = jest.fn()
const mockAccountSet = jest.fn()
const mockSessionGet = jest.fn()
const mockSessionSet = jest.fn()

jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockCurrentAccount}),
}))
jest.mock('#/storage', () => ({
  account: {
    get: (...args: unknown[]) => mockAccountGet(...args),
    set: (...args: unknown[]) => mockAccountSet(...args),
  },
}))

const originalLocation = Object.getOwnPropertyDescriptor(window, 'location')
const originalStorage = Object.getOwnPropertyDescriptor(
  globalThis,
  'sessionStorage',
)
const storage = {
  getItem: mockSessionGet,
  setItem: mockSessionSet,
}

function location(pathname: string, search: string) {
  Object.defineProperty(window, 'location', {
    configurable: true,
    value: {pathname, search},
  })
}

beforeEach(() => {
  mockWeb = false
  mockCurrentAccount = {did: 'did:plc:a'}
  mockTrace.length = 0
  mockAccountGet.mockReset().mockImplementation((...args: unknown[]) => {
    mockTrace.push(['account.get', ...args])
    return 'feedgen|account'
  })
  mockAccountSet.mockReset().mockImplementation((...args: unknown[]) => {
    mockTrace.push(['account.set', ...args])
  })
  mockSessionGet.mockReset().mockImplementation((...args: unknown[]) => {
    mockTrace.push(['session.get', ...args])
    return 'feedgen|tab'
  })
  mockSessionSet.mockReset().mockImplementation((...args: unknown[]) => {
    mockTrace.push(['session.set', ...args])
  })
  location('/', '')
  Object.defineProperty(globalThis, 'sessionStorage', {
    configurable: true,
    value: storage,
  })
})

afterEach(() => {
  cleanup()
  if (originalLocation)
    Object.defineProperty(window, 'location', originalLocation)
  else Reflect.deleteProperty(window, 'location')
  if (originalStorage)
    Object.defineProperty(globalThis, 'sessionStorage', originalStorage)
  else Reflect.deleteProperty(globalThis, 'sessionStorage')
})

describe('selected feed provider', () => {
  const api = SelectedFeed
  const useFeed = () => ({
    feed: api.useSelectedFeed(),
    set: api.useSetSelectedFeed(),
  })

  test.each([
    [
      true,
      '/',
      '?feed=feedgen%7Curl',
      'feedgen|tab',
      'feedgen|account',
      'did:plc:a',
      'feedgen|url',
      [],
    ],
    [
      true,
      '/',
      '?feed=',
      'feedgen|tab',
      'feedgen|account',
      'did:plc:a',
      'feedgen|tab',
      [['session.get', 'lastSelectedHomeFeed']],
    ],
    [
      true,
      '/other',
      '?feed=following',
      'feedgen|tab',
      'feedgen|account',
      'did:plc:a',
      'feedgen|tab',
      [['session.get', 'lastSelectedHomeFeed']],
    ],
    [
      true,
      '/',
      '',
      null,
      'feedgen|account',
      'did:plc:a',
      'feedgen|account',
      [
        ['session.get', 'lastSelectedHomeFeed'],
        ['account.get', ['did:plc:a', 'lastSelectedHomeFeed']],
      ],
    ],
    [
      true,
      '/',
      '',
      '',
      '',
      'did:plc:a',
      null,
      [
        ['session.get', 'lastSelectedHomeFeed'],
        ['account.get', ['did:plc:a', 'lastSelectedHomeFeed']],
      ],
    ],
    [
      false,
      '/',
      '?feed=following',
      'feedgen|tab',
      'feedgen|account',
      'did:plc:a',
      'feedgen|account',
      [['account.get', ['did:plc:a', 'lastSelectedHomeFeed']]],
    ],
    [
      false,
      '/',
      '',
      null,
      undefined,
      'did:plc:a',
      null,
      [['account.get', ['did:plc:a', 'lastSelectedHomeFeed']]],
    ],
    [false, '/', '', null, undefined, '', null, []],
    [
      true,
      '/',
      '',
      null,
      undefined,
      undefined,
      null,
      [['session.get', 'lastSelectedHomeFeed']],
    ],
  ] as const)(
    'preserves source priority and lazy reads (%s %s %s)',
    (web, path, search, tab, account, did, expected, trace) => {
      mockWeb = web
      mockCurrentAccount = did === undefined ? undefined : {did}
      location(path, search)
      mockSessionGet.mockImplementation((...args: unknown[]) => {
        mockTrace.push(['session.get', ...args])
        return tab
      })
      mockAccountGet.mockImplementation((...args: unknown[]) => {
        mockTrace.push(['account.get', ...args])
        return account
      })
      const {result, rerender} = renderHook(useFeed, {wrapper: api.Provider})
      expect(result.current.feed).toBe(expected)
      expect(mockTrace).toEqual(trace)
      rerender(undefined)
      expect(mockTrace).toEqual(trace)
    },
  )

  test('preserves direct updates, persistence ordering, and raw absence', () => {
    mockWeb = true
    const {result, rerender} = renderHook(useFeed, {wrapper: api.Provider})
    const first = result.current.set
    mockTrace.length = 0
    act(() => result.current.set('following'))
    expect(result.current.feed).toBe('following')
    expect(result.current.set).toBe(first)
    expect(mockTrace).toEqual([
      ['session.set', 'lastSelectedHomeFeed', 'following'],
      ['account.set', ['did:plc:a', 'lastSelectedHomeFeed'], 'following'],
    ])
    mockCurrentAccount = {did: 'did:plc:b'}
    rerender(undefined)
    expect(result.current.feed).toBe('following')
    expect(result.current.set).not.toBe(first)
    mockTrace.length = 0
    act(() => result.current.set(undefined as unknown as FeedDescriptor))
    expect(result.current.feed).toBeUndefined()
    expect(mockTrace).toEqual([
      ['session.set', 'lastSelectedHomeFeed', undefined],
      ['account.set', ['did:plc:b', 'lastSelectedHomeFeed'], undefined],
    ])
  })

  test('catches browser storage access failures without blocking account persistence', () => {
    mockWeb = true
    const {result} = renderHook(useFeed, {wrapper: api.Provider})
    const failure = new Error('storage blocked')
    Object.defineProperty(globalThis, 'sessionStorage', {
      configurable: true,
      get() {
        throw failure
      },
    })
    mockTrace.length = 0
    act(() => result.current.set('demo'))
    expect(result.current.feed).toBe('demo')
    expect(mockTrace).toEqual([
      ['account.set', ['did:plc:a', 'lastSelectedHomeFeed'], 'demo'],
    ])
  })

  test('an ignored browser storage error never inspects arbitrary raw exception properties', () => {
    mockWeb = true
    const {result} = renderHook(useFeed, {wrapper: api.Provider})
    const getExceptionId = jest.fn(() => {
      throw Error('must not inspect native exception')
    })
    const raw = Object.defineProperty({}, 'RE_EXN_ID', {get: getExceptionId})
    Object.defineProperty(globalThis, 'sessionStorage', {
      configurable: true,
      get() {
        // oxlint-disable-next-line typescript/only-throw-error -- exercise arbitrary ignored raw exception
        throw raw
      },
    })
    mockTrace.length = 0
    act(() => result.current.set('demo'))
    expect(result.current.feed).toBe('demo')
    expect(getExceptionId).not.toHaveBeenCalled()
    expect(mockTrace).toEqual([
      ['account.set', ['did:plc:a', 'lastSelectedHomeFeed'], 'demo'],
    ])
  })

  test('does not swallow native account persistence errors', () => {
    const {result} = renderHook(useFeed, {wrapper: api.Provider})
    const failure = new Error('account storage failed')
    mockAccountSet.mockImplementation(() => {
      throw failure
    })
    expect(() => act(() => result.current.set('demo'))).toThrow(failure)
  })

  test('keeps default contexts and accepts omitted children', () => {
    const {result} = renderHook(useFeed)
    expect(result.current.feed).toBe(null)
    expect(() => result.current.set('following')).not.toThrow()
    expect(() => render(createElement(api.Provider, {}))).not.toThrow()
  })
})
