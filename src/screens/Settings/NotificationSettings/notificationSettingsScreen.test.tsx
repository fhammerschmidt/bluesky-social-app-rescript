import {
  type ComponentProps,
  createContext,
  type PropsWithChildren,
  useContext as mockUseContext,
  useRef as mockUseRef,
} from 'react'
import {
  Linking,
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEventAsync, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type NotificationSettingsDialog} from '#/components/dialogs/NotificationSettingsDialog'
import {LegacyNotificationSettingsScreen} from '../LegacyNotificationSettings'
import {NotificationSettingsScreen} from '../NotificationSettings'

type DialogProps = ComponentProps<typeof NotificationSettingsDialog>
type Control = DialogProps['control']
type Pref = {include?: string; list?: boolean; push: boolean}
type NotifQuery = {data?: Record<string, Pref>; isError: boolean}
type Permissions = {granted: boolean; canAskAgain: boolean; status?: string}
type QueryOptions = {
  queryKey: string[]
  queryFn: () => Promise<Permissions | null>
}
type ButtonProps = {
  label: string
  onPress: () => void
  accessibilityHint?: string
  children?:
    | React.ReactNode
    | ((args: {hovered: boolean; pressed: boolean}) => React.ReactNode)
}
const mockEpochContext = createContext(0)
let epoch = 0
let mockAppQuery: NotifQuery, mockChatQuery: NotifQuery
let mockPermissions: Permissions | null | undefined
let mockPlatform: 'android' | 'ios' | 'web'
let mockAppState: string
const mockQuery = jest.fn((_params: QueryOptions) => {})
const mockRefetch = jest.fn(() => Promise.resolve())
const mockGet = jest.fn<Promise<Permissions>, []>()
const mockRequest = jest.fn<Promise<Permissions>, [unknown]>()
const mockSetData = jest.fn((_key: string[], _response: Permissions) => {})
const mockQueryClient = {setQueryData: mockSetData}
const mockDialog = jest.fn((_props: DialogProps) => {})
const mockControls: Control[] = []
const mockButton = jest.fn((_props: ButtonProps) => {})
const mockLink = jest.fn((_props: {label: string; to: {screen: string}}) => {})
const mockFocus = jest.fn((_callback: () => void) => {})
const mockAtoms = new Proxy(
  {},
  {
    get: (_target, key) =>
      key === 'pl_xl'
        ? {paddingLeft: 24}
        : key === 'gap_sm'
          ? {gap: 8}
          : {atom: String(key)},
  },
)
const mockTheme = {
  palette: {contrast_500: 'gray', contrast_300: 'silver', negative_500: 'red'},
  atoms: {
    text: {color: 'black'},
    text_contrast_medium: {color: 'gray'},
    border_contrast_low: {borderColor: 'edge'},
  },
}

jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
}))
jest.mock('#/env', () => ({
  get IS_ANDROID() {
    return mockPlatform === 'android'
  },
  get IS_IOS() {
    return mockPlatform === 'ios'
  },
  get IS_WEB() {
    return mockPlatform === 'web'
  },
}))
jest.mock('#/lib/appState', () => ({
  useAppState: () => {
    mockUseContext(mockEpochContext)
    return mockAppState
  },
}))
jest.mock('@tanstack/react-query', () => ({
  useQueryClient: () => mockQueryClient,
  useQuery: (params: QueryOptions) => {
    mockUseContext(mockEpochContext)
    mockQuery(params)
    return {data: mockPermissions, refetch: mockRefetch}
  },
}))
jest.mock('expo-notifications', () => ({
  getPermissionsAsync: () => mockGet(),
  requestPermissionsAsync: (options: unknown) => mockRequest(options),
}))
jest.mock('@react-navigation/native', () => ({
  useFocusEffect: (callback: () => void) => mockFocus(callback),
}))
jest.mock('#/state/queries/notifications/notificationSettingsQuery', () => ({
  useNotificationSettingsQuery: () => {
    mockUseContext(mockEpochContext)
    return mockAppQuery
  },
  useChatNotificationSettingsQuery: () => {
    mockUseContext(mockEpochContext)
    return mockChatQuery
  },
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => {
    const ref = mockUseRef<Control | undefined>(undefined)
    if (!ref.current) {
      ref.current = {
        id: String(mockControls.length),
        ref: {current: null},
        open: jest.fn(),
        close: jest.fn(),
      }
      mockControls.push(ref.current)
    }
    return ref.current
  },
}))
jest.mock('#/components/dialogs/NotificationSettingsDialog', () => {
  const make = (props: DialogProps) => {
    mockDialog(props)
    return null
  }
  return {make, NotificationSettingsDialog: make}
})
jest.mock('#/components/Layout', () => ({
  Screen: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Header: {
    Outer: ({children}: PropsWithChildren) => <>{children}</>,
    BackButton: () => null,
    Content: ({children}: PropsWithChildren) => <>{children}</>,
    TitleText: ({children}: PropsWithChildren) => (
      <MockText>{children}</MockText>
    ),
    Slot: () => null,
  },
  Content: ({children}: PropsWithChildren) => <>{children}</>,
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Button', () => ({
  Button: (props: ButtonProps) => {
    mockButton(props)
    return (
      <MockPressable
        accessibilityLabel={props.label}
        accessibilityHint={props.accessibilityHint ?? ''}
        onPress={props.onPress}>
        {typeof props.children === 'function'
          ? props.children({hovered: false, pressed: false})
          : props.children}
      </MockPressable>
    )
  },
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/Link', () => ({
  Link: (props: {
    label: string
    to: {screen: string}
    children: (args: {hovered: boolean; pressed: boolean}) => React.ReactNode
  }) => {
    mockLink(props)
    return (
      <MockView>{props.children({hovered: false, pressed: false})}</MockView>
    )
  },
}))
jest.mock('#/components/Admonition', () => ({
  Admonition: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/Skeleton', () => ({
  Text: () => <MockView testID="skeleton" />,
}))
jest.mock('#/components/icons/SvgIconChevron', () => ({
  ChevronRight_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconAt', () => ({
  At_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconBellRinging', () => ({
  BellRinging_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconBubble', () => ({
  Bubble_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconEnvelope', () => ({
  Envelope_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconHaptic', () => ({
  Haptic_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconHeart2', () => ({
  Heart2_Stroke2_Corner0_Rounded: () => null,
  LikeRepost_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconMessage', () => ({
  Message_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconPerson', () => ({
  PersonPlus_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconQuote', () => ({
  CloseQuote_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconRepost', () => ({
  Repost_Stroke2_Corner2_Rounded: () => null,
  RepostRepost_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconShapes', () => ({
  Shapes_Stroke2_Corner0_Rounded: () => null,
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
const Wrapper = ({children}: PropsWithChildren) => (
  <mockEpochContext.Provider value={epoch}>
    <I18nProvider i18n={i18n}>{children}</I18nProvider>
  </mockEpochContext.Provider>
)
const props = {} as ComponentProps<typeof NotificationSettingsScreen>
let sendIntent: jest.SpyInstance, openSettings: jest.SpyInstance
beforeEach(() => {
  jest.clearAllMocks()
  epoch = 0
  mockAppQuery = {isError: false}
  mockChatQuery = {isError: false}
  mockPermissions = undefined
  mockPlatform = 'android'
  mockAppState = 'background'
  mockControls.length = 0
  mockGet.mockResolvedValue({granted: false, canAskAgain: true})
  mockRequest.mockResolvedValue({granted: true, canAskAgain: false})
  sendIntent = jest.spyOn(Linking, 'sendIntent').mockResolvedValue(undefined)
  openSettings = jest
    .spyOn(Linking, 'openSettings')
    .mockResolvedValue(undefined)
  i18n.activate('en')
})
afterEach(() => {
  sendIntent.mockRestore()
  openSettings.mockRestore()
})
function queryOptions() {
  const opts = mockQuery.mock.calls.at(-1)?.[0]
  if (!opts) throw Error('Missing permission query')
  return opts
}

test('native permission query/request preserves exact iOS options, raw response cache and foreground refetch', async () => {
  mockPermissions = {granted: false, canAskAgain: true}
  const screen = await renderAsync(
    <Wrapper>
      <NotificationSettingsScreen {...props} />
    </Wrapper>,
  )
  expect(queryOptions().queryKey).toEqual(['notification-permissions'])
  expect(await queryOptions().queryFn()).toEqual({
    granted: false,
    canAskAgain: true,
  })
  expect(mockGet).toHaveBeenCalledTimes(1)
  expect(mockRefetch).not.toHaveBeenCalled()
  mockAppState = 'active'
  epoch++
  await screen.rerenderAsync(
    <Wrapper>
      <NotificationSettingsScreen {...props} />
    </Wrapper>,
  )
  expect(mockRefetch).toHaveBeenCalledTimes(1)
  epoch++
  await screen.rerenderAsync(
    <Wrapper>
      <NotificationSettingsScreen {...props} />
    </Wrapper>,
  )
  expect(mockRefetch).toHaveBeenCalledTimes(1)
  const response = {
    granted: true,
    canAskAgain: false,
    status: 'granted',
    extra: 'native',
  }
  mockRequest.mockResolvedValueOnce(response)
  await act(async () => {
    await fireEventAsync.press(
      screen.getByLabelText('Enable push notifications'),
    )
    await Promise.resolve()
  })
  expect(mockRequest).toHaveBeenLastCalledWith({
    ios: {
      allowAlert: true,
      allowBadge: true,
      allowSound: true,
      provideAppNotificationSettings: true,
    },
  })
  expect(mockSetData).toHaveBeenLastCalledWith(
    ['notification-permissions'],
    response,
  )
  expect(mockSetData.mock.calls.at(-1)?.[1]).toBe(response)
  expect(mockSetData.mock.contexts[0]).toBe(mockQueryClient)
  expect(sendIntent).not.toHaveBeenCalled()
  expect(openSettings).not.toHaveBeenCalled()
  mockPermissions = response
  epoch++
  await screen.rerenderAsync(
    <Wrapper>
      <NotificationSettingsScreen {...props} />
    </Wrapper>,
  )
  expect(screen.queryByLabelText('Enable push notifications')).toBeNull()
})

test('denied Android settings fallback and iOS settings; web does not call native permissions', async () => {
  mockPermissions = {granted: false, canAskAgain: false}
  const screen = await renderAsync(
    <Wrapper>
      <NotificationSettingsScreen {...props} />
    </Wrapper>,
  )
  await act(async () => {
    await fireEventAsync.press(
      screen.getByLabelText('Enable push notifications'),
    )
    await Promise.resolve()
  })
  expect(sendIntent).toHaveBeenLastCalledWith(
    'android.settings.APP_NOTIFICATION_SETTINGS',
    [{key: 'android.provider.extra.APP_PACKAGE', value: 'xyz.blueskyweb.app'}],
  )
  expect(openSettings).not.toHaveBeenCalled()
  sendIntent.mockRejectedValueOnce({raw: 'denied'})
  await act(async () => {
    await fireEventAsync.press(
      screen.getByLabelText('Enable push notifications'),
    )
    await Promise.resolve()
  })
  expect(openSettings).toHaveBeenCalledTimes(1)
  expect(mockRequest).not.toHaveBeenCalled()
  await screen.unmountAsync()
  mockPlatform = 'ios'
  const ios = await renderAsync(
    <Wrapper>
      <NotificationSettingsScreen {...props} />
    </Wrapper>,
  )
  await act(async () => {
    await fireEventAsync.press(ios.getByLabelText('Enable push notifications'))
    await Promise.resolve()
  })
  expect(openSettings).toHaveBeenCalledTimes(2)
  expect(sendIntent).toHaveBeenCalledTimes(2)
  await ios.unmountAsync()
  mockPlatform = 'web'
  mockPermissions = null
  const web = await renderAsync(
    <Wrapper>
      <NotificationSettingsScreen {...props} />
    </Wrapper>,
  )
  expect(await queryOptions().queryFn()).toBeNull()
  expect(mockGet).not.toHaveBeenCalled()
  expect(web.queryByLabelText('Enable push notifications')).toBeNull()
  expect(mockRequest).not.toHaveBeenCalled()
})

test('all eleven controls and actual preview/skeleton/error rows retain routing and exact dialog identities', async () => {
  const screen = await renderAsync(
    <Wrapper>
      <NotificationSettingsScreen {...props} />
    </Wrapper>,
  )
  expect(screen.getAllByTestId('skeleton')).toHaveLength(12)
  const names = [
    'like',
    'follow',
    'reply',
    'mention',
    'quote',
    'repost',
    'likeViaRepost',
    'repostViaRepost',
    'chat',
    'chatRequest',
    'starterpackJoined',
  ]
  expect(mockDialog.mock.calls.map(([p]) => p.name)).toEqual(names)
  expect(mockDialog.mock.calls.map(([p]) => p.control)).toEqual(mockControls)
  expect(mockLink).toHaveBeenCalledWith(
    expect.objectContaining({
      label: 'Settings for activity from others',
      to: {screen: 'ActivityNotificationSettings'},
    }),
  )
  expect(mockDialog.mock.calls.at(-1)?.[0]).toMatchObject({
    name: 'starterpackJoined',
    syncOthers: ['verified', 'unverified'],
    allowDisableInApp: false,
  })
  expect(
    mockDialog.mock.calls
      .filter(([p]) => p.name === 'chat' || p.name === 'chatRequest')
      .every(([p]) => p.allowDisableInApp === false),
  ).toBe(true)
  const labels = [
    'Settings for like notifications',
    'Settings for new follower notifications',
    'Settings for reply notifications',
    'Settings for mention notifications',
    'Settings for quote notifications',
    'Settings for repost notifications',
    'Settings for notifications for likes of your reposts',
    'Settings for notifications for reposts of your reposts',
    'Settings for notifications for new messages',
    'Settings for notifications for new message requests',
    'Settings for notifications for everything else',
  ]
  for (const [i, label] of labels.entries()) {
    expect(
      mockButton.mock.calls.find(([p]) => p.label === label)?.[0].onPress,
    ).toBe(mockControls[i].open)
    await fireEventAsync.press(screen.getByLabelText(label))
    expect(mockControls[i].open).toHaveBeenCalledTimes(1)
  }
  mockAppQuery = {
    data: {
      like: {list: true, push: true, include: 'all'},
      starterpackJoined: {list: true, push: false},
    },
    isError: false,
  }
  mockChatQuery = {isError: true}
  epoch++
  await screen.rerenderAsync(
    <Wrapper>
      <NotificationSettingsScreen {...props} />
    </Wrapper>,
  )
  expect(screen.queryAllByTestId('skeleton')).toHaveLength(0)
  expect(screen.getByText('In-app, push, everyone')).toBeTruthy()
  expect(screen.getByText('In-app')).toBeTruthy()
  expect(
    screen.getAllByText('Failed to load notification settings.'),
  ).toHaveLength(2)
  mockChatQuery = {
    data: {chat: {push: true, include: 'follows'}},
    isError: false,
  }
  epoch++
  await screen.rerenderAsync(
    <Wrapper>
      <NotificationSettingsScreen {...props} />
    </Wrapper>,
  )
  expect(screen.getByText('Push, people you follow')).toBeTruthy()
  expect(screen.queryByText('Failed to load notification settings.')).toBeNull()
  act(() => {
    i18n.activate('de')
  })
  expect(screen.queryByText('Likes')).toBeNull()
})

test('legacy notification route replacement runs on focus with stable callback and receiver', async () => {
  const replace = jest.fn()
  const navigation = {replace}
  const legacyProps = {navigation} as unknown as ComponentProps<
    typeof LegacyNotificationSettingsScreen
  >
  const screen = await renderAsync(
    <LegacyNotificationSettingsScreen {...legacyProps} />,
  )
  expect(replace).not.toHaveBeenCalled()
  const focus = mockFocus.mock.calls.at(-1)?.[0]
  focus?.()
  expect(replace).toHaveBeenCalledWith('NotificationSettings')
  expect(replace.mock.contexts[0]).toBe(navigation)
  await screen.rerenderAsync(
    <LegacyNotificationSettingsScreen {...legacyProps} />,
  )
  expect(mockFocus.mock.calls.at(-1)?.[0]).toBe(focus)
})
