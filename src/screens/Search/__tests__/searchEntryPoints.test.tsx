import {type PropsWithChildren} from 'react'
import {View as MockView} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {ProfileSearchScreen} from '#/screens/Profile/ProfileSearch'
import {SearchScreen} from '#/screens/Search'
import {type SearchScreenShell} from '../Shell'

let mockDid: string | undefined
let mockProfile: {did: string; handle: string} | undefined
let mockCurrentAccount: {did: string} | undefined
const mockResolve = jest.fn((_name: string) => ({data: mockDid}))
const mockProfileQuery = jest.fn((_params: {did: string | undefined}) => ({
  data: mockProfile,
}))
const mockShell = jest.fn(
  (_props: Parameters<typeof SearchScreenShell>[0]) => {},
)
jest.mock('#/state/queries/resolveUri', () => ({
  useResolveDidQuery: (name: string) => mockResolve(name),
}))
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfileQuery: (params: {did: string | undefined}) =>
    mockProfileQuery(params),
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockCurrentAccount}),
}))
jest.mock('#/screens/Search/Shell', () => ({
  SearchScreenShell: (props: Parameters<typeof SearchScreenShell>[0]) => {
    mockShell(props)
    return <MockView testID={props.testID} />
  },
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function Wrapper({children}: PropsWithChildren) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
const searchProps = (route: unknown) =>
  ({route}) as Parameters<typeof SearchScreen>[0]
const profileProps = (name: string, q?: string) =>
  ({route: {params: {name, q}}}) as Parameters<typeof ProfileSearchScreen>[0]
beforeEach(() => {
  jest.clearAllMocks()
  mockDid = undefined
  mockProfile = undefined
  mockCurrentAccount = undefined
  i18n.activate('en')
})

test('explore search route entry preserves optional query and shell options', async () => {
  const view = await renderAsync(<SearchScreen {...searchProps(undefined)} />, {
    wrapper: Wrapper,
  })
  expect(mockShell).toHaveBeenLastCalledWith({
    queryParam: '',
    testID: 'searchScreen',
    isExplore: true,
  })
  await view.rerenderAsync(
    <SearchScreen {...searchProps({params: {q: 'cats'}})} />,
  )
  expect(mockShell).toHaveBeenLastCalledWith({
    queryParam: 'cats',
    testID: 'searchScreen',
    isExplore: true,
  })
})
test('profile search raw author fallback, resolution and self/other placeholder', async () => {
  const view = await renderAsync(
    <ProfileSearchScreen {...profileProps('alice.test')} />,
    {wrapper: Wrapper},
  )
  expect(mockResolve).toHaveBeenLastCalledWith('alice.test')
  expect(mockProfileQuery).toHaveBeenLastCalledWith({did: undefined})
  expect(mockShell).toHaveBeenLastCalledWith({
    navButton: 'back',
    inputPlaceholder: 'Search...',
    fixedParams: {author: 'alice.test'},
    queryParam: '',
    testID: 'searchPostsScreen',
  })
  mockDid = 'did:plc:a'
  mockProfile = {did: 'did:plc:a', handle: 'new.test'}
  await view.rerenderAsync(
    <ProfileSearchScreen {...profileProps('alice.test', 'cats')} />,
  )
  const previous = mockShell.mock.calls.at(-1)?.[0]
  expect(previous).toMatchObject({
    inputPlaceholder: "Search @new.test's posts",
    fixedParams: {author: 'new.test'},
    queryParam: 'cats',
  })
  expect(mockProfileQuery).toHaveBeenLastCalledWith({did: 'did:plc:a'})
  mockCurrentAccount = {did: 'did:plc:a'}
  await view.rerenderAsync(
    <ProfileSearchScreen {...profileProps('alice.test', 'cats')} />,
  )
  expect(mockShell.mock.calls.at(-1)?.[0].inputPlaceholder).toBe(
    'Search my posts',
  )
  expect(mockShell.mock.calls.at(-1)?.[0].fixedParams).toBe(
    previous?.fixedParams,
  )
})
