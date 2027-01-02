import {type PropsWithChildren} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {ViewHeader} from '#/view/com/util/ViewHeader'
import {ProfileFollowersScreen} from './ProfileFollowersScreen'
import {ProfileFollowsScreen} from './ProfileFollowsScreen'
import {ProfileLabelerLikedByScreen} from './ProfileLabelerLikedBy'

type P = Record<string, unknown>
let mockProfile: unknown
let mockResolvedDid: string | undefined
const mockResolve = jest.fn((_name: string) => ({data: mockResolvedDid}))
const mockQuery = jest.fn((_props: unknown) => ({data: mockProfile}))
const mockFollowers = jest.fn((_p: P) => {})
const mockFollows = jest.fn((_p: P) => {})
const mockLikedBy = jest.fn((_p: P) => {})
const mockContent = jest.fn((_p: P) => {})
const mockSlot = jest.fn((_p: P) => {})
const mockBack = jest.fn((_p: P) => {})

jest.mock('#/state/queries/resolveUri', () => ({
  useResolveDidQuery: (name: string) => mockResolve(name),
}))
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfileQuery: (p: unknown) => mockQuery(p),
}))
jest.mock('#/view/com/profile/ProfileFollowers', () => {
  const component = (p: P) => {
    'use no memo'
    mockFollowers(p)
    return <MockText>followers list</MockText>
  }
  return {ProfileFollowers: component, make: component}
})
jest.mock('#/view/com/profile/ProfileFollows', () => {
  const component = (p: P) => {
    'use no memo'
    mockFollows(p)
    return <MockText>following list</MockText>
  }
  return {ProfileFollows: component, make: component}
})
jest.mock('#/components/LikedByList', () => {
  const component = (p: P) => {
    'use no memo'
    mockLikedBy(p)
    return <MockText>liked by list</MockText>
  }
  return {LikedByList: component, make: component}
})
jest.mock('#/components/Layout', () => ({
  Screen: ({children, testID}: PropsWithChildren<{testID?: string}>) => (
    <MockView testID={testID}>{children}</MockView>
  ),
  Header: {
    Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
    BackButton: (p: P) => {
      'use no memo'
      mockBack(p)
      return <MockText>back</MockText>
    },
    Content: (p: PropsWithChildren<P>) => {
      'use no memo'
      mockContent(p)
      return <MockView>{p.children}</MockView>
    },
    TitleText: ({children}: PropsWithChildren) => (
      <MockText>{children}</MockText>
    ),
    SubtitleText: ({children}: PropsWithChildren) => (
      <MockText>{children}</MockText>
    ),
    Slot: (p: PropsWithChildren<P>) => {
      'use no memo'
      mockSlot(p)
      return <MockView>{p.children}</MockView>
    },
  },
}))
function reset() {
  jest.clearAllMocks()
  mockProfile = undefined
  mockResolvedDid = undefined
}
const routeName = 'person.example'
const followerProps = {route: {params: {name: routeName}}} as Parameters<
  typeof ProfileFollowersScreen
>[0]
const followsProps = {route: {params: {name: routeName}}} as Parameters<
  typeof ProfileFollowsScreen
>[0]
const likedByProps = {route: {params: {name: routeName}}} as Parameters<
  typeof ProfileLabelerLikedByScreen
>[0]

