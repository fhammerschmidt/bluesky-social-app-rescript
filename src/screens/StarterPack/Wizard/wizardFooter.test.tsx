import {type PropsWithChildren} from 'react'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {fireEvent, render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type WizardState} from '#/screens/StarterPack/Wizard/StarterPackWizardState'
import {type app} from '#/lexicons'
import {Footer} from './WizardFooter'

const profile = (name: string, index: number, displayName?: string) =>
  ({
    did: 'did:plc:' + index.toString().padStart(24, 'a'),
    handle: name,
    displayName,
    avatar: 'https://example.test/' + index,
  }) as app.bsky.actor.defs.ProfileView
const self = profile('self.test', 0, 'Self')
const first = profile('first.test', 1, 'First')
const second = profile('second.test', 2, 'Second')
const feed = (displayName: string, index: number) =>
  ({
    displayName,
    uri: 'at://' + first.did + '/app.bsky.feed.generator/' + index,
    did: first.did,
    cid: 'bafyreiaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
    creator: first,
    indexedAt: '2026-01-02T03:04:05.000Z',
    avatar: 'https://example.test/feed/' + index,
  }) as app.bsky.feed.defs.GeneratorView
const feed1 = feed('Feed One', 1)
const feed2 = feed('Feed Two', 2)
const feed3 = feed('Feed Three', 3)

let mockState: WizardState
let mockCurrentAccount: {did: string} | undefined
let mockNative = true
const mockAvatar = jest.fn((_props: object) => {})
const mockNext = jest.fn()
const mockLoader = jest.fn((_props: object) => {})
const mockStyle = jest.fn((_style: unknown) => {})

jest.mock('#/screens/StarterPack/Wizard/StarterPackWizardState', () => ({
  useWizardState: () => [mockState, jest.fn()],
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockCurrentAccount}),
}))
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('react-native-safe-area-context', () => ({
  useSafeAreaInsets: () => ({bottom: 7}),
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy(
    {pb_lg: {paddingBottom: 16}},
    {
      get(target, key) {
        return key === 'pb_lg' ? target.pb_lg : {[key]: true}
      },
    },
  ),
  useTheme: () => ({
    atoms: {
      bg: {backgroundColor: 'white'},
      border_contrast_medium: {borderColor: 'gray'},
      shadow_md: {shadowOpacity: 0.5},
      text_contrast_medium: {color: 'gray'},
    },
  }),
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => {
    'use no memo'
    const {Text} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return <Text>{children}</Text>
  },
}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  UserAvatar: (props: object) => {
    'use no memo'
    mockAvatar(props)
    return null
  },
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/Button', () => {
  const {Pressable, Text} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Button: ({
      children,
      label,
      disabled,
      onPress,
      style,
    }: PropsWithChildren<{
      label: string
      disabled: boolean
      onPress: () => void
      style: unknown
    }>) => {
      'use no memo'
      mockStyle(style)
      return (
        <Pressable
          accessibilityRole="button"
          accessibilityLabel={label}
          accessibilityHint=""
          accessibilityState={{disabled}}
          disabled={disabled}
          onPress={onPress}>
          {children}
        </Pressable>
      )
    },
    ButtonText: ({children}: PropsWithChildren) => <Text>{children}</Text>,
    ButtonIcon: (props: object) => {
      'use no memo'
      mockLoader(props)
      return null
    },
  }
})

function show() {
  return render(
    <I18nProvider i18n={i18n}>
      <Footer onNext={mockNext} nextBtnText="Next button" />
    </I18nProvider>,
  )
}

beforeEach(() => {
  jest.clearAllMocks()
  mockState = {
    canNext: true,
    currentStep: 'Profiles',
    profiles: [self],
    profileLimit: 50,
    feeds: [],
    processing: false,
    transitionDirection: 'Forward',
  }
  mockCurrentAccount = {did: self.did}
  mockNative = true
  i18n.loadAndActivate({locale: 'en', messages: en})
})

test('profile summary with self, another profile, and both pair orders', () => {
  let ui = show()
  expect(
    ui.getByText(
      "It's just you right now! Add more people to your starter pack by searching above.",
    ),
  ).toBeTruthy()
  expect(ui.getByText('Add 7 more to continue')).toBeTruthy()
  ui.unmount()

  mockState = {...mockState, profiles: [first]}
  ui = show()
  expect(
    ui.getByText(
      "It's just First right now! Add more people to your Starter Pack by searching above.",
    ),
  ).toBeTruthy()
  ui.unmount()

  mockState = {...mockState, profiles: [self, first]}
  ui = show()
  expect(
    ui.getByText('You and First are included in your Starter Pack'),
  ).toBeTruthy()
  ui.unmount()

  mockState = {...mockState, profiles: [first, second]}
  ui = show()
  expect(
    ui.getByText('First and Second are included in your Starter Pack'),
  ).toBeTruthy()
})

