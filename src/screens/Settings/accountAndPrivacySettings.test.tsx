import {
  type ComponentProps,
  createContext,
  type PropsWithChildren,
  useContext as mockUseContext,
  useRef as mockUseRef,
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
import {AccountSettingsScreen} from './AccountSettings'
import {PrivacyAndSecuritySettingsScreen} from './PrivacyAndSecuritySettings'

type Account = {
  did: string
  email?: string | null
  emailConfirmed?: boolean
  emailAuthFactor?: boolean
}
let mockAccount: Account | null | undefined
const mockSessionContext = createContext<{
  currentAccount: Account | null | undefined
}>({currentAccount: undefined})
let mockProfile:
  {did: string; labels?: Array<{val: string; src: string}>} | undefined
const mockProfileQuery = jest.fn((_params: {did: string | undefined}) => {})
let mockPasswords: object[] | undefined
let mockDeclaration: {value?: {allowSubscriptions?: string}} | undefined
let mockPending = false
let mockQueryError = false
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
  palette: {
    negative_500: 'red',
    primary_500: 'blue',
    primary_50: 'lightblue',
    primary_100: 'hoverblue',
    white: 'white',
    contrast_500: 'gray',
    contrast_300: 'silver',
  },
  atoms: {
    text: {color: 'black'},
    text_contrast_medium: {color: 'gray'},
    text_link: {color: 'navy'},
    text_contrast_low: {color: 'gray'},
    bg_contrast_25: {backgroundColor: 'hover'},
    border_contrast_low: {borderColor: 'edge'},
  },
}
type DialogControl = {
  open: ReturnType<typeof jest.fn>
  close: ReturnType<typeof jest.fn>
}
const mockControls: DialogControl[] = []
const mockEmail = {open: jest.fn((_screen: {id: string}) => {})}
const mockMounted = jest.fn(
  (_name: string, _control: DialogControl, _secondary?: DialogControl) => {},
)
type Child =
  | React.ReactNode
  | ((args: {hovered: boolean; pressed: boolean}) => React.ReactNode)
type ButtonProps = {
  children?: Child
  label?: string
  onPress?: (event: unknown) => void
  accessibilityHint?: string
  style?: unknown
}
const mockButton = jest.fn((_props: ButtonProps) => {})
type LinkProps = {
  children?: Child
  label: string
  to: string | {screen: string}
}
const mockLink = jest.fn((_props: LinkProps) => {})
const mockInlineLink = jest.fn((_props: {label: string; to: string}) => {})
const mockShield = jest.fn(
  (_props: {
    fill?: string
    size?: string
    width?: number
    style?: unknown
  }) => {},
)
const mockAge = jest.fn((_props: {style: unknown}) => {})
const mockText = jest.fn(
  (_props: PropsWithChildren<{style?: unknown; numberOfLines?: number}>) => {},
)

jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
}))
jest.mock('#/state/session', () => ({
  useSession: () => mockUseContext(mockSessionContext),
}))
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfileQuery: (params: {did: string | undefined}) => {
    mockProfileQuery(params)
    return {data: mockProfile}
  },
}))
jest.mock('#/state/queries/appPasswordQueries', () => ({
  useAppPasswordsQuery: () => ({data: mockPasswords}),
}))
jest.mock('#/state/queries/ActivitySubscriptionsQueries', () => ({
  useNotificationDeclarationQuery: () => ({
    data: mockDeclaration,
    isPending: mockPending,
    isError: mockQueryError,
  }),
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => {
    const ref = mockUseRef<DialogControl | undefined>(undefined)
    if (!ref.current) {
      ref.current = {open: jest.fn(), close: jest.fn()}
      mockControls.push(ref.current)
    }
    return ref.current
  },
}))
jest.mock('#/components/dialogs/EmailDialog', () => ({
  useEmailDialogControl: () => mockEmail,
  EmailDialogScreenID: {Verify: 'Verify', Update: 'Update'},
}))
jest.mock('#/components/dialogs/GlobalDialogControls', () => ({
  useEmailDialogControl: () => mockEmail,
}))
jest.mock('#/components/dialogs/BirthDateSettings', () => ({
  BirthDateSettingsDialog: ({control}: {control: DialogControl}) => {
    mockMounted('birthday', control)
    return null
  },
}))
jest.mock('#/screens/Settings/components/ChangeHandleDialog', () => {
  const ChangeHandleDialog = ({control}: {control: DialogControl}) => {
    mockMounted('handle', control)
    return null
  }
  return {ChangeHandleDialog, make: ChangeHandleDialog}
})
jest.mock('#/screens/Settings/components/ChangePasswordDialog', () => ({
  ChangePasswordDialog: ({control}: {control: DialogControl}) => {
    mockMounted('password', control)
    return null
  },
}))
jest.mock('#/screens/Settings/components/ExportCarDialog', () => ({
  ExportCarDialog: ({control}: {control: DialogControl}) => {
    mockMounted('export', control)
    return null
  },
}))
jest.mock('#/screens/Settings/components/DeactivateAccountDialog', () => ({
  DeactivateAccountDialog: ({control}: {control: DialogControl}) => {
    mockMounted('deactivate', control)
    return null
  },
}))
jest.mock('#/screens/Settings/components/DeleteAccountDialog', () => ({
  DeleteAccountDialog: ({
    control,
    deactivateDialogControl,
  }: {
    control: DialogControl
    deactivateDialogControl: DialogControl
  }) => {
    mockMounted('delete', control, deactivateDialogControl)
    return null
  },
}))
jest.mock('#/components/ageAssurance/AgeAssuranceAccountCard', () => {
  const card = (props: {style: unknown}) => {
    mockAge(props)
    return <MockView testID="age-card" />
  }
  return {AgeAssuranceAccountCard: card, make: card}
})
jest.mock('#/screens/Settings/components/Email2FAToggle', () => ({
  Email2FAToggle: () => <MockView testID="email-2fa" />,
}))
jest.mock('#/screens/Settings/components/AlgoVisibilityOptOut', () => ({
  AlgoVisibilityOptOut: () => <MockView testID="algo-opt-out" />,
}))
jest.mock('#/screens/Settings/components/PwiOptOut', () => ({
  PwiOptOut: () => <MockView testID="pwi-opt-out" />,
}))
jest.mock('#/analytics', () => ({useAnalytics: () => ({})}))
jest.mock('#/components/BotAccountAlert', () => ({
  make: () => null,
  BotAccountAlert: () => null,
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
    props: PropsWithChildren<{style?: unknown; numberOfLines?: number}>,
  ) => {
    mockText(props)
    return <MockText>{props.children}</MockText>
  },
}))
jest.mock('#/components/Button', () => ({
  Button: (props: ButtonProps) => {
    mockButton(props)
    return (
      <MockPressable
        accessibilityRole="button"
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
  Link: (props: LinkProps) => {
    mockLink(props)
    return (
      <MockView>
        {typeof props.children === 'function'
          ? props.children({hovered: false, pressed: false})
          : props.children}
      </MockView>
    )
  },
  InlineLinkText: (props: PropsWithChildren<{label: string; to: string}>) => {
    mockInlineLink(props)
    return <MockText>{props.children}</MockText>
  },
}))
jest.mock('#/components/Admonition', () => ({
  Outer: ({children}: PropsWithChildren) => <>{children}</>,
  Row: ({children}: PropsWithChildren) => <>{children}</>,
  Icon: () => null,
  Content: ({children}: PropsWithChildren) => <>{children}</>,
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Skeleton', () => ({
  Text: () => <MockView testID="subtitle-skeleton" />,
}))
jest.mock('#/components/icons/SvgIconShield', () => ({
  ShieldCheck_Stroke2_Corner0_Rounded: (props: {
    fill?: string
    size?: string
    width?: number
    style?: unknown
  }) => {
    mockShield(props)
    return <MockView testID="shield-icon" />
  },
}))
jest.mock('#/components/icons/SvgIconChevron', () => ({
  ChevronRight_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconAt', () => ({
  At_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconBirthdayCake', () => ({
  BirthdayCake_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconBot', () => ({
  Bot_Stroke2_Corner0_Rounded: () => null,
  Bot_Filled_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconCar', () => ({
  Car_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconEnvelope', () => ({
  Envelope_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconFreeze', () => ({
  Freeze_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconLock', () => ({
  Lock_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconPencil', () => ({
  PencilLine_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconTrash', () => ({
  Trash_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconBellRinging', () => ({
  BellRinging_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconEyeSlash', () => ({
  EyeSlash_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconKey', () => ({
  Key_Stroke2_Corner2_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconMagnifyingGlass', () => ({
  MagnifyingGlass_Stroke2_Corner0_Rounded: () => null,
}))

const i18n = setupI18n({locale: 'en', messages: {en, de}})
const Wrapper = ({children}: PropsWithChildren) => {
  'use no memo'
  return (
    <mockSessionContext.Provider value={{currentAccount: mockAccount}}>
      <I18nProvider i18n={i18n}>{children}</I18nProvider>
    </mockSessionContext.Provider>
  )
}
const accountProps = {} as ComponentProps<typeof AccountSettingsScreen>
const privacyProps = {} as ComponentProps<
  typeof PrivacyAndSecuritySettingsScreen
>
beforeEach(() => {
  jest.clearAllMocks()
  mockControls.length = 0
  mockAccount = undefined
  mockProfile = undefined
  mockPasswords = undefined
  mockDeclaration = undefined
  mockPending = false
  mockQueryError = false
  i18n.activate('en')
})

function control(name: string) {
  const found = mockMounted.mock.calls.findLast(([n]) => n === name)?.[1]
  if (!found) throw Error('missing dialog ' + name)
  return found
}

test('account preserves email verification conditions, actual bot label helper, exact controls and dialog-open events only', async () => {
  mockAccount = {did: 'did:plc:a', email: '', emailConfirmed: false}
  mockProfile = {did: 'did:plc:a', labels: [{val: 'bot', src: 'did:plc:a'}]}
  const screen = await renderAsync(
    <Wrapper>
      <AccountSettingsScreen {...accountProps} />
    </Wrapper>,
  )
  expect(screen.getByText('Account')).toBeTruthy()
  expect(screen.getByText('(no email)')).toBeTruthy()
  expect(screen.getByText('On')).toBeTruthy()
  expect(mockProfileQuery).toHaveBeenLastCalledWith({did: 'did:plc:a'})
  expect(screen.getByTestId('age-card')).toBeTruthy()
  expect(mockAge.mock.calls.at(-1)?.[0].style).toEqual([
    {atom: 'px_xl'},
    {atom: 'pt_xs'},
    {atom: 'pb_md'},
  ])
  expect(mockMounted.mock.calls.map(([name]) => name)).toEqual([
    'birthday',
    'handle',
    'password',
    'export',
    'deactivate',
    'delete',
  ])
  expect(
    mockMounted.mock.calls.findLast(([name]) => name === 'delete')?.[2],
  ).toBe(control('deactivate'))
  await fireEventAsync.press(screen.getByLabelText('Verify your email'))
  await fireEventAsync.press(screen.getByLabelText('Update email'))
  expect(mockEmail.open.mock.calls).toEqual([
    [{id: 'Verify'}],
    [{id: 'Update'}],
  ])
  for (const [label, name] of [
    ['Edit', 'birthday'],
    ['Handle', 'handle'],
    ['Password', 'password'],
    ['Export my data', 'export'],
    ['Deactivate account', 'deactivate'],
    ['Delete account', 'delete'],
  ]) {
    await fireEventAsync.press(screen.getByLabelText(label))
    expect(control(name).open).toHaveBeenCalledTimes(1)
    expect(control(name).open.mock.contexts[0]).toBe(control(name))
  }
  expect(
    mockButton.mock.calls.findLast(([p]) => p.label === 'Handle')?.[0]
      .accessibilityHint,
  ).toBe('Opens change handle dialog')
  expect(
    Object.hasOwn(
      mockButton.mock.calls.findLast(([p]) => p.label === 'Password')?.[0] ??
        {},
      'accessibilityHint',
    ),
  ).toBe(false)
  mockAccount = {
    did: 'did:plc:a',
    email: 'test@example.invalid',
    emailConfirmed: true,
  }
  mockProfile = {did: 'did:plc:a', labels: [{val: 'bot', src: 'did:plc:other'}]}
  await screen.rerenderAsync(
    <Wrapper>
      <AccountSettingsScreen {...accountProps} />
    </Wrapper>,
  )
  expect(screen.getByText('test@example.invalid')).toBeTruthy()
  expect(screen.queryByLabelText('Verify your email')).toBeNull()
  expect(screen.getByText('Off')).toBeTruthy()
  expect(
    mockShield.mock.calls.findLast(([p]) => p.fill === 'blue')?.[0],
  ).toMatchObject({fill: 'blue', size: 'md'})
  mockAccount = undefined
  mockProfile = undefined
  await screen.rerenderAsync(
    <Wrapper>
      <AccountSettingsScreen {...accountProps} />
    </Wrapper>,
  )
  expect(mockProfileQuery.mock.calls.at(-1)?.[0]).toStrictEqual({
    did: undefined,
  })
  expect(screen.queryByText('test@example.invalid')).toBeNull()
  expect(screen.queryByText('Off')).toBeNull()
  act(() => {
    i18n.activate('de')
  })
  expect(screen.queryByText('Password')).toBeNull()
  expect(screen.getByText('Passwort')).toBeTruthy()
})

test('privacy displays actual 2FA/password state, exact typed route object, skeleton/error and all subscription states', async () => {
  mockAccount = {did: 'did:plc:a', emailAuthFactor: false}
  mockPending = true
  const screen = await renderAsync(
    <Wrapper>
      <PrivacyAndSecuritySettingsScreen {...privacyProps} />
    </Wrapper>,
  )
  expect(screen.getByText('Privacy and Security')).toBeTruthy()
  expect(screen.getByText('Two-factor authentication (2FA)')).toBeTruthy()
  expect(screen.getByTestId('email-2fa')).toBeTruthy()
  expect(screen.getByTestId('subtitle-skeleton')).toBeTruthy()
  expect(screen.getByTestId('algo-opt-out')).toBeTruthy()
  expect(screen.getByTestId('pwi-opt-out')).toBeTruthy()
  expect(mockLink.mock.calls.slice(-2).map(([p]) => p.to)).toEqual([
    '/settings/app-passwords',
    {screen: 'ActivityPrivacySettings'},
  ])
  expect(mockInlineLink.mock.calls.at(-1)?.[0]).toMatchObject({
    label: 'Learn more about what is public on Bluesky.',
    to: 'https://blueskyweb.zendesk.com/hc/en-us/articles/15835264007693-Data-Privacy',
  })
  mockPending = false
  mockQueryError = true
  mockPasswords = [{}, {}]
  mockAccount = {did: 'did:plc:a', emailAuthFactor: true}
  await screen.rerenderAsync(
    <Wrapper>
      <PrivacyAndSecuritySettingsScreen {...privacyProps} />
    </Wrapper>,
  )
  expect(screen.getByText('Email 2FA enabled')).toBeTruthy()
  expect(screen.getByText('2')).toBeTruthy()
  expect(screen.getByText('Error loading preference')).toBeTruthy()
  expect(screen.queryByTestId('subtitle-skeleton')).toBeNull()
  expect(
    mockShield.mock.calls.findLast(([p]) => p.width === 24)?.[0].style,
  ).toEqual([{color: 'blue'}])
  mockQueryError = false
  for (const [value, title] of [
    ['mutuals', 'Only followers who I follow'],
    ['none', 'No one'],
    ['followers', 'Anyone who follows me'],
    ['unknown', 'Anyone who follows me'],
  ]) {
    mockDeclaration = {value: {allowSubscriptions: value}}
    await screen.rerenderAsync(
      <Wrapper>
        <PrivacyAndSecuritySettingsScreen {...privacyProps} />
      </Wrapper>,
    )
    expect(screen.getByText(title)).toBeTruthy()
  }
  mockDeclaration = undefined
  mockPasswords = []
  await screen.rerenderAsync(
    <Wrapper>
      <PrivacyAndSecuritySettingsScreen {...privacyProps} />
    </Wrapper>,
  )
  expect(screen.getByText('Anyone who follows me')).toBeTruthy()
  expect(screen.queryByText('2')).toBeNull()
  act(() => {
    i18n.activate('de')
  })
  expect(screen.queryByText('Privacy and Security')).toBeNull()
})
