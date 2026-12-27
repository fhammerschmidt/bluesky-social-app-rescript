import {type PropsWithChildren} from 'react'
import {Pressable as MockPressable, Text as MockText} from 'react-native'
import {moderateProfile, type ModerationOpts} from '@bsky/sdk/moderation'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {fireEvent, renderAsync} from '@testing-library/react-native'

import {sanitizeDisplayName} from '#/lib/strings/displayNames'
import {sanitizeHandle} from '#/lib/strings/handles'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {serializeHistoryEntry} from '#/screens/Search/searchParams'
import type * as bsky from '#/types/bsky'
import {SearchHistory} from '../SearchHistory'

const mockOpts: ModerationOpts = {
  userDid: 'did:plc:owner',
  prefs: {
    adultContentEnabled: true,
    labels: {},
    labelers: [],
    mutedWords: [],
    hiddenPosts: [],
  },
}
let mockModeration: ModerationOpts | undefined = mockOpts
const mockAlice: bsky.profile.AnyProfileView = {
  did: 'did:plc:alice',
  handle: 'alice.test',
  displayName: '  Alice ✅ ',
  avatar: 'https://example.test/a',
  associated: {labeler: true},
}
const mockBob: bsky.profile.AnyProfileView = {
  did: 'did:plc:bob',
  handle: 'bob.test',
}
const mockOpen = jest.fn()
const mockPromptControl = {open: mockOpen}
const mockMetric = jest.fn((_event: string, _data: unknown) => {})
const mockPrompt = jest.fn(
  (_props: {
    control: unknown
    onConfirm: () => void
    title: string
    description: string
    confirmButtonCta: string
    cancelButtonCta: string
    confirmButtonColor: string
  }) => {},
)
const mockAvatar = jest.fn((_props: Record<string, unknown>) => {})
const mockBadges = jest.fn((_props: Record<string, unknown>) => {})
const mockLink = jest.fn((_props: Record<string, unknown>) => {})
const mockOrder: string[] = []

jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({mockAtom: String(key)})}),
  useTheme: () => ({atoms: {bg_contrast_25: {}, text_contrast_medium: {}}}),
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: (event: string, data: unknown) => {
      mockOrder.push('metric')
      mockMetric(event, data)
    },
  }),
}))
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModeration,
}))
jest.mock('#/lib/routes/links', () => ({
  makeProfileLink: (p: {did: string}) => '/profile/' + p.did,
}))
jest.mock('#/components/Prompt', () => ({
  usePromptControl: () => mockPromptControl,
  Basic: (props: Parameters<typeof mockPrompt>[0]) => {
    mockPrompt(props)
    return null
  },
}))
jest.mock('#/components/Layout', () => ({
  Content: ({children}: PropsWithChildren) => children,
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/Button', () => ({
  Button: ({
    label,
    onPress,
    children,
    testID,
  }: {
    label: string
    onPress: () => void
    children:
      | React.ReactNode
      | ((state: {
          hovered: boolean
          focused: boolean
          pressed: boolean
        }) => React.ReactNode)
    testID?: string
  }) => (
    <MockPressable
      accessibilityRole="button"
      accessibilityLabel={label}
      accessibilityHint=""
      onPress={onPress}
      testID={testID}>
      {typeof children === 'function'
        ? children({hovered: true, focused: false, pressed: false})
        : children}
    </MockPressable>
  ),
  ButtonText: ({children}: PropsWithChildren) => (
    <MockText>{children}</MockText>
  ),
  ButtonIcon: () => null,
}))
jest.mock('#/components/icons/SvgIconTimes', () => ({
  TimesLarge_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/Link', () => ({
  Link: (
    props: PropsWithChildren<{label: string; onPress: () => void}> &
      Record<string, unknown>,
  ) => {
    mockLink(props)
    return (
      <MockPressable
        accessibilityRole="button"
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}>
        {props.children}
      </MockPressable>
    )
  },
}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  UserAvatar: (props: Record<string, unknown>) => {
    mockAvatar(props)
    return null
  },
}))
jest.mock('#/view/shell/BlockDrawerGesture', () => ({
  BlockDrawerGesture: ({children}: PropsWithChildren) => children,
}))
jest.mock('#/components/ProfileBadges', () => {
  const Badge = (props: Record<string, unknown>) => {
    mockBadges(props)
    return null
  }
  return {ProfileBadges: Badge, make: Badge}
})

function provider(locale: 'en' | 'de') {
  const i18n = setupI18n({locale, messages: {en, de}})
  return ({children}: PropsWithChildren) => (
    <I18nProvider i18n={i18n}>{children}</I18nProvider>
  )
}
beforeEach(() => {
  jest.clearAllMocks()
  mockOrder.length = 0
  mockModeration = mockOpts
})

