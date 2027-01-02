import {
  type ComponentProps,
  createContext,
  type PropsWithChildren,
  useContext as mockUseContext,
} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEventAsync, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {NotificationSettingsDialog} from '#/components/dialogs/NotificationSettingsDialog'
import {ActivityNotificationSettingsScreen} from './ActivityNotificationSettings'

type Pref = {list?: boolean; push: boolean; include?: string}
type Profile = {
  did: string
  handle: string
  displayName?: string
  viewer?: {activitySubscription?: {post: boolean; reply: boolean}}
}
type NotifQuery = {data?: Record<string, Pref>; isError: boolean}
type Activity = {
  data?: {pages: {subscriptions: Profile[]}[]}
  isPending: boolean
  isError: boolean
  error?: unknown
  isFetchingNextPage: boolean
  hasNextPage: boolean
}
type ControlsProps = {
  name: string
  syncOthers?: string[]
  preference?: Pref
  allowDisableInApp?: boolean
}
type ListProps = {
  data: Profile[]
  ListHeaderComponent: React.ReactNode
  ListEmptyComponent?: React.ReactNode
  ListFooterComponent: React.ReactNode
  keyExtractor: (profile: Profile) => string
  renderItem: (item: {item: Profile}) => React.ReactNode
  onEndReached: () => void
  onEndReachedThreshold: number
  windowSize: number
}
type FooterProps = {
  style: unknown
  error: string
  isFetchingNextPage: boolean
  onRetry: () => Promise<unknown>
  hasNextPage: boolean
}
type DialogControl = ComponentProps<
  typeof NotificationSettingsDialog
>['control']
type LinkProps = PropsWithChildren<{
  label: string
  to: {screen: string}
  style: unknown
}>
type ButtonProps = PropsWithChildren<{
  label: string
  onPress: () => void
  size?: string
  color?: string
  variant?: string
}>
const mockEpochContext = createContext(0)
let epoch = 0
let mockAppQuery: NotifQuery, mockChatQuery: NotifQuery, mockActivity: Activity
let mockModeration: {id: number} | undefined
let mockNative = true
const mockAppEnabled = jest.fn((_params?: {enabled: boolean}) => {})
const mockChatEnabled = jest.fn((_params?: {enabled: boolean}) => {})
const mockList = jest.fn((_props: ListProps) => {})
const mockControls = jest.fn((_props: ControlsProps) => {})
const mockFooter = jest.fn((_props: FooterProps) => {})
const mockFetch = jest.fn<Promise<unknown>, []>()
const mockLog = jest.fn((_label: string, _details: {message: unknown}) => {})
const mockOpen = jest.fn()
const mockClose = jest.fn()
const mockControl: DialogControl = {
  id: 'activity',
  ref: {current: null},
  open: mockOpen,
  close: mockClose,
}
const mockSubscribe = jest.fn(
  (_props: {
    profile: Profile
    moderationOpts: unknown
    control: DialogControl
    includeProfile: boolean
  }) => {},
)
const mockLink = jest.fn((_props: LinkProps) => {})
const mockButton = jest.fn((_props: ButtonProps) => {})
const mockOuter = jest.fn(
  (_props: {
    control: DialogControl
    nativeOptions: {preventExpansion: boolean}
  }) => {},
)
const mockScrollable = jest.fn((_props: {label: string; style: unknown}) => {})
const mockShadow = jest.fn((profile: Profile) => profile)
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
    text_contrast_high: {color: 'navy'},
    border_contrast_low: {borderColor: 'edge'},
  },
}

jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
  web: (style: unknown) => (mockNative ? undefined : style),
}))
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/state/queries/notifications/notificationSettingsQuery', () => ({
  isChatPreferenceName: (name: string) =>
    name === 'chat' || name === 'chatRequest',
  useNotificationSettingsQuery: (params?: {enabled: boolean}) => {
    mockUseContext(mockEpochContext)
    mockAppEnabled(params)
    return mockAppQuery
  },
  useChatNotificationSettingsQuery: (params?: {enabled: boolean}) => {
    mockUseContext(mockEpochContext)
    mockChatEnabled(params)
    return mockChatQuery
  },
}))
jest.mock('#/state/queries/ActivitySubscriptionsQueries', () => ({
  useActivitySubscriptionsQuery: () => {
    mockUseContext(mockEpochContext)
    return {...mockActivity, fetchNextPage: mockFetch}
  },
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => {
    mockUseContext(mockEpochContext)
    return mockModeration
  },
}))
jest.mock('#/state/cache/profileShadow', () => ({
  useProfileShadow: (profile: Profile) => mockShadow(profile),
}))
jest.mock('#/lib/strings/errors', () => ({
  cleanError: (error: unknown) => (error ? 'cleaned error' : ''),
}))
jest.mock('#/logger', () => ({
  logger: {
    error: (label: string, details: {message: unknown}) =>
      mockLog(label, details),
  },
}))
jest.mock('#/components/Dialog/DialogContent', () => {
  const dialog = jest.requireMock<typeof import('#/components/Dialog')>(
    '#/components/Dialog',
  )
  return {HandleView$make: dialog.Handle, CloseView$make: dialog.Close}
})
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => mockControl,
  Outer: (
    props: PropsWithChildren<{
      control: DialogControl
      nativeOptions: {preventExpansion: boolean}
    }>,
  ) => {
    mockOuter(props)
    return <MockView>{props.children}</MockView>
  },
  ScrollableInner: (
    props: PropsWithChildren<{label: string; style: unknown}>,
  ) => {
    mockScrollable(props)
    return <MockView>{props.children}</MockView>
  },
  Handle: () => null,
  Close: () => null,
}))
jest.mock(
  '#/screens/Settings/NotificationSettings/components/PreferenceControls',
  () => {
    const make = (props: ControlsProps) => {
      mockControls(props)
      return <MockView testID="controls" />
    }
    return {make, PreferenceControls: make}
  },
)
jest.mock('#/view/com/util/List', () => ({
  List: (props: ListProps) => {
    mockList(props)
    return (
      <MockView>
        {props.ListHeaderComponent}
        {props.data.length
          ? props.data.map(item => (
              <MockView key={props.keyExtractor(item)}>
                {props.renderItem({item})}
              </MockView>
            ))
          : props.ListEmptyComponent}
        {props.ListFooterComponent}
      </MockView>
    )
  },
}))
jest.mock('#/components/Lists', () => ({
  ListFooter: (props: FooterProps) => {
    mockFooter(props)
    return <MockView testID="footer" />
  },
}))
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
        accessibilityHint=""
        onPress={props.onPress}>
        {props.children}
      </MockPressable>
    )
  },
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/Link', () => ({
  Link: () => null,
  InlineLinkText: (props: LinkProps) => {
    mockLink(props)
    return <MockText>{props.children}</MockText>
  },
}))
jest.mock('#/components/Admonition', () => ({
  Admonition: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
  Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Row: ({children}: PropsWithChildren) => <>{children}</>,
  Icon: () => null,
  Content: ({children}: PropsWithChildren) => <>{children}</>,
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Loader', () => ({
  Loader: () => <MockView testID="loader" />,
}))
jest.mock('#/components/Skeleton', () => ({Text: () => null}))
jest.mock('#/components/icons/SvgIconChevron', () => ({
  ChevronRight_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconBellRinging', () => ({
  BellRinging_Stroke2_Corner0_Rounded: () => null,
  BellRinging_Filled_Corner0_Rounded: () => <MockView testID="bell" />,
}))
jest.mock('#/components/ProfileCardMain', () => ({
  Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Header: ({children}: PropsWithChildren) => <>{children}</>,
  Avatar: () => null,
  NameAndHandle: ({profile}: {profile: Profile}) => (
    <MockText>{profile.handle}</MockText>
  ),
}))
jest.mock('#/components/activity-notifications/SubscribeProfileDialog', () => {
  const SubscribeProfileDialog = (props: {
    profile: Profile
    moderationOpts: unknown
    control: DialogControl
    includeProfile: boolean
  }) => {
    mockSubscribe(props)
    return null
  }
  return {SubscribeProfileDialog, make: SubscribeProfileDialog}
})
const i18n = setupI18n({locale: 'en', messages: {en, de}})
const Wrapper = ({children}: PropsWithChildren) => (
  <mockEpochContext.Provider value={epoch}>
    <I18nProvider i18n={i18n}>{children}</I18nProvider>
  </mockEpochContext.Provider>
)
const screenProps = {} as ComponentProps<
  typeof ActivityNotificationSettingsScreen
>
const icon = () => null
beforeEach(() => {
  jest.clearAllMocks()
  epoch = 0
  mockAppQuery = {isError: false}
  mockChatQuery = {isError: false}
  mockActivity = {
    isPending: false,
    isError: false,
    isFetchingNextPage: false,
    hasNextPage: false,
  }
  mockModeration = undefined
  mockNative = true
  mockFetch.mockResolvedValue(undefined)
  mockShadow.mockImplementation(profile => profile)
  i18n.activate('en')
})
function result() {
  const p = mockList.mock.calls.at(-1)?.[0]
  if (!p) throw Error('Missing list')
  return p
}

