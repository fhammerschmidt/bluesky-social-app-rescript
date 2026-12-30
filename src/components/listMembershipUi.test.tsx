import {
  createContext,
  createElement as mockCreateElement,
  type PropsWithChildren,
  type ReactNode,
  useContext as mockUseContext,
} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {type ModerationOpts} from '@bsky/sdk/moderation'
import {i18n as globalI18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {cleanError} from '#/lib/strings/errors'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type app} from '#/lexicons'
import type * as bsky from '#/types/bsky'
import {type DialogControlProps} from './Dialog'
import {ListAddRemoveUsersDialog} from './dialogs/lists/ListAddRemoveUsersDialog'
import {type ProfileItem} from './dialogs/SearchablePeopleList'
import {ListFooter, ListMaybePlaceholder} from './Lists'
const mockProfile = {
  did: 'did:plc:alice' as const,
  handle: 'alice.test' as const,
  displayName: 'Alice',
}
const mockMod: ModerationOpts = {
  userDid: 'did:plc:viewer',
  prefs: {
    adultContentEnabled: true,
    labels: {},
    labelers: [],
    mutedWords: [],
    hiddenPosts: [],
  },
}
const list: app.bsky.graph.defs.ListView = {
  uri: 'at://did:plc:viewer/app.bsky.graph.list/list',
  cid: 'bafylist',
  name: 'List',
  purpose: 'app.bsky.graph.defs#curatelist',
  creator: mockProfile,
  indexedAt: '2026-01-01T00:00:00.000Z',
}
const membership: app.bsky.graph.defs.ListItemView = {
  uri: 'at://did:plc:viewer/app.bsky.graph.listitem/1',
  subject: mockProfile,
}
type Data = {
  members?: app.bsky.graph.defs.ListItemView[]
  mod?: ModerationOpts
  adding?: boolean
  removing?: boolean
  gtMobile?: boolean
  gtTablet?: boolean
}
const mockData = createContext<Data>({})
const mockEvents: unknown[] = []
const mockAdd = jest.fn((args: unknown) => mockEvents.push(['add', args]))
const mockRemove = jest.fn((args: unknown) => mockEvents.push(['remove', args]))
const mockChange = jest.fn(
  (kind: 'add' | 'remove', profile: bsky.profile.AnyProfileView) => {
    mockEvents.push(['change', kind, profile])
  },
)
const mockToast = jest.fn((text: string, options?: unknown) =>
  mockEvents.push(['toast', text, options]),
)
type MutationOpts = {
  onSuccess: (data?: unknown) => void
  onError: (error: unknown) => void
}
const mockAddOptions = jest.fn((_opts: MutationOpts) => {})
const mockRemoveOptions = jest.fn((_opts: MutationOpts) => {})
const mockMembersQuery = jest.fn((_uri: string) => {})
const mockSearch = jest.fn(
  (_props: {
    title: string
    renderProfileCard: (item: ProfileItem) => ReactNode
  }) => {},
)
const mockButton = jest.fn(
  (_props: {
    label: string
    onPress?: () => unknown
    disabled?: boolean
    children?: ReactNode
  }) => {},
)
const mockError = jest.fn(
  (_props: {
    title?: string
    message?: string
    onRetry?: () => Promise<unknown>
    onGoBack?: () => void
    hideBackButton?: boolean
  }) => {},
)
const mockEmptyState = jest.fn(
  (_props: {message: string; icon?: unknown; button?: unknown}) => {},
)
const mockCentered = jest.fn(
  (_props: {
    sideBorders?: boolean
    topBorder?: boolean
    style?: unknown
    children?: ReactNode
  }) => {},
)
const mockOuter = jest.fn((_props: unknown) => {})
const control: DialogControlProps = {
  id: 'list',
  ref: {current: null},
  open: jest.fn(),
  close: jest.fn(),
}
const mockAtoms = {
  bg_contrast_25: {backgroundColor: '#eee'},
  text_contrast_medium: {color: '#777'},
  text_contrast_low: {color: '#aaa'},
  border_contrast_low: {borderColor: '#ddd'},
}
jest.mock('#/alf', () => ({
  atoms: {},
  useTheme: () => ({atoms: mockAtoms}),
  useBreakpoints: () => {
    const {gtMobile, gtTablet} = mockUseContext(mockData)
    return {gtMobile: !!gtMobile, gtTablet: !!gtTablet}
  },
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockUseContext(mockData).mod,
}))
jest.mock('#/state/queries/listMembersQueries', () => ({
  useAllListMembersQuery: (uri: string) => {
    mockMembersQuery(uri)
    return {data: mockUseContext(mockData).members}
  },
}))
jest.mock('#/state/queries/listMembershipsQueries', () => ({
  useListMembershipAddMutation: (opts: MutationOpts) => {
    mockAddOptions(opts)
    return {mutate: mockAdd, isPending: !!mockUseContext(mockData).adding}
  },
  useListMembershipRemoveMutation: (opts: MutationOpts) => {
    mockRemoveOptions(opts)
    return {mutate: mockRemove, isPending: !!mockUseContext(mockData).removing}
  },
}))
jest.mock('#/components/Toast', () => ({
  show: (text: string, options?: unknown) => mockToast(text, options),
}))
jest.mock('#/components/Dialog/DialogContent', () => {
  const dialog = jest.requireMock<typeof import('#/components/Dialog')>(
    '#/components/Dialog',
  )
  return {HandleView$make: dialog.Handle, CloseView$make: dialog.Close}
})
jest.mock('#/components/Dialog', () => ({
  Outer: (props: PropsWithChildren) => {
    mockOuter(props)
    return props.children
  },
  Handle: () => mockCreateElement(MockText, null, 'handle'),
}))
jest.mock('#/components/dialogs/SearchablePeopleList', () => ({
  SearchablePeopleList: (props: Parameters<typeof mockSearch>[0]) => {
    mockSearch(props)
    return mockCreateElement(
      MockView,
      null,
      props.renderProfileCard({
        type: 'profile',
        key: mockProfile.did,
        profile: mockProfile,
      }),
    )
  },
}))
jest.mock('#/components/ProfileCardMain', () => ({
  Header: ({children}: PropsWithChildren) => children,
  Avatar: () => null,
  Name: ({profile}: {profile: bsky.profile.AnyProfileView}) =>
    mockCreateElement(MockText, null, profile.displayName),
  Handle: ({profile}: {profile: bsky.profile.AnyProfileView}) =>
    mockCreateElement(MockText, null, profile.handle),
}))
jest.mock('#/components/Button', () => ({
  Button: (props: Parameters<typeof mockButton>[0]) => {
    mockButton(props)
    return mockCreateElement(
      MockPressable,
      {
        accessibilityLabel: props.label,
        onPress: props.onPress,
        disabled: props.disabled,
      },
      props.children,
    )
  },
  ButtonIcon: () => mockCreateElement(MockText, null, 'spinner'),
  ButtonText: ({children}: PropsWithChildren) =>
    mockCreateElement(MockText, null, children),
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/Loader', () => ({
  Loader: ({size}: {size: string}) =>
    mockCreateElement(MockText, null, `loading ${size}`),
}))
jest.mock('#/components/Error', () => {
  const mockComponentAlias = (props: Parameters<typeof mockError>[0]) => {
    'use no memo'
    mockError(props)
    return mockCreateElement(MockText, null, props.title || props.message)
  }
  return {Error: mockComponentAlias, make: mockComponentAlias}
})
jest.mock('#/view/com/util/EmptyState', () => {
  const mockComponentAlias = (props: Parameters<typeof mockEmptyState>[0]) => {
    'use no memo'
    mockEmptyState(props)
    return mockCreateElement(MockText, null, props.message)
  }
  return {EmptyState: mockComponentAlias, make: mockComponentAlias}
})
jest.mock('#/view/com/util/Views', () => {
  const centeredView = (props: Parameters<typeof mockCentered>[0]) => {
    mockCentered(props)
    return props.children
  }
  return {CenteredView: centeredView, Centered$make: centeredView}
})
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function wrap(data: Data, child: ReactNode) {
  return (
    <I18nProvider i18n={i18n}>
      <mockData.Provider value={data}>{child}</mockData.Provider>
    </I18nProvider>
  )
}
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  i18n.activate('en')
  globalI18n.load({en, de})
  globalI18n.activate('en')
})
const memberDialog = () => (
  <ListAddRemoveUsersDialog
    control={control}
    list={list}
    onChange={mockChange}
  />
)