test('plural summary, avatar truncation, count and next button gate', () => {
  mockState = {...mockState, profiles: [self, first, second]}
  let ui = show()
  expect(
    ui.getByText(
      'First, Second, and 1 other are included in your Starter Pack',
    ),
  ).toBeTruthy()
  expect(ui.getByText('Add 5 more to continue')).toBeTruthy()
  fireEvent.press(ui.getByRole('button', {name: 'Next button'}))
  expect(mockNext).not.toHaveBeenCalled()
  ui.unmount()

  mockAvatar.mockClear()
  mockState = {
    ...mockState,
    profiles: [
      self,
      first,
      second,
      ...Array.from({length: 6}, (_, i) =>
        profile('user' + i, i + 3, 'User ' + i),
      ),
    ],
  }
  ui = show()
  expect(ui.getByText('9/50')).toBeTruthy()
  expect(
    ui.getByText(
      'First, Second, and 7 others are included in your Starter Pack',
    ),
  ).toBeTruthy()
  expect(mockAvatar.mock.calls.map(([props]) => props)).toEqual(
    mockState.profiles
      .slice(0, 6)
      .map(p => ({avatar: p.avatar, size: 32, type: 'user'})),
  )
  fireEvent.press(ui.getByRole('button', {name: 'Next button'}))
  expect(mockNext).toHaveBeenCalledTimes(1)
  ui.unmount()

  mockState = {...mockState, processing: true}
  ui = show()
  fireEvent.press(ui.getByRole('button', {name: 'Next button'}))
  expect(mockNext).toHaveBeenCalledTimes(1)
  expect(mockLoader).toHaveBeenCalled()
})

test('feed empty/single/pair/plural and platform-specific avatar kind', () => {
  mockNative = false
  mockState = {...mockState, currentStep: 'Feeds'}
  let ui = show()
  expect(ui.getByText('Add some feeds to your Starter Pack!')).toBeTruthy()
  expect(
    ui.getByText('Search for feeds that you want to suggest to others.'),
  ).toBeTruthy()
  fireEvent.press(ui.getByRole('button', {name: 'Next button'}))
  expect(mockNext).toHaveBeenCalledTimes(1)
  ui.unmount()

  mockState = {...mockState, feeds: [feed1]}
  ui = show()
  expect(ui.getByText('Feed One is included in your Starter Pack')).toBeTruthy()
  expect(ui.getByText('1/3')).toBeTruthy()
  expect(mockAvatar).toHaveBeenLastCalledWith({
    avatar: feed1.avatar,
    size: 32,
    type: 'algo',
  })
  ui.unmount()

  mockState = {...mockState, feeds: [feed1, feed2]}
  ui = show()
  expect(
    ui.getByText('Feed One and Feed Two are included in your Starter Pack'),
  ).toBeTruthy()
  ui.unmount()

  mockState = {...mockState, feeds: [feed1, feed2, feed3], canNext: false}
  ui = show()
  expect(
    ui.getByText(
      'Feed One, Feed Two, and 1 other are included in your Starter Pack',
    ),
  ).toBeTruthy()
  expect(ui.getByText('3/3')).toBeTruthy()
  fireEvent.press(ui.getByRole('button', {name: 'Next button'}))
  expect(mockNext).toHaveBeenCalledTimes(1)
})

test('actual German rich catalog and sanitized name limit', () => {
  i18n.loadAndActivate({locale: 'de', messages: de})
  mockState = {...mockState, profiles: [self, first]}
  let ui = show()
  expect(
    ui.getByText('Du und First sind in deinem Startpaket enthalten'),
  ).toBeTruthy()
  ui.unmount()
  const longName = '\u2705' + 'x'.repeat(35)
  mockState = {...mockState, currentStep: 'Feeds', feeds: [feed(longName, 4)]}
  ui = show()
  expect(
    ui.getByText('x'.repeat(28) + '… ist in deinem Startpaket enthalten'),
  ).toBeTruthy()
})