describe.each([
  [
    'port',
    ProfileFollowersScreen,
    ProfileFollowsScreen,
    ProfileLabelerLikedByScreen,
    ViewHeader,
  ],
] as const)(
  'profile list routes %s',
  (_name, Followers, Follows, LikedBy, Header) => {
    beforeEach(reset)
    test.each(['en', 'de'])(
      'preserves profile resolution, normalized display name and visible counts (%s)',
      async locale => {
        i18n.loadAndActivate({locale, messages: locale === 'en' ? en : de})
        const t = await renderAsync(
          <I18nProvider i18n={i18n}>
            <Followers {...followerProps} />
          </I18nProvider>,
        )
        expect(mockResolve).toHaveBeenCalledWith(routeName)
        expect(mockQuery).toHaveBeenCalledWith({did: undefined})
        expect(mockFollowers).toHaveBeenCalledWith({name: routeName})
        expect(mockContent.mock.calls.at(-1)?.[0].children).toBeUndefined()
        expect(t.getByTestId('profileFollowersScreen')).toBeTruthy()
        expect(t.getByText('followers list')).toBeTruthy()
        expect(mockBack).toHaveBeenCalledWith({})
        await t.unmountAsync()
        mockResolvedDid = 'did:plc:owner'
        mockProfile = {
          handle: routeName,
          displayName: '',
          followersCount: 1,
          followsCount: 7,
        }
        const f = await renderAsync(
          <I18nProvider i18n={i18n}>
            <Followers {...followerProps} />
          </I18nProvider>,
        )
        expect(mockQuery).toHaveBeenCalledWith({did: mockResolvedDid})
        expect(f.getByText(routeName)).toBeTruthy()
        expect(
          f.getByText(locale === 'en' ? '1 follower' : '1 Follower'),
        ).toBeTruthy()
        await f.unmountAsync()
        const following = await renderAsync(
          <I18nProvider i18n={i18n}>
            <Follows {...followsProps} />
          </I18nProvider>,
        )
        expect(following.getByText(routeName)).toBeTruthy()
        expect(following.getByTestId('profileFollowsScreen')).toBeTruthy()
        expect(mockFollows).toHaveBeenCalledWith({name: routeName})
        expect(
          following.getByText(locale === 'en' ? '7 following' : '7 Folge ich'),
        ).toBeTruthy()
        await following.unmountAsync()
      },
    )

    test('preserves null profile child and nullish count fallback, ignores unused legacy props', async () => {
      i18n.loadAndActivate({locale: 'en', messages: en})
      mockProfile = null
      const empty = await renderAsync(
        <I18nProvider i18n={i18n}>
          <Followers {...followerProps} />
        </I18nProvider>,
      )
      expect(mockContent.mock.calls.at(-1)?.[0].children).toBeNull()
      await empty.unmountAsync()
      mockProfile = {
        handle: routeName,
        displayName: 'Display',
        followersCount: null,
      }
      const t = await renderAsync(
        <I18nProvider i18n={i18n}>
          <Followers {...followerProps} />
        </I18nProvider>,
      )
      expect(t.getByText('Display')).toBeTruthy()
      expect(t.getByText('0 followers')).toBeTruthy()
      await t.unmountAsync()

      const renderButton = jest.fn(() => <MockText>action</MockText>)
      const h = await renderAsync(
        <Header
          title="Legacy"
          subtitle="ignored"
          showOnDesktop={false}
          showBorder={false}
          renderButton={renderButton}
        />,
      )
      expect(renderButton).toHaveBeenCalledTimes(1)
      expect(h.getByText('Legacy')).toBeTruthy()
      expect(h.getByText('action')).toBeTruthy()
      expect(h.queryByText('ignored')).toBeNull()
      await h.unmountAsync()
      const absent = await renderAsync(<Header title="No action" />)
      expect(mockSlot.mock.calls.at(-1)?.[0].children).toBeNull()
      await absent.unmountAsync()
      const nullish = await renderAsync(
        <Header
          title="Null action"
          renderButton={null as unknown as () => React.ReactElement}
        />,
      )
      expect(mockSlot.mock.calls.at(-1)?.[0].children).toBeNull()
      await nullish.unmountAsync()
      const returnsUndefined = await renderAsync(
        <Header
          title="Undefined return"
          renderButton={() => undefined as unknown as React.ReactElement}
        />,
      )
      expect(mockSlot.mock.calls.at(-1)?.[0].children).toBeNull()
      await returnsUndefined.unmountAsync()
    })

    test('passes exact ATProto URI and localized legacy header', async () => {
      i18n.loadAndActivate({locale: 'en', messages: en})
      const t = await renderAsync(
        <I18nProvider i18n={i18n}>
          <LikedBy {...likedByProps} />
        </I18nProvider>,
      )
      expect(mockLikedBy).toHaveBeenCalledWith({
        uri: 'at://person.example/app.bsky.labeler.service/self',
      })
      expect(t.getByText('Liked By')).toBeTruthy()
      expect(t.getByText('liked by list')).toBeTruthy()
      await t.unmountAsync()
    })
  },
)
