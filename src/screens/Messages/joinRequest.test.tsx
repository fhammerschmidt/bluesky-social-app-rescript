import {
  createContext,
  type PropsWithChildren,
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

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type ChatInvitePreview} from '#/state/queries/join-links'
import {LoggedOutScreenState} from '#/view/com/auth/LoggedOut'
import {JoinRequest} from './JoinRequest'

const owner = {
  did: 'did:plc:owner' as const,
  handle: 'owner.test' as const,
  displayName: 'Owner',
}
const preview = {
  $type: 'chat.bsky.group.defs#joinLinkPreviewView',
  code: 'AbC1234',
  name: 'Group',
  owner,
  convoId: 'group',
  joinRule: 'anyone',
  memberCount: 1,
  memberLimit: 2,
  requireApproval: false,
} satisfies ChatInvitePreview
const opts: ModerationOpts = {
  userDid: 'did:plc:viewer',
  prefs: {
    adultContentEnabled: true,
    labels: {},
    labelers: [],
    mutedWords: [],
    hiddenPosts: [],
  },
}
type Input = {
  name: 'light' | 'dark' | 'dim'
  gtMobile: boolean
  gtTablet: boolean
  code?: string
  data?: {joinLinkPreviews: ChatInvitePreview[]}
  error: Error | null
  moderation?: ModerationOpts
}
let input: Input = {
  name: 'light',
  gtMobile: false,
  gtTablet: false,
  code: preview.code,
  error: null,
  moderation: opts,
}
const mockContext = createContext<Input>(input)
const mockQuery = jest.fn((_props: unknown) => {})
const mockImage = jest.fn((_props: {source: unknown; contentFit: string}) => {})
const mockAvatar = jest.fn((_props: unknown) => {})
const mockLogo = jest.fn((_props: unknown) => {})
const mockButton = jest.fn((_props: {label: string; color: string}) => {})
const mockMetrics = jest.fn((_name: string, _props: unknown) => {})
const mockAx = {metric: mockMetrics}
const mockTheme = {
  atoms: {
    text: {color: '#111'},
    text_contrast_high: {color: '#333'},
    text_contrast_medium: {color: '#555'},
    bg: {backgroundColor: '#fff'},
    bg_contrast_25: {backgroundColor: '#eee'},
    shadow_xl: {},
    border_contrast_low: {borderColor: '#ddd'},
  },
  palette: {primary_500: '#000'},
}
const setScreenState = jest.fn((_state: LoggedOutScreenState) => {})

jest.mock('#/alf', () => ({
  atoms: {},
  useTheme: () => ({...mockTheme, name: mockUseContext(mockContext).name}),
  useBreakpoints: () => {
    const {gtMobile, gtTablet} = mockUseContext(mockContext)
    return {gtMobile, gtTablet}
  },
}))
jest.mock('#/state/shell/landing', () => ({
  useActiveGroupChatJoinRequest: () => ({
    code: mockUseContext(mockContext).code,
  }),
}))
jest.mock('#/state/preferences/moderation-opts', () => ({
  useModerationOpts: () => mockUseContext(mockContext).moderation,
}))
jest.mock('#/state/queries/join-links', () => ({
  useJoinLinkPreviewsQuery: (props: unknown) => {
    mockQuery(props)
    const {data, error} = mockUseContext(mockContext)
    return {data, error}
  },
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAx}))
jest.mock('#/view/com/auth/LoggedOut', () => ({
  LoggedOutScreenState: {S_Login: 1, S_CreateAccount: 2},
}))
jest.mock('#/view/icons/LogomarkWithType', () => ({
  LogomarkWithType: (props: unknown) => {
    mockLogo(props)
    return null
  },
}))
jest.mock('expo-image', () => ({
  ImageBackground: (
    props: PropsWithChildren<{source: unknown; contentFit: string}>,
  ) => {
    mockImage(props)
    return <MockView>{props.children}</MockView>
  },
}))
jest.mock('#/components/AvatarBubbles', () => {
  const component = (props: unknown) => {
    mockAvatar(props)
    return null
  }
  return {AvatarBubbles: component, make: component}
})
jest.mock('#/components/ProfileBadges', () => {
  const component = () => null
  return {ProfileBadges: component, make: component}
})
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/Button', () => ({
  Button: (
    props: PropsWithChildren<{
      label: string
      accessibilityHint: string
      onPress: () => void
      color: string
      testID: string
    }>,
  ) => {
    mockButton(props)
    return (
      <MockPressable
        accessibilityLabel={props.label}
        accessibilityHint={props.accessibilityHint}
        onPress={props.onPress}
        testID={props.testID}>
        {props.children}
      </MockPressable>
    )
  },
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/icons/SvgIconChainLink', () => ({
  ChainLinkBroken_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconPerson', () => ({
  PersonGroup_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/logger', () => ({logger: {warn: jest.fn()}}))
