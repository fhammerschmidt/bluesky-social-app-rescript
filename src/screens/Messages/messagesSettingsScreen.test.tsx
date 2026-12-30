import {
  type ComponentProps,
  type PropsWithChildren,
  useRef as mockUseRef,
} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {fireEvent, render} from '@testing-library/react-native'

import {messages} from '#/locale/locales/en/messages'
import {MessagesSettingsScreenInner} from './MessagesSettings'

const mockMutate = jest.fn()
const mockSetPref = jest.fn()
const mockOpen = jest.fn()
const mockToast = jest.fn()
let mockOptions: {onError?: (error: Error) => void}
let mockGroups: {
  values: string[]
  disabled?: boolean
  onChange: (keys: string[]) => void
}[] = []
let mockSound: ((enabled: boolean) => void) | undefined
let mockLocked = false
let mockError = false
const mockProfile = {
  associated: {chat: {allowIncoming: 'all', allowGroupInvites: 'following'}},
}
const mockPreferences = {
  chat: {push: true, include: 'all'},
  chatRequest: {push: false, include: 'follows'},
}
const mockFeatures = {enabled: () => false, GroupChatsDisable: 'group'}
const mockTheme = {
  atoms: {
    text: {},
    text_contrast_high: {},
    text_contrast_medium: {},
    border_contrast_low: {},
  },
  palette: {},
  scheme: 'light',
}

jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: () => ({})}),
  useTheme: () => mockTheme,
  platform: ({default: value}: {default: string}) => value,
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({features: mockFeatures}),
}))
jest.mock('#/ageAssurance', () => ({
  useAgeAssurance: () => ({flags: {groupChatDisabled: mockLocked}}),
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: {did: 'did:plc:a'}}),
}))
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfileQuery: () => ({data: mockProfile}),
}))
jest.mock('#/state/queries/messages/actorDeclaration', () => ({
  useUpdateActorDeclaration: (options: typeof mockOptions) => {
    mockOptions = options
    return {mutate: mockMutate}
  },
}))
jest.mock('#/state/queries/notifications/notificationSettingsQuery', () => ({
  useChatNotificationSettingsQuery: () => ({
    data: mockPreferences,
    isError: mockError,
  }),
}))
jest.mock(
  '@bsky.app/expo-background-notification-handler/src/BackgroundNotificationHandlerProvider',
  () => ({
    useBackgroundNotificationPreferences: () => ({
      preferences: {playSoundChat: true},
      setPref: mockSetPref,
    }),
  }),
)
jest.mock('#/components/ageAssurance/AgeRestrictedScreen', () => {
  const make = ({children}: PropsWithChildren) => (
    <MockView>{children}</MockView>
  )
  return {make, AgeRestrictedScreen: make}
})
jest.mock('#/components/ageAssurance/useAgeAssuranceCopy', () => ({
  useAgeAssuranceCopy: () => ({chatsInfoText: 'chat info'}),
}))
jest.mock('#/lib/notifications/channels', () => ({
  CHAT_CHANNEL_ID: 'chat',
  openNotificationChannelSettings: () => Promise.resolve(),
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => {
    const ref = mockUseRef({open: () => mockOpen()})
    return ref.current
  },
}))
jest.mock('#/components/Layout', () => ({
  Screen: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Content: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Header: {
    Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
    BackButton: () => null,
    Content: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
    TitleText: ({children}: PropsWithChildren) => (
      <MockText>{children}</MockText>
    ),
    Slot: () => null,
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/forms/Toggle/ToggleGroup', () => ({
  make: (props: (typeof mockGroups)[number] & PropsWithChildren) => {
    mockGroups.push(props)
    return <MockView>{props.children}</MockView>
  },
}))
jest.mock('#/components/forms/Toggle/ToggleItem', () => ({
  make: (props: {
    name: string
    onChange?: (value: boolean) => void
    children:
      React.ReactNode | ((state: {selected: boolean}) => React.ReactNode)
  }) => {
    if (props.name === 'playSoundChat') mockSound = props.onChange
    return (
      <MockView>
        {typeof props.children === 'function'
          ? props.children({selected: false})
          : props.children}
      </MockView>
    )
  },
}))
jest.mock('#/components/forms/Toggle/ToggleSwitch', () => ({make: () => null}))
jest.mock('#/components/forms/Toggle', () => ({
  RadioWithLabel: ({label}: {label: string}) => <MockText>{label}</MockText>,
}))
jest.mock(
  '#/screens/Settings/NotificationSettings/components/ChatNotificationDialogs',
  () => ({make: () => null}),
)
jest.mock('#/screens/Settings/components/ExportCarDialog', () => ({
  make: () => null,
}))
jest.mock(
  '#/screens/Settings/NotificationSettings/components/SettingPreview',
  () => ({
    make: ({preference}: {preference?: {include?: string}}) => (
      <MockText>{preference?.include}</MockText>
    ),
  }),
)
jest.mock('#/components/Toast', () => ({
  show: (message: string, options: unknown) => mockToast(message, options),
}))
jest.mock('#/components/icons/TEMPLATE', () => ({
  createSinglePathSVG: () => () => null,
  createMultiPathSVG: () => () => null,
  createGeneratedSVG: () => () => null,
}))

it('preserves independent chat settings, age lock, notification preview/error and action routing', () => {
  const i18n = setupI18n({locale: 'en', messages: {en: messages}})
  const props = {} as ComponentProps<typeof MessagesSettingsScreenInner>
  const input = () => (
    <I18nProvider i18n={i18n}>
      <MessagesSettingsScreenInner {...props} />
    </I18nProvider>
  )
  const screen = render(input())
  expect(mockGroups.at(-2)?.values).toEqual(['all'])
  expect(mockGroups.at(-1)?.values).toEqual(['following'])
  expect(screen.getByText('all')).toBeTruthy()
  expect(screen.getByText('follows')).toBeTruthy()
  mockGroups.at(-2)?.onChange(['none'])
  mockGroups.at(-1)?.onChange(['all'])
  expect(mockMutate).toHaveBeenNthCalledWith(1, {allowIncoming: 'none'})
  expect(mockMutate).toHaveBeenNthCalledWith(2, {allowGroupInvites: 'all'})
  fireEvent.press(
    screen.getByLabelText('Settings for notifications for new messages'),
  )
  fireEvent.press(screen.getByLabelText('Export my chat data'))
  expect(mockOpen).toHaveBeenCalledTimes(2)
  mockSound?.(false)
  expect(mockSetPref).toHaveBeenCalledWith('playSoundChat', false)
  mockOptions.onError?.(new Error('mock'))
  expect(mockToast).toHaveBeenCalledWith('Failed to update settings', {
    type: 'error',
  })
  mockLocked = true
  mockError = true
  mockGroups = []
  screen.rerender(input())
  expect(mockGroups.at(-1)).toMatchObject({disabled: true, values: ['none']})
  expect(
    screen.getAllByText('Failed to load notification settings.'),
  ).toHaveLength(2)
  screen.unmount()
})
