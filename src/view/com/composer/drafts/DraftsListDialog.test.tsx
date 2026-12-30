import {FlatList, Keyboard} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, render, screen} from '@testing-library/react-native'

import {type DialogControlProps} from '#/components/Dialog'
import {DraftsListDialog} from './DraftsListDialog'
import {type DraftSummary} from './DraftTypes'
import {useDraftsQuery} from './state/DraftQueries'

const mockMetric = jest.fn((_name: string, _data: unknown) => {})
const mockDelete = jest.fn(
  (_input: {draftId: string; draft: DraftSummary['draft']}) => {},
)
const mockClose = jest.fn((_cb?: () => void) => {})
const mockFooter = jest.fn(
  (_props: {error?: string; onRetry?: () => void}) => {},
)

jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: (name: string, data: unknown) => mockMetric(name, data),
  }),
}))
jest.mock('./state/DraftQueries', () => ({
  useDraftsQuery: jest.fn(),
  useDeleteDraftMutation: () => ({
    mutate: (input: Parameters<typeof mockDelete>[0]) => mockDelete(input),
  }),
}))
jest.mock('./DraftItem', () => {
  const component = ({
    draft,
    onSelect,
    onDelete,
  }: {
    draft: DraftSummary
    onSelect: (draft: DraftSummary) => void
    onDelete: (draft: DraftSummary) => void
  }) => {
    const {Text, Pressable} = require('react-native')
    return (
      <>
        <Pressable
          accessibilityRole="button"
          testID={'select-' + draft.id}
          onPress={() => onSelect(draft)}>
          <Text>{draft.id}</Text>
        </Pressable>
        <Pressable
          accessibilityRole="button"
          testID={'delete-' + draft.id}
          onPress={() => onDelete(draft)}
        />
      </>
    )
  }
  return {DraftItem: component, make: component}
})
jest.mock('#/components/Typography', () => {
  const Text =
    jest.requireActual<typeof import('react-native')>('react-native').Text
  return {Text, make: Text}
})
jest.mock('#/components/Loader', () => ({
  Loader: () => {
    const {View} = require('react-native')
    return <View testID="draftsLoading" />
  },
}))
jest.mock('#/alf', () => ({
  atoms: {},
  flatten:
    jest.requireActual<typeof import('react-native')>('react-native').StyleSheet
      .flatten,
  useTheme: () =>
    jest.requireActual<typeof import('#/alf/alfThemes')>('#/alf/alfThemes')
      .themes.light,
  useBreakpoints: () => ({gtPhone: false, gtMobile: false, gtTablet: false}),
  select: (name: string, values: Record<string, unknown>) => values[name],
  web: () => undefined,
}))
jest.mock('#/components/Dialog', () => {
  const {View, Text, FlatList, Pressable} = require('react-native')
  return {
    Outer: ({
      children,
      onOpen,
    }: {
      children: React.ReactNode
      onOpen: () => void
    }) => (
      <View>
        <Pressable
          testID="openDrafts"
          accessibilityRole="button"
          onPress={onOpen}
        />
        {children}
      </View>
    ),
    Header: ({
      renderLeft,
      children,
    }: {
      renderLeft: () => React.ReactNode
      children: React.ReactNode
    }) => (
      <View>
        {renderLeft()}
        {children}
      </View>
    ),
    HeaderText: Text,
    InnerFlatList: FlatList,
  }
})
jest.mock('#/components/Lists', () => ({
  ListFooter: ({error, onRetry}: {error?: string; onRetry?: () => void}) => {
    mockFooter({error, onRetry})
    const {Text, Pressable} = require('react-native')
    return error ? (
      <Pressable
        testID="draftsFooterRetry"
        accessibilityRole="button"
        onPress={onRetry}>
        <Text>{error}</Text>
      </Pressable>
    ) : null
  },
}))

const i18n = setupI18n({locale: 'en', messages: {en: {}}})
const control = {close: mockClose} as unknown as DialogControlProps

function queryState(overrides = {}) {
  return {
    data: undefined,
    isLoading: false,
    isError: false,
    isFetching: false,
    isRefetching: false,
    isRefetchError: false,
    isFetchingNextPage: false,
    isFetchNextPageError: false,
    hasNextPage: false,
    fetchNextPage: jest.fn(),
    refetch: jest.fn(),
    ...overrides,
  }
}

function dialog(onSelectDraft = jest.fn((_draft: DraftSummary) => {})) {
  return (
    <I18nProvider i18n={i18n}>
      <DraftsListDialog control={control} onSelectDraft={onSelectDraft} />
    </I18nProvider>
  )
}

beforeEach(() => jest.clearAllMocks())

it('shows an error instead of an empty state and retries the list request', () => {
  const query = queryState({isError: true})
  jest.mocked(useDraftsQuery).mockReturnValue(query as never)
  const view = render(dialog())
  expect(screen.getByTestId('draftsLoadError')).toBeTruthy()
  expect(screen.queryByText('No drafts yet')).toBeNull()
  fireEvent.press(screen.getByTestId('draftsRetryButton'))
  expect(query.refetch).toHaveBeenCalledTimes(1)

  jest
    .mocked(useDraftsQuery)
    .mockReturnValue(queryState({isLoading: true, isFetching: true}) as never)
  view.rerender(dialog())
  expect(screen.getByTestId('draftsLoading')).toBeTruthy()

  jest
    .mocked(useDraftsQuery)
    .mockReturnValue(queryState({data: {pages: [{drafts: []}]}}) as never)
  view.rerender(dialog())
  expect(screen.queryByTestId('draftsLoadError')).toBeNull()
  expect(screen.getByText('No drafts yet')).toBeTruthy()
})

