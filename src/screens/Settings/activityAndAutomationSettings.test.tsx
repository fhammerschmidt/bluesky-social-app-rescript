import {type ComponentProps, type PropsWithChildren} from 'react'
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
import {ActivityPrivacySettingsScreen} from './ActivityPrivacySettings'
import {AutomationLabelSettingsScreen} from './AutomationLabelSettings'

type Profile = {
  did: string
  handle: string
  displayName?: string
  avatar?: string
  associated?: {labeler: boolean}
  labels?: {val: string; src: string}[]
}
type RecordData = Record<string, unknown>
type Mutation = {
  profile: Profile
  updates: (value: RecordData) => RecordData
  checkCommitted: (value?: Profile) => boolean
}
type Callback = {onSuccess: () => void}
let mockProfile: Profile | undefined
let mockUpdatePending = false
let mockPending = false,
  mockError = false
let mockDeclaration: {value: {allowSubscriptions?: string}} | undefined
let mockVerification = {isVerified: true, role: 'verifier'}
const mockMutate = jest.fn((_params: Mutation, _cb: Callback) => {})
const mockActivityMutate = jest.fn((_value: RecordData) => {})
const mockMetric = jest.fn((_name: string, _data: RecordData) => {})
const mockReset = jest.fn((_opts: RecordData) => Promise.resolve())
const mockInvalidate = jest.fn((_opts: RecordData) => Promise.resolve())
const mockClient = {resetQueries: mockReset, invalidateQueries: mockInvalidate}
const mockProfileQuery = jest.fn((_params: {did: string}) => {})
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
  palette: {contrast_500: 'grey', negative_500: 'red'},
  atoms: {
    text: {color: 'black'},
    text_contrast_medium: {color: 'gray'},
    bg_contrast_50: {backgroundColor: 'bg'},
    border_contrast_low: {borderColor: 'edge'},
  },
}
type GroupProps = PropsWithChildren<{
  type: string
  label: string
  values: (string | undefined)[]
  onChange: (values: string[]) => void
}>
type ItemProps = PropsWithChildren<{
  name: string
  label: string
  value?: boolean
  onChange?: (value: boolean) => void
  disabled?: boolean
}>
const mockGroup = jest.fn((_props: GroupProps) => {})
const mockItem = jest.fn((_props: ItemProps) => {})
const mockAvatar = jest.fn(
  (_props: {size: number; avatar?: string; type: string}) => {},
)
const mockCheck = jest.fn((_props: {verifier: boolean; size: string}) => {})
const mockText = jest.fn(
  (
    _props: PropsWithChildren<{
      style?: unknown
      numberOfLines?: number
      emoji?: boolean
    }>,
  ) => {},
)

jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
  platform: ({ios}: {ios: number}) => ios,
}))
jest.mock('#/analytics', () => ({useAnalytics: () => ({metric: mockMetric})}))
jest.mock('@tanstack/react-query', () => ({useQueryClient: () => mockClient}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: {did: 'did:plc:a'}}),
}))
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfileQuery: (params: {did: string}) => {
    mockProfileQuery(params)
    return {data: mockProfile}
  },
  useProfileUpdateMutation: () => ({
    mutate: mockMutate,
    isPending: mockUpdatePending,
  }),
}))
jest.mock('#/state/queries/ActivitySubscriptionsQueries', () => ({
  useNotificationDeclarationQuery: () => ({
    data: mockDeclaration,
    isPending: mockPending,
    isError: mockError,
  }),
  useNotificationDeclarationMutation: () => ({mutate: mockActivityMutate}),
}))
jest.mock('#/state/queries/LegacyPostFeedQuery', () => ({
  RQKEY_ROOT: 'post-feed',
}))
jest.mock('#/components/verification/verificationState', () => ({
  useSimpleVerificationState: () => mockVerification,
}))
jest.mock('#/components/verification/VerificationCheck', () => {
  const make = (props: {verifier: boolean; size: string}) => {
    mockCheck(props)
    return <MockView testID="verified" />
  }
  return {make, VerificationCheck: make}
})
jest.mock('#/components/BotAccountAlert', () => ({
  make: () => null,
  BotAccountAlert: () => null,
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => ({open: () => {}, close: () => {}}),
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
  Text: (
    props: PropsWithChildren<{
      style?: unknown
      numberOfLines?: number
      emoji?: boolean
    }>,
  ) => {
    mockText(props)
    return <MockText>{props.children}</MockText>
  },
}))
jest.mock('#/components/Button', () => ({
  Button: () => null,
  ButtonText: (props: PropsWithChildren<{style?: unknown}>) => {
    mockText(props)
    return <MockText>{props.children}</MockText>
  },
}))
jest.mock('#/components/Link', () => ({Link: () => null}))
jest.mock('#/components/Admonition', () => ({
  Admonition: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
}))
jest.mock('#/components/Loader', () => ({
  Loader: () => <MockView testID="loader" />,
}))
jest.mock('#/components/Skeleton', () => ({Text: () => null}))
jest.mock('#/components/icons/SvgIconChevron', () => ({
  ChevronRight_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconBot', () => ({
  Bot_Filled_Corner0_Rounded: () => <MockView testID="bot" />,
}))
jest.mock('#/components/icons/SvgIconBellRinging', () => ({
  BellRinging_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  UserAvatar: (props: {size: number; avatar?: string; type: string}) => {
    mockAvatar(props)
    return <MockView testID="avatar" />
  },
}))
jest.mock('#/components/forms/Toggle', () => ({
  Group: (props: GroupProps) => {
    mockGroup(props)
    return <MockView>{props.children}</MockView>
  },
  Item: (props: ItemProps) => {
    mockItem(props)
    return (
      <MockPressable
        accessibilityLabel={props.label}
        accessibilityHint=""
        disabled={props.disabled}
        onPress={() => props.onChange?.(!props.value)}>
        {props.children}
      </MockPressable>
    )
  },
  Radio: () => null,
  Platform: () => null,
  LabelText: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
const Wrapper = ({children}: PropsWithChildren) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
const activityProps = {} as ComponentProps<typeof ActivityPrivacySettingsScreen>
const automationProps = {} as ComponentProps<
  typeof AutomationLabelSettingsScreen
>
beforeEach(() => {
  jest.clearAllMocks()
  mockProfile = undefined
  mockUpdatePending = false
  mockPending = false
  mockError = false
  mockDeclaration = undefined
  mockVerification = {isVerified: true, role: 'verifier'}
  i18n.activate('en')
})

test('activity notification states, bold shared subtitle, radio labels and exact raw per-change mutation', async () => {
  mockPending = true
  const screen = await renderAsync(
    <Wrapper>
      <ActivityPrivacySettingsScreen {...activityProps} />
    </Wrapper>,
  )
  expect(screen.getByTestId('loader')).toBeTruthy()
  expect(mockGroup).not.toHaveBeenCalled()
  expect(
    mockText.mock.calls.some(([p]) =>
      JSON.stringify(p.style).includes('font_semi_bold'),
    ),
  ).toBe(true)
  mockError = true
  await screen.rerenderAsync(
    <Wrapper>
      <ActivityPrivacySettingsScreen {...activityProps} />
    </Wrapper>,
  )
  expect(screen.getByText('Failed to load preference.')).toBeTruthy()
  expect(screen.queryByTestId('loader')).toBeNull()
  mockPending = false
  mockError = false
  mockDeclaration = {value: {allowSubscriptions: 'mutuals'}}
  await screen.rerenderAsync(
    <Wrapper>
      <ActivityPrivacySettingsScreen {...activityProps} />
    </Wrapper>,
  )
  expect(mockGroup.mock.calls.at(-1)?.[0]).toMatchObject({
    values: ['mutuals'],
    type: 'radio',
  })
  expect(mockItem.mock.calls.slice(-3).map(([p]) => p.name)).toEqual([
    'followers',
    'mutuals',
    'none',
  ])
  const onChange = mockGroup.mock.calls.at(-1)?.[0].onChange
  expect(onChange).toBeDefined()
  for (const selection of [['followers'], ['none', 'mutuals'], []])
    onChange?.(selection)
  expect(mockActivityMutate.mock.calls).toStrictEqual([
    [
      {
        $type: 'app.bsky.notification.declaration',
        allowSubscriptions: 'followers',
      },
    ],
    [{$type: 'app.bsky.notification.declaration', allowSubscriptions: 'none'}],
    [
      {
        $type: 'app.bsky.notification.declaration',
        allowSubscriptions: undefined,
      },
    ],
  ])
  act(() => {
    i18n.activate('de')
  })
  expect(screen.getByText('Datenschutz und Sicherheit')).toBeTruthy()
})

test('automation renders profile and controls, preserves exact mutable labels/checkCommitted callbacks and cache reset ordering', async () => {
  const screen = await renderAsync(
    <Wrapper>
      <AutomationLabelSettingsScreen {...automationProps} />
    </Wrapper>,
  )
  expect(mockItem.mock.calls.at(-1)?.[0]).toMatchObject({
    disabled: true,
    value: false,
  })
  expect(screen.queryByTestId('avatar')).toBeNull()
  await fireEventAsync.press(screen.getByLabelText('Show automation label'))
  expect(mockMutate).not.toHaveBeenCalled()
  const profile: Profile = {
    did: 'did:plc:a',
    handle: 'a.test',
    displayName: '',
    avatar: 'https://example.invalid/avatar',
    associated: {labeler: true},
    labels: [{src: 'did:plc:other', val: 'bot'}],
  }
  mockProfile = profile
  await screen.rerenderAsync(
    <Wrapper>
      <AutomationLabelSettingsScreen {...automationProps} />
    </Wrapper>,
  )
  expect(mockProfileQuery).toHaveBeenLastCalledWith({did: 'did:plc:a'})
  expect(mockAvatar.mock.calls.at(-1)?.[0]).toStrictEqual({
    size: 42,
    avatar: profile.avatar,
    type: 'labeler',
  })
  expect(screen.getByText('a.test')).toBeTruthy()
  expect(screen.getByText('@a.test')).toBeTruthy()
  expect(mockCheck).toHaveBeenLastCalledWith({size: 'sm', verifier: true})
  expect(mockItem.mock.calls.at(-1)?.[0]).toMatchObject({
    disabled: false,
    value: false,
  })
  await fireEventAsync.press(screen.getByLabelText('Show automation label'))
  expect(mockMetric).toHaveBeenLastCalledWith('bot:label:toggle', {
    state: 'add',
  })
  const [updates, cb] = mockMutate.mock.calls.at(-1)!
  expect(updates.profile).toBe(profile)
  expect(updates.checkCommitted(undefined)).toBe(false)
  const extra = Symbol('extra'),
    record: RecordData = {
      displayName: 'keep',
      labels: {
        $type: 'com.atproto.label.defs#selfLabels',
        values: [{val: 'other'}],
        extra: 99,
      },
      [extra]: 'symbol',
    }
  const originalLabels = record.labels
  expect(updates.updates(record)).toBe(record)
  expect(record.labels).toBe(originalLabels)
  expect(record.labels).toEqual({
    $type: 'com.atproto.label.defs#selfLabels',
    values: [{val: 'other'}, {val: 'bot'}],
    extra: 99,
  })
  expect(Reflect.get(record, extra)).toBe('symbol')
  expect(updates.checkCommitted(profile)).toBe(true)
  expect(updates.checkCommitted({...profile, labels: []})).toBe(false)
  expect(updates.updates(record)).toBe(record)
  expect(record.labels).toBe(originalLabels)
  expect(record.labels).toEqual({
    $type: 'com.atproto.label.defs#selfLabels',
    values: [{val: 'other'}],
    extra: 99,
  })
  expect(updates.checkCommitted(profile)).toBe(false)
  expect(updates.checkCommitted({...profile, labels: []})).toBe(true)
  const onlyBot = {
    labels: {
      $type: 'com.atproto.label.defs#selfLabels',
      values: [{val: 'bot'}],
    },
  }
  expect(updates.updates(onlyBot)).toBe(onlyBot)
  expect(Object.hasOwn(onlyBot, 'labels')).toBe(false)
  const invalid = {labels: {$type: 'invalid', values: [{val: 'bot'}]}}
  expect(updates.updates(invalid)).toBe(invalid)
  expect(invalid.labels).toEqual({
    $type: 'com.atproto.label.defs#selfLabels',
    values: [{val: 'bot'}],
  })
  cb.onSuccess()
  expect(mockReset).toHaveBeenCalledWith({queryKey: ['post-feed']})
  expect(mockInvalidate).toHaveBeenCalledWith({queryKey: ['post-thread-v2']})
  expect(mockReset.mock.invocationCallOrder[0]).toBeLessThan(
    mockInvalidate.mock.invocationCallOrder[0],
  )
  expect(mockReset.mock.contexts[0]).toBe(mockClient)
  expect(mockInvalidate.mock.contexts[0]).toBe(mockClient)
  mockProfile = {
    ...profile,
    displayName: 'Bot',
    labels: [{src: profile.did, val: 'bot'}],
  }
  mockUpdatePending = true
  await screen.rerenderAsync(
    <Wrapper>
      <AutomationLabelSettingsScreen {...automationProps} />
    </Wrapper>,
  )
  expect(screen.getByText('Bot')).toBeTruthy()
  expect(mockItem.mock.calls.at(-1)?.[0]).toMatchObject({
    disabled: true,
    value: true,
  })
  mockUpdatePending = false
  await screen.rerenderAsync(
    <Wrapper>
      <AutomationLabelSettingsScreen {...automationProps} />
    </Wrapper>,
  )
  await fireEventAsync.press(screen.getByLabelText('Show automation label'))
  expect(mockMetric).toHaveBeenLastCalledWith('bot:label:toggle', {
    state: 'remove',
  })
})
