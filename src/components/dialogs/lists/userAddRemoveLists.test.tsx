import {type ReactElement, type ReactNode} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {
  UserAddRemoveListsDialog,
  type UserAddRemoveListsDialogProps,
} from './UserAddRemoveListsDialog'

type ListRecord = {
  uri: string
  name: string
  purpose: string
  avatar?: string
  creator: {did: string; handle: string}
}
type Item = {list: ListRecord; listItem?: {uri?: string}}
type FlatProps = {
  data: (Item | object)[]
  renderItem: (p: {item: Item | object}) => ReactElement | null
  keyExtractor: (item: Item | object) => string
  onEndReached: () => void
  onEndReachedThreshold: number
  stickyHeaderIndices?: number[]
  ListHeaderComponent?: ReactElement
  ListFooterComponent?: ReactElement
  ListEmptyComponent?: ReactElement
  webInnerContentContainerStyle: unknown
  style: unknown
}
type ButtonProps = {
  testID: string
  label: string
  onPress: () => void
  disabled?: boolean
  children: ReactNode
}
type AddOptions = {
  subject: unknown
  onSuccess: (data: {uri: string}) => void
  onError: (reason: unknown) => void
}
type RemoveOptions = {onSuccess: () => void; onError: (reason: unknown) => void}
const mockActor = {
  did: 'did:plc:a',
  handle: 'alice.test',
  displayName: 'Alice',
  original: {extra: true},
}
const mockOwner = {did: 'did:plc:owner', handle: 'owner.test'}
const mockOther = {did: 'did:plc:other', handle: 'other.test'}
const mockListA: ListRecord = {
  uri: 'at://owner/list/a',
  name: 'Friends',
  purpose: 'app.bsky.graph.defs#curatelist',
  creator: mockOwner,
  avatar: 'avatar',
}
const mockListB: ListRecord = {
  uri: 'at://owner/list/b',
  name: 'Muted',
  purpose: 'app.bsky.graph.defs#modlist',
  creator: mockOther,
}
const mockA: Item = {list: mockListA}
const mockB: Item = {list: mockListB, listItem: {uri: 'at://owner/member/b'}}
const mockQueryData = {
  pages: [{listsWithMembership: [mockA]}, {listsWithMembership: [mockB]}],
}
const mockTrace: unknown[][] = []
const mockControl = {close: () => mockTrace.push(['close'])}
const mockAccount = mockOwner
const mockQueryClient = {mock: true}
const mockFlat = jest.fn((_p: FlatProps) => {})
const mockButton = jest.fn((_p: ButtonProps) => {})
const mockOuter = jest.fn((_p: unknown) => {})
const mockAvatar = jest.fn((_p: unknown) => {})
const mockAddOptions = jest.fn((_p: AddOptions) => {})
const mockRemoveOptions = jest.fn((_p: RemoveOptions) => {})
const mockQueryCall = jest.fn((_p: {actor?: string}) => {})
const mockFetch = jest.fn((): Promise<unknown> => Promise.resolve())
const mockAdd = jest.fn((p: unknown) => mockTrace.push(['add', p]))
const mockRemove = jest.fn((p: unknown) => mockTrace.push(['remove', p]))
const mockOptimisticAdd = jest.fn((p: unknown) =>
  mockTrace.push(['optimisticAdd', p]),
)
const mockOptimisticRemove = jest.fn((p: unknown) =>
  mockTrace.push(['optimisticRemove', p]),
)
const mockOnAdd = jest.fn((uri: string) => mockTrace.push(['onAdd', uri]))
const mockOnRemove = jest.fn((uri: string) => mockTrace.push(['onRemove', uri]))
const mockToast = jest.fn((...args: unknown[]) =>
  mockTrace.push(['toast', ...args]),
)
const mockLog = jest.fn((...args: unknown[]) =>
  mockTrace.push(['log', ...args]),
)
const mockNetworkError = {network: true}
let mockWeb = true
let mockWide = false
let mockPendingAdd = false
let mockPendingRemove = false
const mockQueryDefaults = {
  data: mockQueryData as typeof mockQueryData | undefined,
  isError: false,
  isLoading: false,
  hasNextPage: true,
  isFetchingNextPage: false,
  fetchNextPage: mockFetch,
}
let mockQuery = {...mockQueryDefaults}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => ({
    atoms: {
      bg: {},
      text_contrast_medium: {},
      border_contrast_medium: {borderColor: 'blue'},
    },
  }),
  useBreakpoints: () => ({gtMobile: mockWide}),
  platform: (p: {web: unknown; native: unknown}) =>
    mockWeb ? p.web : p.native,
  web: (p: unknown) => (mockWeb ? p : undefined),
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
}))
jest.mock('@tanstack/react-query', () => ({
  useQueryClient: () => mockQueryClient,
}))
jest.mock('#/state/queries/listsWithMembershipQueries', () => ({
  useListsWithMembershipQuery: (p: {actor?: string}) => {
    mockQueryCall(p)
    return mockQuery
  },
  updateListMembershipOptimistically: (p: unknown) => mockOptimisticAdd(p),
  removeListMembershipOptimistically: (p: unknown) => mockOptimisticRemove(p),
}))
jest.mock('#/state/queries/listMembershipsQueries', () => ({
  useListMembershipAddMutation: (p: AddOptions) => {
    mockAddOptions(p)
    return {mutate: mockAdd, isPending: mockPendingAdd}
  },
  useListMembershipRemoveMutation: (p: RemoveOptions) => {
    mockRemoveOptions(p)
    return {mutate: mockRemove, isPending: mockPendingRemove}
  },
}))
jest.mock('#/logger', () => ({
  logger: {error: (...args: unknown[]) => mockLog(...args)},
}))
jest.mock('#/lib/strings/errors', () => ({
  isNetworkError: (e: unknown) => e === mockNetworkError,
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockToast(...args),
}))
jest.mock('#/components/Dialog/DialogContent', () => {
  const dialog = jest.requireMock<typeof import('#/components/Dialog')>(
    '#/components/Dialog',
  )
  return {HandleView$make: dialog.Handle, CloseView$make: dialog.Close}
})
jest.mock('#/components/Dialog', () => ({
  useDialogContext: () => mockControl,
  Outer: (p: {children: ReactNode}) => {
    mockOuter(p)
    return <MockView>{p.children}</MockView>
  },
  Handle: () => <MockText>handle</MockText>,
  InnerFlatList: (p: FlatProps) => {
    mockFlat(p)
    return (
      <MockView>
        {p.ListHeaderComponent}
        {p.data.map(item => (
          <MockView key={p.keyExtractor(item)}>{p.renderItem({item})}</MockView>
        ))}
        {!p.data.length && p.ListEmptyComponent}
        {p.ListFooterComponent}
      </MockView>
    )
  },
}))
jest.mock('#/components/Button', () => ({
  Button: (p: ButtonProps) => {
    mockButton(p)
    return <MockView>{p.children}</MockView>
  },
  ButtonIcon: () => <MockText>icon</MockText>,
  ButtonText: (p: {children: ReactNode}) => <MockText>{p.children}</MockText>,
}))
jest.mock('#/components/Typography', () => ({
  Text: (p: {children: ReactNode}) => <MockText>{p.children}</MockText>,
}))
jest.mock('#/components/Loader', () => ({
  Loader: (p: {size: string}) => <MockText>loading {p.size}</MockText>,
}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  UserAvatar: (p: unknown) => {
    mockAvatar(p)
    return <MockText>avatar</MockText>
  },
}))
jest.mock('#/components/icons/SvgIconBulletList', () => ({
  BulletList_Stroke2_Corner0_Rounded: () => <MockText>list icon</MockText>,
}))
jest.mock('#/components/icons/SvgIconTimes', () => ({
  TimesLarge_Stroke2_Corner0_Rounded: () => <MockText>times icon</MockText>,
}))

