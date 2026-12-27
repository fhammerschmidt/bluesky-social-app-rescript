import {createElement, type ReactNode} from 'react'
import {Text} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {type Contact} from '../contactsFlowState'
import {
  Header,
  SearchEmptyState,
  TotallyEmptyState,
} from './ContactMatchesPresentation'
import {ContactItem} from './ContactsContactItem'
import {MatchItem} from './ContactsMatchItem'

const mockEvents: unknown[] = []
let mockFailure: unknown
let mockAccount: unknown
let mockShadow: unknown
const mockTheme = {
  atoms: {
    text_contrast_medium: {color: '#333'},
    text_contrast_low: {color: '#999'},
    bg_contrast_400: {backgroundColor: '#555'},
    border_contrast_low: {borderColor: '#ddd'},
  },
  palette: {contrast_0: '#fff'},
}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
  useGutters: (value: unknown) => ({gutters: value}),
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
}))
jest.mock('#/state/cache/profileShadow', () => ({
  useProfileShadow: () => mockShadow,
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: (...args: unknown[]) => mockEvents.push(['metric', ...args]),
  }),
}))
jest.mock('#/logger', () => ({
  logger: {error: (...args: unknown[]) => mockEvents.push(['log', ...args])},
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: unknown[]) => mockEvents.push(['toast', ...args]),
}))
jest.mock('expo-sms', () => ({
  sendSMSAsync: (addresses: unknown, message: unknown) => {
    mockEvents.push(['sms', addresses, message])
    if (mockFailure) {
      // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- verify raw native rejections
      return Promise.reject(mockFailure)
    }
    return Promise.resolve({result: 'sent'})
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/view/com/util/UserAvatar', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {View} = jest.requireActual<typeof import('react-native')>('react-native')
  return {
    UserAvatar: (props: object) =>
      R.createElement(View, {...props, testID: 'contact-avatar'}),
  }
})
jest.mock('#/components/ProfileCardMain', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {View, Pressable} =
      jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Header: View,
    Avatar: (props: object) =>
      R.createElement(View, {...props, testID: 'profile-avatar'}),
    Name: (props: object) => R.createElement(View, {...props, testID: 'name'}),
    Handle: (props: object) =>
      R.createElement(View, {...props, testID: 'handle'}),
    FollowButton: ({onFollow, ...props}: {onFollow: () => void}) =>
      R.createElement(Pressable, {
        ...props,
        testID: 'follow',
        onPress: onFollow,
      }),
  }
})
jest.mock('#/components/Button', () => {
  const R = jest.requireActual<typeof import('react')>('react'),
    {View, Text, Pressable} =
      jest.requireActual<typeof import('react-native')>('react-native')
  return {
    ButtonText: Text,
    ButtonIcon: () => R.createElement(View, {testID: 'icon'}),
    Button: ({
      label,
      onPress,
      children,
      ...rest
    }: {
      label: string
      onPress: () => unknown
      children: ReactNode
    }) =>
      R.createElement(
        Pressable,
        {
          ...rest,
          accessibilityRole: 'button',
          accessibilityLabel: label,
          testID: 'button',
          onPress,
        },
        children,
      ),
  }
})
jest.mock('#/components/icons/SvgIconTimes', () => ({
  TimesLarge_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconMagnifyingGlass', () => ({
  MagnifyingGlassX_Stroke2_Corner0_Rounded_Large: (props: object) =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native').View,
        {...props, testID: 'search-icon'},
      ),
}))
jest.mock('#/components/icons/SvgIconPerson', () => ({
  PersonX_Stroke2_Corner0_Rounded_Large: (props: object) =>
    jest
      .requireActual<typeof import('react')>('react')
      .createElement(
        jest.requireActual<typeof import('react-native')>('react-native').View,
        {...props, testID: 'person-icon'},
      ),
}))
const locales = [
  setupI18n({locale: 'en', messages: {en: {}}}),
  setupI18n({locale: 'de', messages: {de}}),
]
const profile = {
  did: 'did:plc:synthetic',
  handle: 'synthetic.example',
  displayName: 'Synthetic',
}
const mockRawFailure = Symbol('synthetic SMS failure')
// Native records may omit names despite the SDK declaration. Exercise the original raw fallback.
const contacts = [
  {
    id: 'one',
    contactType: 'person',
    name: 'Synthetic One',
    phoneNumbers: [
      {label: 'mobile', number: '+12025550123'},
      {label: 'mobile', number: '+12025550124', isPrimary: true},
    ],
  },
  {
    id: 'two',
    contactType: 'person',
    firstName: 'ß',
    phoneNumbers: [{label: 'mobile', number: '+12025550125'}],
  },
  {
    id: 'three',
    contactType: 'person',
    lastName: 'Synthetic Last',
    image: {uri: 'file:///synthetic.png'},
    phoneNumbers: [{label: 'mobile', number: '+12025550126'}],
  },
  {
    id: 'four',
    contactType: 'person',
    name: '',
    firstName: 'Ignored',
    phoneNumbers: [{label: 'mobile', number: '+12025550127'}],
  },
  {
    id: 'five',
    contactType: 'person',
    phoneNumbers: [{label: 'mobile', number: '+12025550128'}],
  },
  {id: 'six', contactType: 'person', name: '😀Synthetic', phoneNumbers: []},
  {
    id: 'seven',
    contactType: 'person',
    lastName: null,
    phoneNumbers: [{label: 'mobile', number: '+12025550129'}],
  } as unknown as Contact,
] as unknown as Contact[]
function normalize(value: unknown): unknown {
  if (typeof value === 'function') return '[callback]'
  if (typeof value === 'symbol') return 'symbol:' + value.description
  if (Array.isArray(value)) return value.map(normalize)
  if (value && typeof value === 'object')
    return Object.fromEntries(
      Object.entries(value).map(([k, v]) => [k, normalize(v)]),
    )
  return value
}
async function contactCase(
  contact: Contact,
  locale: (typeof locales)[number],
  account: unknown,
  failure: unknown,
  context: 'Onboarding' | 'Standalone',
) {
  mockEvents.length = 0
  mockAccount = account
  mockFailure = failure
  const tree = render(
    <I18nProvider i18n={locale}>
      {createElement(ContactItem, {contact, context})}
    </I18nProvider>,
  )
  try {
    const snapshot = normalize(tree.toJSON())
    const button = tree.queryByTestId('button')
    if (button)
      await act(async () => {
        fireEvent.press(button)
        await Promise.resolve()
        await Promise.resolve()
      })
    return {snapshot, events: mockEvents.slice()}
  } finally {
    tree.unmount()
  }
}
function matchCase(
  contact: Contact | undefined,
  locale: (typeof locales)[number],
  following: unknown,
  moderation: unknown,
) {
  mockEvents.length = 0
  mockShadow = {viewer: following === undefined ? undefined : {following}}
  const props = {
    profile,
    contact,
    moderationOpts: moderation,
    onRemoveSuggestion: (did: string) => mockEvents.push(['remove', did]),
    onFollow: () => mockEvents.push('follow'),
  } as unknown as React.ComponentProps<typeof MatchItem>
  const tree = render(
    <I18nProvider i18n={locale}>
      {createElement(MatchItem, props)}
    </I18nProvider>,
  )
  try {
    const snapshot = normalize(tree.toJSON())
    const button = tree.queryByTestId('button')
    if (button) fireEvent.press(button)
    const follow = tree.queryByTestId('follow')
    if (follow) fireEvent.press(follow)
    return {snapshot, events: mockEvents.slice()}
  } finally {
    tree.unmount()
  }
}
const account = {did: 'did:plc:self', handle: 'synthetic.example'}
test('invite uses primary phone, logs before the synthetic SMS call and preserves raw failure', async () => {
  const success = await contactCase(
    contacts[0],
    locales[0],
    account,
    undefined,
    'Onboarding',
  )
  expect(success.events).toEqual([
    ['metric', 'contacts:matches:invite', {entryPoint: 'Onboarding'}],
    [
      'sms',
      ['+12025550124'],
      "I'm on Bluesky as synthetic.example - come find me! https://bsky.app/download",
    ],
  ])
  const failure = await contactCase(
    contacts[0],
    locales[0],
    account,
    mockRawFailure,
    'Standalone',
  )
  expect(failure.events.slice(-2)).toEqual([
    ['toast', 'Failed to launch SMS app', {type: 'error'}],
    ['log', 'Could not launch SMS', {safeMessage: mockRawFailure}],
  ])
})
test('contact fallback retains locale initial, optional image and no-invite guards', async () => {
  const first = await contactCase(
    contacts[1],
    locales[1],
    account,
    undefined,
    'Onboarding',
  )
  expect(JSON.stringify(first.snapshot)).toContain('"SS"')
  const image = await contactCase(
    contacts[2],
    locales[0],
    account,
    undefined,
    'Standalone',
  )
  expect(JSON.stringify(image.snapshot)).toContain('contact-avatar')
  for (const index of [4, 6]) {
    const missing = await contactCase(
      contacts[index],
      locales[0],
      account,
      undefined,
      'Standalone',
    )
    expect(JSON.stringify(missing.snapshot)).toContain('No name')
  }
  expect(
    (
      await contactCase(
        contacts[5],
        locales[0],
        account,
        undefined,
        'Standalone',
      )
    ).events,
  ).toEqual([])
  expect(
    (
      await contactCase(
        contacts[0],
        locales[0],
        undefined,
        undefined,
        'Standalone',
      )
    ).events,
  ).toEqual([])
})
test('match shows raw profile action with contact name or primary phone and respects following/moderation', () => {
  const named = matchCase(contacts[0], locales[0], undefined, {})
  expect(JSON.stringify(named.snapshot)).toContain('Your contact Synthetic One')
  expect(named.events).toEqual([['remove', 'did:plc:synthetic'], 'follow'])
  const phone = matchCase(contacts[3], locales[0], undefined, {})
  expect(JSON.stringify(phone.snapshot)).toContain('+12025550127')
  const followed = matchCase(
    contacts[0],
    locales[0],
    'at://synthetic.follow',
    {},
  )
  expect(followed.events).toEqual(['follow'])
  const hidden = matchCase(contacts[0], locales[0], undefined, undefined)
  expect(hidden.snapshot).toBeNull()
  expect(hidden.events).toEqual([])
})
test('header preserves children, both empty screens preserve local message content', () => {
  const wrap = (child: ReactNode) =>
    render(<I18nProvider i18n={locales[0]}>{child}</I18nProvider>)
  const header = wrap(
    <Header
      titleText="Synthetic title"
      largeTitle
      subtitleText={<Text>Sub</Text>}
      hasContentAbove>
      <Text>Child</Text>
    </Header>,
  )
  expect(header.getByText('Synthetic title')).toBeTruthy()
  expect(header.getByText('Sub')).toBeTruthy()
  expect(header.getByText('Child')).toBeTruthy()
  header.unmount()
  const search = wrap(<SearchEmptyState query="ß" />)
  expect(search.getByText('No contacts with the name “ß” found')).toBeTruthy()
  search.unmount()
  const empty = wrap(<TotallyEmptyState />)
  expect(empty.getByText('No contacts found')).toBeTruthy()
  empty.unmount()
})