describe('search history', () => {
  it('keeps only five query rows, original history payload, profile identities, moderation and confirm order', async () => {
    const history = [
      serializeHistoryEntry('cats', {lang: 'en', author: 'alice.test'}),
      'dogs',
      'three',
      'four',
      'five',
      'six',
    ]
    const onItemClick = jest.fn((_item: string) => mockOrder.push('query'))
    const onProfileClick = jest.fn((_p: bsky.profile.AnyProfileView) =>
      mockOrder.push('profile'),
    )
    const onRemoveItemClick = jest.fn()
    const onRemoveProfileClick = jest.fn()
    const onClearAll = jest.fn()
    const screen = await renderAsync(
      <SearchHistory
        searchHistory={history}
        selectedProfiles={[mockAlice, mockBob]}
        onItemClick={onItemClick}
        onProfileClick={onProfileClick}
        onRemoveItemClick={onRemoveItemClick}
        onRemoveProfileClick={onRemoveProfileClick}
        onClearAll={onClearAll}
      />,
      {wrapper: provider('en')},
    )
    expect(screen.getByText('Recent searches')).toBeTruthy()
    expect(screen.getByText('+2 filters')).toBeTruthy()
    expect(screen.queryByText('six')).toBeNull()
    for (const profile of [mockAlice, mockBob]) {
      const decision = moderateProfile(profile, mockOpts)
      expect(
        screen.getByText(
          sanitizeDisplayName(
            profile.displayName || sanitizeHandle(profile.handle),
            decision.ui('displayName'),
          ),
        ),
      ).toBeTruthy()
      expect(
        mockAvatar.mock.calls.some(
          ([p]) =>
            p.moderation &&
            JSON.stringify(p.moderation) ===
              JSON.stringify(decision.ui('avatar')),
        ),
      ).toBe(true)
    }
    expect(mockAvatar.mock.calls[0][0]).toMatchObject({
      avatar: mockAlice.avatar,
      type: 'labeler',
      size: 72,
    })
    expect(mockAvatar.mock.calls[1][0]).toMatchObject({type: 'user', size: 72})
    expect(mockBadges.mock.calls[0][0]).toMatchObject({
      profile: mockAlice,
      size: 'xs',
    })
    expect(mockLink.mock.calls[0][0]).toMatchObject({
      to: '/profile/did:plc:alice',
      label: 'alice.test',
    })
    fireEvent.press(screen.getByRole('button', {name: 'bob.test'}))
    expect(mockMetric).toHaveBeenLastCalledWith('search:recent:press', {
      profileDid: 'did:plc:bob',
      position: 1,
    })
    expect(onProfileClick).toHaveBeenCalledWith(mockBob)
    expect(mockOrder).toEqual(['metric', 'profile'])
    mockOrder.length = 0
    fireEvent.press(screen.getByRole('button', {name: 'Search for cats'}))
    expect(mockMetric).toHaveBeenLastCalledWith('search:query', {
      source: 'history',
      filterCount: 2,
    })
    expect(onItemClick).toHaveBeenCalledWith(history[0])
    expect(mockOrder).toEqual(['metric', 'query'])
    fireEvent.press(screen.getByRole('button', {name: 'Remove cats'}))
    expect(onRemoveItemClick).toHaveBeenCalledWith(history[0])
    fireEvent.press(screen.getAllByRole('button', {name: 'Remove profile'})[0])
    expect(onRemoveProfileClick).toHaveBeenCalledWith(mockAlice)
    fireEvent.press(screen.getByTestId('searchHistoryClearAllBtn'))
    expect(mockOpen).toHaveBeenCalledTimes(1)
    expect(onClearAll).not.toHaveBeenCalled()
    const prompt = mockPrompt.mock.lastCall![0]
    expect(prompt).toMatchObject({
      control: mockPromptControl,
      title: 'Clear all recent searches?',
      confirmButtonCta: 'Clear',
      cancelButtonCta: 'Cancel',
      confirmButtonColor: 'negative',
      onConfirm: onClearAll,
    })
    prompt.onConfirm()
    expect(onClearAll).toHaveBeenCalledTimes(1)
  })
  it('retains the original German plural and hides clear-all for one row', async () => {
    mockModeration = undefined
    const callbacks = {
      onItemClick: jest.fn(),
      onProfileClick: jest.fn(),
      onRemoveItemClick: jest.fn(),
      onRemoveProfileClick: jest.fn(),
      onClearAll: jest.fn(),
    }
    const screen = await renderAsync(
      <SearchHistory
        searchHistory={[serializeHistoryEntry('cats', {lang: 'en'})]}
        selectedProfiles={[]}
        {...callbacks}
      />,
      {wrapper: provider('de')},
    )
    expect(screen.getByText('+1 Filter')).toBeTruthy()
    expect(screen.queryByTestId('searchHistoryClearAllBtn')).toBeNull()
    await screen.rerenderAsync(
      <SearchHistory
        searchHistory={[]}
        selectedProfiles={[mockAlice]}
        {...callbacks}
      />,
    )
    expect(screen.queryByRole('button', {name: 'alice.test'})).toBeNull()
    expect(mockAvatar).not.toHaveBeenCalled()
  })
})
