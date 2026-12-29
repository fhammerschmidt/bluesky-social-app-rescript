import {type ComponentType, type ReactElement, type ReactNode} from 'react'
import {
  Keyboard,
  Pressable as MockPressable,
  View as MockView,
} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as en} from '#/locale/locales/en/messages'

const mockCompose = jest.fn()
const mockCloseAll = jest.fn()
const mockEmailOpen = jest.fn(
  (_screen: {id: string; instructions: ReactElement[]}) => {},
)
const mockRequireAuth = jest.fn((callback: () => void) => callback())
const mockOwn = {did: 'did:plc:owner', handle: 'owner.test'}
let mockNeedsEmailVerification = false
const mockSession = {
  useSession: () => ({hasSession: true, currentAccount: mockOwn}),
  useRequireAuth: () => mockRequireAuth,
}

jest.mock('#/state/session', () => mockSession)
jest.mock('#/state/session/SessionContexts', () => mockSession)
jest.mock('#/state/shell/ShellComposerState', () => ({
  useOpenComposer: () => ({openComposer: mockCompose}),
}))
jest.mock('#/state/emailVerification', () => ({
  useEmail: () => ({needsEmailVerification: mockNeedsEmailVerification}),
}))
jest.mock('#/state/ActiveElements', () => ({
  useCloseAllActiveElements: () => mockCloseAll,
}))
jest.mock('#/components/dialogs/EmailDialog', () => ({
  EmailDialogScreenID: {Verify: 'Verify'},
  useEmailDialogControl: () => ({open: mockEmailOpen}),
}))
jest.mock('#/components/dialogs/GlobalDialogControls', () => ({
  useEmailDialogControl: () => ({open: mockEmailOpen}),
}))
jest.mock('#/state/cache/profileShadow', () => ({
  useProfileShadow: (x: unknown) => x,
}))
jest.mock('#/state/queries/labeler', () => ({
  useLabelerInfoQuery: () => ({data: undefined, error: null, isLoading: false}),
}))
jest.mock('#/lib/hooks/useSetTitle', () => ({useSetTitle: () => {}}))
jest.mock('#/state/events', () => ({listenSoftReset: () => () => {}}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => ({navigate: jest.fn()}),
  useFocusEffect: () => {},
}))
jest.mock('#/alf', () => ({
  useTheme: () => ({
    atoms: {bg: {backgroundColor: 'white'}},
    palette: {white: 'white'},
  }),
  useBreakpoints: () => ({gtMobile: false}),
}))
jest.mock('#/screens/Profile/ProfileDescription', () => ({
  use: () => ({TAG: 'Resolved', _0: {text: '', richText: {text: ''}}}),
  value: (state: {_0: unknown}) => state._0,
}))
jest.mock('#/components/moderation/ScreenHider', () => ({
  make: ({children}: {children: ReactNode}) => <MockView>{children}</MockView>,
}))
jest.mock('#/screens/Profile/Header', () => ({make: () => null}))
jest.mock('#/screens/Profile/Sections/Labels', () => ({make: () => null}))
jest.mock('#/view/com/lists/ProfileLists', () => ({make: () => null}))
jest.mock('#/view/com/feeds/ProfileFeedgens', () => ({make: () => null}))
jest.mock('#/components/StarterPack/ProfileStarterPacks', () => ({
  make: () => null,
}))
jest.mock('#/screens/Profile/Sections/Feed', () => ({
  make: ({
    feed,
    emptyStateButton,
  }: {
    feed: string
    emptyStateButton?: {onPress: () => void}
  }) =>
    emptyStateButton ? (
      <MockPressable
        testID={`empty-${feed}`}
        onPress={emptyStateButton.onPress}
      />
    ) : null,
}))
jest.mock('#/view/com/pager/PagerWithHeader', () => ({
  make: ({
    children,
  }: {
    children: Array<
      (p: {
        headerHeight: number
        isFocused: boolean
        scrollElRef: {current: null}
      }) => ReactNode
    >
  }) => (
    <MockView>
      {children.map((child, index) => (
        <MockView key={index}>
          {child({
            headerHeight: 0,
            isFocused: index === 0,
            scrollElRef: {current: null},
          })}
        </MockView>
      ))}
    </MockView>
  ),
}))
jest.mock(
  '@bsky.app/react-native-scroll-forwarder/src/ScrollForwarderView',
  () => ({ScrollForwarderView: () => null}),
)
jest.mock('#/view/com/util/fab/FAB', () => {
  const mockComponent = ({
    testID,
    onPress,
  }: {
    testID: string
    onPress: () => void
  }) => <MockPressable testID={testID} onPress={onPress} />
  return {FAB: mockComponent, make: mockComponent}
})
// Actual profile planner, guarded composer hook and email verification hook.
// Leaf visuals are mocked so the test cannot open a real dialog or composer.
const {make: ProfileScreenLoaded} = jest.requireActual<{
  make: ComponentType<{
    profile: {did: string; handle: string}
    moderationOpts: unknown
    hideBackButton: boolean
    isPlaceholderProfile: boolean
  }>
}>('#/screens/Profile/ProfileScreenLoaded')
const moderationOpts = {
  userDid: mockOwn.did,
  prefs: {
    adultContentEnabled: false,
    labels: {},
    labelers: [],
    mutedWords: [],
    hiddenPosts: [],
  },
}

beforeEach(() => {
  i18n.loadAndActivate({locale: 'en', messages: en})
  jest.clearAllMocks()
})

test.each([false, true])(
  'profile FAB and own-profile empty-state composer respect email verification: required=%s',
  async needsVerification => {
    mockNeedsEmailVerification = needsVerification
    const keyboard = jest
      .spyOn(Keyboard, 'dismiss')
      .mockImplementation(() => {})
    try {
      for (const own of [false, true]) {
        const profile = own
          ? mockOwn
          : {did: 'did:plc:other', handle: 'other.test'}
        const h = await renderAsync(
          <I18nProvider i18n={i18n}>
            <ProfileScreenLoaded
              profile={profile}
              moderationOpts={moderationOpts}
              hideBackButton={false}
              isPlaceholderProfile={false}
            />
          </I18nProvider>,
        )
        try {
          act(() => fireEvent.press(h.getByTestId('composeFAB')))
          if (own)
            act(() =>
              fireEvent.press(
                h.getByTestId(
                  `empty-author|${profile.did}|posts_and_author_threads`,
                ),
              ),
            )
          if (needsVerification) {
            expect(mockCompose).not.toHaveBeenCalled()
            expect(mockCloseAll).toHaveBeenCalledTimes(own ? 2 : 1)
            expect(keyboard).toHaveBeenCalledTimes(own ? 2 : 1)
            expect(mockEmailOpen).toHaveBeenCalledTimes(own ? 2 : 1)
            for (const [screen] of mockEmailOpen.mock.calls) {
              expect(screen.id).toBe('Verify')
              expect(screen.instructions[0].key).toBe('pre-compose')
            }
          } else {
            expect(mockEmailOpen).not.toHaveBeenCalled()
            expect(mockCompose).toHaveBeenCalledTimes(own ? 2 : 1)
            expect(mockCompose).toHaveBeenCalledWith(
              own
                ? {logContext: 'ProfileFeed'}
                : {logContext: 'ProfileFeed', mention: profile.handle},
            )
          }
        } finally {
          await h.unmountAsync()
        }
        jest.clearAllMocks()
      }
    } finally {
      keyboard.mockRestore()
    }
  },
)