const mockProps = {
  control: mockControl,
  profile: mockActor,
  onAdd: mockOnAdd,
  onRemove: mockOnRemove,
} as unknown as UserAddRemoveListsDialogProps
const element = (props = mockProps) => (
  <I18nProvider i18n={i18n}>
    <UserAddRemoveListsDialog {...props} />
  </I18nProvider>
)
const lastFlat = () => mockFlat.mock.lastCall![0]
const button = (label: string) =>
  mockButton.mock.calls.findLast(([p]) => p.label === label)![0]

beforeEach(() => {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockWeb = true
  mockWide = false
  mockPendingAdd = false
  mockPendingRemove = false
  mockQuery = {...mockQueryDefaults}
  mockFetch.mockResolvedValue(undefined)
  i18n.load({en, de})
  i18n.activate('en')
})

test('loads both pages with exact list props, raw profile, owner text and close action', async () => {
  const rendered = await renderAsync(element())
  expect(mockOuter.mock.lastCall?.[0]).toMatchObject({
    control: mockControl,
    testID: 'userAddRemoveListsDialog',
    nativeOptions: {fullHeight: true},
  })
  expect(mockQueryCall).toHaveBeenLastCalledWith({actor: mockActor.did})
  expect(lastFlat().data.map(lastFlat().keyExtractor)).toEqual([
    mockListA.uri,
    mockListB.uri,
  ])
  expect(lastFlat().data[0]).toBe(mockA)
  expect(lastFlat().data[1]).toBe(mockB)
  expect(lastFlat().stickyHeaderIndices).toEqual([0])
  expect(lastFlat().style).toEqual([{px_2xl: true}, {pb_md: true}])
  expect(lastFlat().webInnerContentContainerStyle).toEqual([{py_0: true}])
  expect(lastFlat().onEndReachedThreshold).toBe(0.1)
  expect(rendered.getByText('Update Alice in Lists')).toBeTruthy()
  expect(rendered.getByText('User list by you')).toBeTruthy()
  expect(rendered.getByText(/Moderation list by .*other.test/)).toBeTruthy()
  expect(mockAddOptions.mock.calls[0]?.[0].subject).toBe(mockActor)
  expect(mockAvatar.mock.calls[0]?.[0]).toEqual({
    size: 40,
    avatar: 'avatar',
    type: 'list',
  })
  button('Close').onPress()
  expect(mockTrace).toEqual([['close']])
  await rendered.unmountAsync()
  mockWeb = false
  mockWide = true
  const native = await renderAsync(element())
  expect(lastFlat().stickyHeaderIndices).toBeUndefined()
  expect(lastFlat().style).toEqual([{px_2xl: true}, {pt_lg: true}])
  await native.unmountAsync()
})