jest.mock('../../../assets/images/chat-desktop-bg-dark.webp', () => 1)
jest.mock('../../../assets/images/chat-desktop-bg-dim.webp', () => 2)
jest.mock('../../../assets/images/chat-desktop-bg-light.webp', () => 3)
jest.mock('../../../assets/images/chat-mobile-bg-dark.webp', () => 4)
jest.mock('../../../assets/images/chat-mobile-bg-dim.webp', () => 5)
jest.mock('../../../assets/images/chat-mobile-bg-light.webp', () => 6)

const local = setupI18n({locale: 'en', messages: {en, de}})
const wrap = () => (
  <I18nProvider i18n={local}>
    <mockContext.Provider value={input}>
      <JoinRequest setScreenState={setScreenState} />
    </mockContext.Provider>
  </I18nProvider>
)
beforeEach(() => {
  jest.clearAllMocks()
  input = {
    name: 'light',
    gtMobile: false,
    gtTablet: false,
    code: preview.code,
    error: null,
    moderation: opts,
  }
  local.activate('en')
  globalI18n.load('en', en)
  globalI18n.activate('en')
})

it('preserves loading/invalid/success preview precedence, login actions, metric, moderated title and localization', async () => {
  const screen = await renderAsync(wrap())
  expect(screen.queryByTestId('signInButton')).toBeNull()
  expect(mockQuery.mock.calls.at(-1)![0]).toStrictEqual({
    codes: [preview.code],
    hasSession: false,
  })
  expect(mockMetrics).toHaveBeenCalledWith('groupchat:landingPage:view', {
    hasSession: false,
  })
  input = {...input, error: new Error('failed')}
  await screen.rerenderAsync(wrap())
  expect(screen.getByText('Chat invite link no longer available')).toBeTruthy()
  fireEvent.press(screen.getByTestId('signInButton'))
  fireEvent.press(screen.getByTestId('createAccountButton'))
  expect(setScreenState.mock.calls).toEqual([
    [LoggedOutScreenState.S_Login],
    [LoggedOutScreenState.S_CreateAccount],
  ])
  input = {
    ...input,
    error: null,
    data: {
      joinLinkPreviews: [
        {...preview, requireApproval: true, joinRule: 'followedByOwner'},
      ],
    },
  }
  await screen.rerenderAsync(wrap())
  expect(screen.getByText('Group')).toBeTruthy()
  expect(screen.getByText('1/2')).toBeTruthy()
  expect(screen.getByText(/Only people Owner follows can join/)).toBeTruthy()
  expect(mockAvatar.mock.calls.at(-1)![0]).toStrictEqual({
    profiles: [owner],
    count: 1,
    size: 135,
  })
  expect(mockMetrics).toHaveBeenCalledTimes(1)
  act(() => local.activate('de'))
  expect(screen.getByTestId('signInButton')).toBeTruthy()
  input = {...input, moderation: undefined}
  await screen.rerenderAsync(wrap())
  expect(screen.queryByText('Group')).toBeNull()
})

it('uses all six exact responsive theme assets and original dark-mode action colors', async () => {
  input = {...input, data: {joinLinkPreviews: [preview]}}
  const screen = await renderAsync(wrap())
  for (const [name, gtMobile, source] of [
    ['dark', true, 1],
    ['dim', true, 2],
    ['light', true, 3],
    ['dark', false, 4],
    ['dim', false, 5],
    ['light', false, 6],
  ] as const) {
    input = {...input, name, gtMobile, gtTablet: gtMobile}
    await screen.rerenderAsync(wrap())
    expect(mockImage.mock.calls.at(-1)![0]).toMatchObject({
      source,
      contentFit: gtMobile ? 'contain' : 'cover',
    })
    expect(mockButton.mock.calls.at(-1)![0].color).toBe(
      name === 'light' ? 'secondary' : 'secondary_inverted',
    )
  }
})