test('activity header, empty/loading/error variants and real translated rich elements preserve route and component content', async () => {
  mockActivity.isPending = true
  const screen = await renderAsync(
    <Wrapper>
      <ActivityNotificationSettingsScreen {...screenProps} />
    </Wrapper>,
  )
  expect(screen.getByTestId('loader')).toBeTruthy()
  expect(screen.getByText('Activity from others')).toBeTruthy()
  expect(mockControls).toHaveBeenLastCalledWith(
    expect.objectContaining({name: 'subscribedPost', preference: undefined}),
  )
  expect(result()).toMatchObject({
    onEndReachedThreshold: 4,
    windowSize: 11,
    data: [],
  })
  expect(mockFooter.mock.calls.at(-1)?.[0]).toMatchObject({
    error: '',
    hasNextPage: false,
    onRetry: mockFetch,
    style: [{atom: 'border_transparent'}],
  })
  mockActivity = {...mockActivity, isPending: false}
  mockAppQuery = {
    data: {subscribedPost: {list: true, push: false}},
    isError: false,
  }
  epoch++
  await screen.rerenderAsync(
    <Wrapper>
      <ActivityNotificationSettingsScreen {...screenProps} />
    </Wrapper>,
  )
  expect(screen.queryByTestId('loader')).toBeNull()
  expect(screen.getByText('bell icon')).toBeTruthy()
  expect(screen.getByTestId('bell')).toBeTruthy()
  expect(screen.getByText('Settings → Privacy and Security')).toBeTruthy()
  expect(mockLink.mock.calls.at(-1)?.[0]).toMatchObject({
    label: 'Privacy and Security settings',
    to: {screen: 'ActivityPrivacySettings'},
  })
  expect(mockControls).toHaveBeenLastCalledWith(
    expect.objectContaining({
      name: 'subscribedPost',
      preference: mockAppQuery.data?.subscribedPost,
    }),
  )
  act(() => {
    i18n.activate('de')
  })
  expect(screen.queryByText('Settings → Privacy and Security')).toBeNull()
  expect(mockLink.mock.calls.at(-1)?.[0].to).toEqual({
    screen: 'ActivityPrivacySettings',
  })
  mockActivity = {...mockActivity, error: {message: 'failure'}, isError: true}
  mockAppQuery = {isError: true}
  epoch++
  await screen.rerenderAsync(
    <Wrapper>
      <ActivityNotificationSettingsScreen {...screenProps} />
    </Wrapper>,
  )
  expect(result().ListEmptyComponent).toBeUndefined()
  expect(screen.queryByTestId('bell')).toBeNull()
  expect(screen.queryByTestId('controls')).toBeNull()
  expect(mockFooter.mock.calls.at(-1)?.[0].error).toBe('cleaned error')
})

test('activity pagination guards, raw Promise rejection, stable callbacks, actual card shadow and edit props', async () => {
  const one: Profile = {
      did: 'did:plc:a',
      handle: 'a.test',
      displayName: 'Alpha',
      viewer: {activitySubscription: {post: true, reply: true}},
    },
    two: Profile = {
      did: 'did:plc:b',
      handle: 'b.test',
      viewer: {activitySubscription: {post: false, reply: true}},
    }
  const shadow = {...one, displayName: 'Shadow'}
  mockShadow.mockImplementation(profile => (profile === one ? shadow : profile))
  mockActivity = {
    data: {pages: [{subscriptions: [one]}, {subscriptions: [two]}]},
    isPending: false,
    isError: false,
    isFetchingNextPage: false,
    hasNextPage: true,
  }
  mockModeration = {id: 1}
  const screen = await renderAsync(
    <Wrapper>
      <ActivityNotificationSettingsScreen {...screenProps} />
    </Wrapper>,
  )
  expect(screen.getByText('Posts, Replies')).toBeTruthy()
  expect(screen.getByText('Replies')).toBeTruthy()
  expect(result().data).toEqual([one, two])
  expect(result().data[0]).toBe(one)
  expect(result().keyExtractor(one)).toBe(one.did)
  const first = result()
  epoch++
  await screen.rerenderAsync(
    <Wrapper>
      <ActivityNotificationSettingsScreen {...screenProps} />
    </Wrapper>,
  )
  expect(result().data).toBe(first.data)
  expect(result().renderItem).toBe(first.renderItem)
  expect(result().onEndReached).toBe(first.onEndReached)
  expect(
    mockSubscribe.mock.calls.find(([p]) => p.profile === shadow)?.[0],
  ).toMatchObject({
    profile: shadow,
    moderationOpts: mockModeration,
    control: mockControl,
    includeProfile: true,
  })
  expect(
    mockButton.mock.calls.find(
      ([p]) => p.label === 'Edit notifications from Shadow',
    )?.[0].onPress,
  ).toBe(mockOpen)
  await fireEventAsync.press(
    screen.getByLabelText('Edit notifications from Shadow'),
  )
  expect(mockOpen).toHaveBeenCalledTimes(1)
  const rejection = {reason: 'raw'}
  mockFetch.mockRejectedValueOnce(rejection)
  await act(async () => {
    result().onEndReached()
    await Promise.resolve()
  })
  expect(mockFetch).toHaveBeenCalledTimes(1)
  expect(mockLog).toHaveBeenLastCalledWith(
    'Failed to load more activity subscriptions',
    {message: rejection},
  )
  expect(mockLog.mock.calls.at(-1)?.[1].message).toBe(rejection)
  for (const partial of [
    {isFetchingNextPage: true},
    {hasNextPage: false, isFetchingNextPage: false},
    {hasNextPage: true, isError: true},
  ]) {
    mockActivity = {...mockActivity, ...partial}
    epoch++
    await screen.rerenderAsync(
      <Wrapper>
        <ActivityNotificationSettingsScreen {...screenProps} />
      </Wrapper>,
    )
    result().onEndReached()
  }
  expect(mockFetch).toHaveBeenCalledTimes(1)
  mockModeration = undefined
  epoch++
  await screen.rerenderAsync(
    <Wrapper>
      <ActivityNotificationSettingsScreen {...screenProps} />
    </Wrapper>,
  )
  expect(screen.queryByLabelText('Edit notifications from Shadow')).toBeNull()
})