test('keeps exact add/remove payloads, toast order and optimistic change identity', async () => {
  const rendered = await renderAsync(element())
  button('Add').onPress()
  button('Remove').onPress()
  expect(mockTrace).toEqual([
    ['add', {listUri: mockListA.uri, actorDid: mockActor.did}],
    [
      'remove',
      {
        listUri: mockListB.uri,
        actorDid: mockActor.did,
        membershipUri: mockB.listItem?.uri,
      },
    ],
  ])
  mockTrace.length = 0
  mockAddOptions.mock.calls[0][0].onSuccess({uri: 'new-membership'})
  mockRemoveOptions.mock.calls[1][0].onSuccess()
  expect(mockTrace).toEqual([
    ['toast', 'Added to list'],
    ['onAdd', mockListA.uri],
    [
      'optimisticAdd',
      {
        queryClient: mockQueryClient,
        actor: mockActor.did,
        listUri: mockListA.uri,
        membershipUri: 'new-membership',
        subject: {
          did: mockActor.did,
          handle: mockActor.handle,
          displayName: mockActor.displayName,
        },
      },
    ],
    ['toast', 'Removed from list'],
    ['onRemove', mockListB.uri],
    [
      'optimisticRemove',
      {
        queryClient: mockQueryClient,
        actor: mockActor.did,
        listUri: mockListB.uri,
      },
    ],
  ])
  expect(
    (mockOptimisticAdd.mock.lastCall?.[0] as {queryClient: unknown})
      .queryClient,
  ).toBe(mockQueryClient)
  await rendered.unmountAsync()
})