it('keeps loaded drafts and retries a failed next page from the footer', () => {
  const query = queryState({
    data: {pages: [{drafts: [{id: 'existing draft'}]}]},
    isError: true,
    isFetchNextPageError: true,
    hasNextPage: true,
  })
  jest.mocked(useDraftsQuery).mockReturnValue(query as never)
  render(dialog())
  expect(screen.getByText('existing draft')).toBeTruthy()
  expect(screen.queryByTestId('draftsRefreshError')).toBeNull()
  fireEvent.press(screen.getByTestId('draftsFooterRetry'))
  expect(query.fetchNextPage).toHaveBeenCalledTimes(1)
  expect(query.refetch).not.toHaveBeenCalled()
})

it('keeps loaded drafts and flags a failed refresh above the list', () => {
  const query = queryState({
    data: {pages: [{drafts: [{id: 'existing draft'}]}]},
    isError: true,
    isRefetchError: true,
    hasNextPage: true,
  })
  jest.mocked(useDraftsQuery).mockReturnValue(query as never)
  render(dialog())
  expect(screen.getByText('existing draft')).toBeTruthy()
  expect(screen.getByTestId('draftsRefreshError')).toBeTruthy()
  expect(screen.queryByTestId('draftsFooterRetry')).toBeNull()
  fireEvent.press(screen.getByTestId('draftsRefreshRetryButton'))
  expect(query.refetch).toHaveBeenCalledTimes(1)
  expect(query.fetchNextPage).not.toHaveBeenCalled()
})

it('refreshes when the dialog is opened', () => {
  const query = queryState()
  jest.mocked(useDraftsQuery).mockReturnValue(query as never)
  render(dialog())
  fireEvent.press(screen.getByTestId('openDrafts'))
  expect(query.refetch).toHaveBeenCalledTimes(1)
})

const fullDraft: DraftSummary = {
  id: 'full',
  createdAt: '2026-12-01T10:00:00.000Z',
  updatedAt: '2026-12-01T10:00:00.000Z',
  draft: {posts: [{text: 'hello'}]},
  posts: [{id: 'p', text: 'hello'}],
  meta: {
    isOriginatingDevice: true,
    postCount: 1,
    replyCount: 0,
    hasMedia: false,
    mediaCount: 0,
    hasQuotes: false,
    quoteCount: 0,
  },
}

it('retains raw summary select/delete, keyboard/close order and one list-open metric', () => {
  const dismiss = jest.spyOn(Keyboard, 'dismiss').mockImplementation(() => {})
  const now = jest
    .spyOn(Date, 'now')
    .mockReturnValue(new Date(fullDraft.createdAt).getTime() + 12345)
  const onSelect = jest.fn((_draft: DraftSummary) => {})
  try {
    const query = queryState({data: {pages: [{drafts: [fullDraft]}]}})
    jest.mocked(useDraftsQuery).mockReturnValue(query as never)
    const r = render(dialog(onSelect))
    expect(mockMetric).toHaveBeenCalledWith('draft:listOpen', {draftCount: 1})
    fireEvent.press(screen.getByTestId('select-full'))
    expect(dismiss.mock.invocationCallOrder[0]).toBeLessThan(
      mockClose.mock.invocationCallOrder[0],
    )
    expect(onSelect).not.toHaveBeenCalled()
    const cb = mockClose.mock.lastCall?.[0]
    if (!cb) throw new Error('test close callback')
    act(() => cb())
    expect(onSelect.mock.lastCall?.[0]).toBe(fullDraft)
    fireEvent.press(screen.getByTestId('delete-full'))
    expect(mockMetric).toHaveBeenLastCalledWith('draft:delete', {
      logContext: 'DraftsList',
      draftAgeMs: 12345,
    })
    expect(mockDelete.mock.lastCall?.[0].draft).toBe(fullDraft.draft)
    expect(mockDelete.mock.lastCall?.[0].draftId).toBe(fullDraft.id)
    r.rerender(dialog(onSelect))
    expect(
      mockMetric.mock.calls.filter(([name]) => name === 'draft:listOpen'),
    ).toHaveLength(1)
  } finally {
    dismiss.mockRestore()
    now.mockRestore()
  }
})

it('only requests next page while eligible and preserves footer callback identity', () => {
  const allowed = queryState({
    data: {pages: [{drafts: [fullDraft]}]},
    hasNextPage: true,
  })
  jest.mocked(useDraftsQuery).mockReturnValue(allowed as never)
  const r = render(dialog())
  expect(mockFooter.mock.lastCall?.[0].onRetry).toBe(allowed.fetchNextPage)
  allowed.fetchNextPage.mockClear()
  fireEvent(r.UNSAFE_getByType(FlatList), 'onEndReached', {distanceFromEnd: 0})
  expect(allowed.fetchNextPage).toHaveBeenCalledTimes(1)
  for (const overrides of [
    {hasNextPage: false},
    {isFetching: true},
    {isError: true},
  ]) {
    const result = queryState({
      data: allowed.data,
      hasNextPage: true,
      ...overrides,
    })
    jest.mocked(useDraftsQuery).mockReturnValue(result as never)
    r.rerender(dialog())
    result.fetchNextPage.mockClear()
    fireEvent(r.UNSAFE_getByType(FlatList), 'onEndReached', {
      distanceFromEnd: 0,
    })
    expect(result.fetchNextPage).not.toHaveBeenCalled()
  }
})