test('notification dialog enables app/chat query separately, keeps own undefined props and native close receiver, no web done button', async () => {
  mockAppQuery = {
    data: {like: {list: true, push: false, include: 'all'}},
    isError: false,
  }
  mockChatQuery = {
    data: {chat: {push: true, include: 'follows'}},
    isError: true,
  }
  const screen = await renderAsync(
    <Wrapper>
      <NotificationSettingsDialog
        control={mockControl}
        name="like"
        icon={icon}
        titleText="Title"
        subtitleText="Subtitle"
      />
    </Wrapper>,
  )
  expect(mockAppEnabled).toHaveBeenLastCalledWith({enabled: true})
  expect(mockChatEnabled).toHaveBeenLastCalledWith({enabled: false})
  expect(mockOuter.mock.calls.at(-1)?.[0]).toMatchObject({
    control: mockControl,
    nativeOptions: {preventExpansion: true},
  })
  const last = mockControls.mock.calls.at(-1)?.[0]
  expect(last).toStrictEqual({
    name: 'like',
    syncOthers: undefined,
    preference: mockAppQuery.data?.like,
    allowDisableInApp: true,
  })
  expect(last?.preference).toBe(mockAppQuery.data?.like)
  await fireEventAsync.press(screen.getByLabelText('Close dialog'))
  expect(mockClose.mock.contexts[0]).toBe(mockControl)
  await screen.rerenderAsync(
    <Wrapper>
      <NotificationSettingsDialog
        control={mockControl}
        name="chat"
        icon={icon}
        titleText="Chat"
        subtitleText="Sub"
        allowDisableInApp={false}
      />
    </Wrapper>,
  )
  expect(mockAppEnabled).toHaveBeenLastCalledWith({enabled: false})
  expect(mockChatEnabled).toHaveBeenLastCalledWith({enabled: true})
  expect(screen.getByText('Failed to load notification settings.')).toBeTruthy()
  expect(screen.queryByTestId('controls')).toBeNull()
  mockChatQuery = {...mockChatQuery, isError: false}
  epoch++
  await screen.rerenderAsync(
    <Wrapper>
      <NotificationSettingsDialog
        control={mockControl}
        name="chat"
        icon={icon}
        titleText="Chat"
        subtitleText="Sub"
        allowDisableInApp={false}
      />
    </Wrapper>,
  )
  expect(mockControls.mock.calls.at(-1)?.[0]).toStrictEqual({
    name: 'chat',
    syncOthers: undefined,
    preference: mockChatQuery.data?.chat,
    allowDisableInApp: false,
  })
  await screen.unmountAsync()
  mockNative = false
  const web = await renderAsync(
    <Wrapper>
      <NotificationSettingsDialog
        control={mockControl}
        name="like"
        icon={icon}
        titleText="Title"
        subtitleText="Subtitle"
        syncOthers={['quote']}
      />
    </Wrapper>,
  )
  expect(web.queryByLabelText('Close dialog')).toBeNull()
  expect(mockScrollable.mock.calls.at(-1)?.[0].style).toEqual({maxWidth: 400})
  expect(mockControls.mock.calls.at(-1)?.[0].syncOthers).toEqual(['quote'])
})