test('list membership pending, first matching URI, mutations and raw callback ordering', async () => {
  const result = await renderAsync(wrap({mod: mockMod}, memberDialog()))
  expect(mockOuter.mock.lastCall?.[0]).toMatchObject({
    control,
    testID: 'listAddRemoveUsersDialog',
    nativeOptions: {fullHeight: true},
  })
  expect(mockMembersQuery).toHaveBeenLastCalledWith(list.uri)
  expect(mockSearch.mock.lastCall?.[0].title).toBe('Add people to list')
  expect(result.queryByLabelText('Add user to list')).toBeNull()
  await result.rerenderAsync(wrap({mod: mockMod, members: []}, memberDialog()))
  fireEvent.press(result.getByLabelText('Add user to list'))
  expect(mockEvents.at(-1)).toEqual([
    'add',
    {listUri: list.uri, actorDid: mockProfile.did},
  ])
  act(() =>
    mockAddOptions.mock.lastCall?.[0].onSuccess({
      uri: membership.uri,
      cid: 'cid',
    }),
  )
  expect(mockEvents.slice(-2)).toEqual([
    ['toast', 'Added to list', undefined],
    ['change', 'add', mockProfile],
  ])
  expect(mockChange.mock.lastCall?.[1]).toBe(mockProfile)
  await result.rerenderAsync(
    wrap(
      {
        mod: mockMod,
        members: [
          membership,
          {...membership, uri: 'at://did:plc:viewer/app.bsky.graph.listitem/2'},
        ],
      },
      memberDialog(),
    ),
  )
  fireEvent.press(result.getByLabelText('Remove user from list'))
  expect(mockEvents.at(-1)).toEqual([
    'remove',
    {
      listUri: list.uri,
      actorDid: mockProfile.did,
      membershipUri: membership.uri,
    },
  ])
  act(() => mockRemoveOptions.mock.lastCall?.[0].onSuccess())
  expect(mockEvents.slice(-2)).toEqual([
    ['toast', 'Removed from list', undefined],
    ['change', 'remove', mockProfile],
  ])
  const err = new Error('bad network')
  act(() => mockAddOptions.mock.lastCall?.[0].onError(err))
  expect(mockEvents.at(-1)).toEqual(['toast', cleanError(err), {type: 'error'}])
  await result.rerenderAsync(
    wrap({mod: mockMod, members: [membership], adding: true}, memberDialog()),
  )
  expect(result.getByText('spinner')).toBeTruthy()
  const before = mockRemove.mock.calls.length
  fireEvent.press(result.getByLabelText('Remove user from list'))
  expect(mockRemove.mock.calls).toHaveLength(before)
  await result.rerenderAsync(wrap({members: [membership]}, memberDialog()))
  expect(result.queryByLabelText('Remove user from list')).toBeNull()
})