test('logs raw non-network failures, skips network logs, disables pending and rejects missing membership URI', async () => {
  const rendered = await renderAsync(element())
  const raw = {reason: Symbol('error')}
  mockAddOptions.mock.calls[0][0].onError(raw)
  mockRemoveOptions.mock.calls[1][0].onError(mockNetworkError)
  expect(mockTrace).toEqual([
    ['log', 'Failed to add to list', {safeMessage: raw}],
    ['toast', 'Failed to add to list', {type: 'error'}],
    ['toast', 'Failed to remove from list', {type: 'error'}],
  ])
  expect(
    (mockLog.mock.lastCall?.[1] as {safeMessage: unknown}).safeMessage,
  ).toBe(raw)
  mockTrace.length = 0
  mockPendingAdd = true
  await rendered.rerenderAsync(
    element({
      ...mockProps,
      onAdd: uri => {
        mockOnAdd(uri)
      },
    }),
  )
  expect(button('Add').disabled).toBe(true)
  button('Add').onPress()
  button('Remove').onPress()
  expect(mockTrace).toEqual([])
  mockPendingAdd = false
  mockQuery = {
    ...mockQuery,
    data: {pages: [{listsWithMembership: [{...mockB, listItem: {uri: ''}}]}]},
  }
  await rendered.rerenderAsync(
    element({
      ...mockProps,
      onAdd: uri => {
        mockOnAdd(uri)
      },
    }),
  )
  button('Remove').onPress()
  expect(mockTrace).toEqual([['log', 'Cannot remove: missing membership URI']])
  await rendered.unmountAsync()
})

test('loading, empty, missing profile, and footer states match original', async () => {
  mockQuery = {...mockQuery, data: undefined, isLoading: true}
  const rendered = await renderAsync(
    element({...mockProps, profile: undefined}),
  )
  expect(mockQueryCall).toHaveBeenLastCalledWith({actor: undefined})
  expect(lastFlat().data).toEqual([{}])
  expect(lastFlat().data.map(lastFlat().keyExtractor)).toEqual([
    'lists_dialog_loader',
  ])
  expect(rendered.getByText('Update in Lists')).toBeTruthy()
  expect(rendered.getByText('loading xl')).toBeTruthy()
  expect(lastFlat().ListEmptyComponent).toBeUndefined()
  mockQuery = {
    ...mockQuery,
    isLoading: false,
    data: {pages: []},
    isFetchingNextPage: true,
  }
  await rendered.rerenderAsync(
    element({
      ...mockProps,
      onAdd: uri => {
        mockOnAdd(uri)
      },
    }),
  )
  expect(rendered.getByText('You have no lists.')).toBeTruthy()
  expect(rendered.getByText('loading lg')).toBeTruthy()
  mockQuery = {...mockQuery, data: mockQueryData, isFetchingNextPage: false}
  await rendered.rerenderAsync(element({...mockProps, profile: undefined}))
  expect(rendered.queryByText('Friends')).toBeNull()
  expect(lastFlat().data).toHaveLength(2)
  await rendered.unmountAsync()
})

test('pagination consumes native sync throw and raw rejection without logging; locale updates', async () => {
  const rendered = await renderAsync(element())
  const raw = {arbitrary: Symbol('reason')}
  mockFetch.mockImplementationOnce(() => {
    // oxlint-disable-next-line typescript/only-throw-error -- Preserve original raw synchronous JS throw.
    throw raw
  })
  // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- Original catch ignores arbitrary rejection values.
  mockFetch.mockRejectedValueOnce(raw)
  for (let i = 0; i < 2; i++) {
    await act(async () => {
      expect(lastFlat().onEndReached()).toBeUndefined()
      await Promise.resolve()
    })
  }
  expect(mockFetch).toHaveBeenCalledTimes(2)
  for (const skip of [
    {isFetchingNextPage: true},
    {isError: true},
    {hasNextPage: false},
  ]) {
    mockQuery = {...mockQueryDefaults, ...skip}
    await rendered.rerenderAsync(
      element({
        ...mockProps,
        onAdd: uri => {
          mockOnAdd(uri)
        },
      }),
    )
    lastFlat().onEndReached()
  }
  expect(mockFetch).toHaveBeenCalledTimes(2)
  expect(mockLog).not.toHaveBeenCalled()
  await act(async () => {
    i18n.activate('de')
    await Promise.resolve()
  })
  expect(rendered.queryByText('User list by you')).toBeNull()
  expect(rendered.queryByText('Update Alice in Lists')).toBeNull()
  await rendered.unmountAsync()
})
