import {createElement, type ReactNode} from 'react'
import {i18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {QueryClient, QueryClientProvider} from '@tanstack/react-query'
import {act, render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {
  InterestButton as PortButton,
  InterestsSettingsScreen as Port,
} from './InterestsSettings'
const mockEvents: unknown[] = []
const mockPreferenceKey = ['preferences']
const mockRootSymbol = Symbol('root'),
  mockInterestSymbol = Symbol('interests')
const mockPrefs = {
  interests: {
    tags: ['art', 'music'],
    updatedAt: 'old',
    extra: 'inner',
    [mockInterestSymbol]: 'inner symbol',
  },
  extra: 'outer',
  [mockRootSymbol]: 'root symbol',
}
let mockPreferences: unknown = mockPrefs
let mockCall: (input: unknown) => Promise<unknown> = () => Promise.resolve()
const mockClient = {
  call: (method: unknown, input: unknown) => {
    mockEvents.push(['call', method, input])
    return mockCall(input)
  },
}
const mockItemContext = {
  hovered: false,
  focused: false,
  pressed: false,
  selected: false,
}
const mockTheme = {
  atoms: {
    text_contrast_medium: {color: '#333'},
    bg_contrast_100: {backgroundColor: '#aaa'},
    bg_contrast_50: {backgroundColor: '#bbb'},
    bg_contrast_900: {backgroundColor: '#999'},
    bg_contrast_975: {backgroundColor: '#111'},
    text_inverted: {color: '#fff'},
  },
  palette: {contrast_900: '#000'},
}
let mockGroup:
  {onChange: (v: string[]) => Promise<void>; values: string[]} | undefined
const mockSetInterests = {method: 'setInterestsPref'}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
  useGutters: () => ({padding: 8}),
}))
jest.mock('#/state/session', () => ({usePdsClient: () => mockClient}))
jest.mock('#/state/queries/preferences', () => ({
  get preferencesQueryKey() {
    return mockPreferenceKey
  },
  usePreferencesQuery: () => ({data: mockPreferences}),
}))
jest.mock('@bsky/sdk', () => ({
  get setInterestsPref() {
    return mockSetInterests
  },
}))
jest.mock('@atproto/syntax', () => ({
  ...jest.requireActual<object>('@atproto/syntax'),
  currentDatetimeString: () => '2026-01-01T00:00:00.000Z',
}))
jest.mock('#/state/queries/useSuggestedStarterPacksQuery', () => ({
  createSuggestedStarterPacksQueryKey: () => ['starter', undefined],
}))
jest.mock('#/state/queries/trending/useGetSuggestedFeedsQuery', () => ({
  createGetSuggestedFeedsQueryKey: () => ['feeds'],
}))
jest.mock(
  '#/state/queries/trending/useGetSuggestedUsersForDiscoverQuery',
  () => ({
    createGetSuggestedUsersForDiscoverQueryKey: () => ['discover', undefined],
  }),
)
jest.mock(
  '#/state/queries/trending/useGetSuggestedUsersForExploreQuery',
  () => ({
    createGetSuggestedUsersForExploreQueryKey: () => [
      'explore',
      undefined,
      undefined,
    ],
  }),
)
jest.mock(
  '#/state/queries/trending/useGetSuggestedUsersForSeeMoreQuery',
  () => ({
    createGetSuggestedUsersForSeeMoreQueryKey: () => [
      'see-more',
      undefined,
      undefined,
    ],
  }),
)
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
jest.mock('#/components/Admonition', () => ({
  Admonition:
    jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Divider', () => ({Divider: () => null}))
jest.mock('#/components/Loader', () => ({
  Loader: (p: object) =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native').View,
        {...p, testID: 'loader'},
      ),
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockEvents.push(['toast', ...args]),
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/forms/Toggle', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {View} = jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Group: (p: NonNullable<typeof mockGroup> & {children: ReactNode}) => {
      mockGroup = p
      return R.createElement(View, null, p.children)
    },
    Item: View,
    useItemContext: () => mockItemContext,
  }
})
const locales = [
  setupI18n({locale: 'en', messages: {en: {}}}),
  setupI18n({locale: 'de', messages: {de}}),
]
function makeWrapper(local = locales[0]) {
  const client = new QueryClient({
    defaultOptions: {queries: {structuralSharing: false}},
  })
  client.setQueryData(mockPreferenceKey, mockPrefs)
  return {
    client,
    wrapper: ({children}: {children: ReactNode}) => (
      <QueryClientProvider client={client}>
        <I18nProvider i18n={local}>{children}</I18nProvider>
      </QueryClientProvider>
    ),
  }
}
function normalize(value: unknown): unknown {
  if (value instanceof Error) return {message: value.message}
  if (typeof value === 'function') return '[callback]'
  if (Array.isArray(value)) return value.map(normalize)
  if (value && typeof value === 'object')
    return Object.fromEntries(
      Reflect.ownKeys(value).map(k => [k, normalize(Reflect.get(value, k))]),
    )
  return value
}
beforeEach(() => {
  i18n.loadAndActivate({locale: 'en', messages: {}})
  mockEvents.length = 0
  mockPreferences = mockPrefs
  mockCall = () => Promise.resolve()
  mockGroup = undefined
  jest.useFakeTimers()
})
afterEach(() => jest.useRealTimers())
type Props = Parameters<typeof Port>[0]
it('preserves loading and all hover/focus/press/selection styling states', () => {
  for (const local of locales)
    for (const preferences of [
      null,
      undefined,
      {interests: {tags: []}},
      mockPrefs,
    ]) {
      mockPreferences = preferences
      function run(Component: typeof Port) {
        const {client, wrapper} = makeWrapper(local)
        const r = render(createElement(Component, {} as Props), {wrapper})
        const result = normalize(r.toJSON())
        r.unmount()
        client.clear()
        return result
      }
      const result = run(Port)
      expect(JSON.stringify(result)).toContain(
        preferences === null || preferences === undefined
          ? 'loader'
          : local.locale === 'en'
            ? 'Your interests'
            : '',
      )
    }
  for (const local of locales)
    for (const selected of [true, false])
      for (const hovered of [true, false])
        for (const pressed of [true, false])
          for (const focused of [true, false]) {
            Object.assign(mockItemContext, {
              selected,
              hovered,
              pressed,
              focused,
            })
            function run(Component: typeof PortButton) {
              const {client, wrapper} = makeWrapper(local)
              const r = render(createElement(Component, {interest: 'art'}), {
                wrapper,
              })
              const result = normalize(r.toJSON())
              r.unmount()
              client.clear()
              return result
            }
            const result = run(PortButton)
            expect(JSON.stringify(result)).toContain(
              selected
                ? hovered || focused || pressed
                  ? '#111'
                  : '#999'
                : '#bbb',
            )
          }
})
it('performs trailing debounced cache update, reset and finally with no unnecessary writes', async () => {
  for (const outcome of ['success', 'request-error', 'reset-error'])
    for (const selected of [['music', 'art'], ['art', 'sports'], []]) {
      async function run(Component: typeof Port) {
        mockEvents.length = 0
        let finish!: () => void
        mockCall = () =>
          new Promise((resolve, reject) => {
            finish = () =>
              outcome === 'request-error'
                ? reject(new Error('request'))
                : resolve(undefined)
          })
        const {client, wrapper} = makeWrapper()
        const setQueries = client.setQueriesData.bind(client)
        jest.spyOn(client, 'setQueriesData').mockImplementation((...args) => {
          mockEvents.push(['patch', args[0]])
          return setQueries(...args)
        })
        jest.spyOn(client, 'resetQueries').mockImplementation(options => {
          mockEvents.push(['reset', options])
          return outcome === 'reset-error' &&
            mockEvents.filter(x => Array.isArray(x) && x[0] === 'reset')
              .length === 1
            ? Promise.reject(new Error('reset'))
            : Promise.resolve()
        })
        const r = render(createElement(Component, {} as Props), {wrapper})
        await act(async () => {
          await mockGroup?.onChange(['art'])
          await jest.advanceTimersByTimeAsync(900)
          await mockGroup?.onChange(selected)
          await jest.advanceTimersByTimeAsync(1499)
        })
        expect(mockEvents).toEqual([])
        await act(async () => {
          await jest.advanceTimersByTimeAsync(1)
          await Promise.resolve()
        })
        const pending = normalize(r.toJSON())
        if (finish)
          await act(async () => {
            finish()
            await Promise.resolve()
            await Promise.resolve()
            await Promise.resolve()
          })
        const cached = client.getQueryData<typeof mockPrefs>(mockPreferenceKey)
        const result = {
          pending,
          tree: normalize(r.toJSON()),
          events: normalize(mockEvents),
          cache: normalize(cached),
        }
        if (outcome !== 'request-error' && selected[0] !== 'music') {
          expect(cached?.[mockRootSymbol]).toBe('root symbol')
          expect(cached?.interests[mockInterestSymbol]).toBe('inner symbol')
        }
        r.unmount()
        client.clear()
        return result
      }
      await run(Port)
      if (selected[0] === 'music') {
        expect(mockEvents).toEqual([])
      } else {
        expect(mockEvents[0]).toEqual([
          'call',
          mockSetInterests,
          {tags: selected},
        ])
        const resets = mockEvents.filter(
          x => Array.isArray(x) && x[0] === 'reset',
        )
        expect(resets).toHaveLength(outcome === 'request-error' ? 0 : 5)
        expect(mockEvents.some(x => Array.isArray(x) && x[0] === 'toast')).toBe(
          true,
        )
      }
    }
})