test('footer chooses loading, raw retry, explicit end text and custom render in order', async () => {
  const retry = jest.fn(() => Promise.resolve('ok'))
  const renderEnd = jest.fn(() => <MockText>custom end</MockText>)
  const result = await renderAsync(
    wrap(
      {},
      <ListFooter
        isFetchingNextPage
        error="some error"
        onRetry={retry}
        showEndMessage
        renderEndMessage={renderEnd}
      />,
    ),
  )
  expect(result.getByText('loading xl')).toBeTruthy()
  expect(renderEnd).not.toHaveBeenCalled()
  await result.rerenderAsync(
    wrap(
      {},
      <ListFooter
        error="some error"
        onRetry={retry}
        showEndMessage
        renderEndMessage={renderEnd}
      />,
    ),
  )
  expect(result.getByText(cleanError('some error'))).toBeTruthy()
  expect(mockButton.mock.lastCall?.[0].onPress).toBe(retry)
  fireEvent.press(result.getByLabelText('Press to retry'))
  expect(retry).toHaveBeenCalledTimes(1)
  await result.rerenderAsync(
    wrap({}, <ListFooter showEndMessage renderEndMessage={renderEnd} />),
  )
  expect(result.getByText('custom end')).toBeTruthy()
  expect(renderEnd).toHaveBeenCalledTimes(1)
  await result.rerenderAsync(
    wrap({}, <ListFooter showEndMessage endMessageText="" />),
  )
  expect(result.queryByText('You have reached the end')).toBeNull()
  await result.rerenderAsync(wrap({}, <ListFooter showEndMessage />))
  expect(result.getByText('You have reached the end')).toBeTruthy()
  await result.rerenderAsync(
    wrap({}, <ListFooter showEndMessage hasNextPage />),
  )
  expect(result.queryByText('You have reached the end')).toBeNull()
})

test('placeholder precedence, breakpoints, raw callback and icon/button identity, German translation', async () => {
  const retry = jest.fn(() => Promise.resolve())
  const back = jest.fn()
  const icon = <MockText>icon</MockText>
  const button = {label: 'button', text: 'Press', onPress: back}
  const result = await renderAsync(
    wrap(
      {gtMobile: true, gtTablet: false},
      <ListMaybePlaceholder isLoading isError useEmptyState topBorder />,
    ),
  )
  expect(result.getByText('loading xl')).toBeTruthy()
  expect(mockCentered.mock.lastCall?.[0]).toMatchObject({
    sideBorders: true,
    topBorder: true,
  })
  await result.rerenderAsync(
    wrap(
      {gtMobile: true, gtTablet: true},
      <ListMaybePlaceholder isLoading sideBorders={false} topBorder />,
    ),
  )
  expect(mockCentered.mock.lastCall?.[0]).toMatchObject({
    sideBorders: false,
    topBorder: false,
  })
  await result.rerenderAsync(
    wrap(
      {},
      <ListMaybePlaceholder
        isLoading={false}
        isError
        useEmptyState
        errorTitle=""
        onRetry={retry}
        onGoBack={back}
        hideBackButton
      />,
    ),
  )
  expect(mockError.mock.lastCall?.[0]).toMatchObject({
    title: '',
    message: 'Something went wrong!',
    onRetry: retry,
    onGoBack: back,
    hideBackButton: true,
  })
  await result.rerenderAsync(
    wrap(
      {},
      <ListMaybePlaceholder
        isLoading={false}
        useEmptyState
        emptyType="results"
        emptyStateIcon={icon}
        emptyStateButton={button}
      />,
    ),
  )
  expect(mockEmptyState.mock.lastCall?.[0]).toMatchObject({
    message: 'No results found',
  })
  expect(mockEmptyState.mock.lastCall?.[0].icon).toBe(icon)
  expect(mockEmptyState.mock.lastCall?.[0].button).toBe(button)
  act(() => {
    i18n.activate('de')
    globalI18n.activate('de')
  })
  expect(result.queryByText('No results found')).toBeNull()
  await result.rerenderAsync(
    wrap({}, <ListMaybePlaceholder isLoading={false} noEmpty />),
  )
  expect(result.toJSON()).toBeNull()
})
