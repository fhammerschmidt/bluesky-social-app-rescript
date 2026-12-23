import {createElement as mockCreateElement, type ReactNode} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type app} from '#/lexicons'
import {Autocomplete} from './ComposerMobileAutocomplete'

type Data = Record<PropertyKey, unknown>
type Profile = app.bsky.actor.defs.ProfileViewBasic
const mockQuery = jest.fn(
  (
    _prefix: string,
    _maintain: boolean,
  ): {data?: Profile[]; isFetching: boolean} => ({isFetching: false}),
)
const mockAvatar = jest.fn((_props: Data) => {})
const mockBadge = jest.fn((_props: Data) => {})
const mockFadeIn = jest.fn((_duration: number) => ({animation: 'fadeIn'}))
const mockFadeOut = jest.fn((_duration: number) => ({animation: 'fadeOut'}))
const mockAnimatedView = jest.fn((_props: Data) => {})
const mockTheme = {
  atoms: {
    bg: {backgroundColor: 'white'},
    border_contrast_high: {borderColor: 'black'},
    text_contrast_medium: {color: 'gray'},
  },
}
jest.mock('#/state/queries/actor-autocomplete', () => ({
  useActorAutocompleteQuery: (prefix: string, maintain: boolean) =>
    mockQuery(prefix, maintain),
}))
jest.mock('#/alf', () => ({
  atoms: {
    flex_1: {flex: 1},
    flex_row: {flexDirection: 'row'},
    border_b: {borderBottomWidth: 1},
  },
  useTheme: () => mockTheme,
  platform: (p: {ios: unknown}) => p.ios,
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {
    View: (props: {children: ReactNode}) => {
      mockAnimatedView(props)
      return mockCreateElement(MockView, null, props.children)
    },
  },
  FadeInDown: {duration: (n: number) => mockFadeIn(n)},
  FadeOut: {duration: (n: number) => mockFadeOut(n)},
}))
jest.mock('#/lib/custom-animations/PressableScale', () => ({
  PressableScale: (props: {children: ReactNode}) =>
    mockCreateElement(MockPressable, props),
}))
jest.mock('#/components/Typography', () => ({
  Text: (props: {children: ReactNode}) => mockCreateElement(MockText, props),
}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  UserAvatar: (props: Data) => {
    mockAvatar(props)
    return mockCreateElement(MockView)
  },
}))
jest.mock('#/components/ProfileBadges', () => {
  const component = (props: Data) => {
    mockBadge(props)
    return mockCreateElement(MockView)
  }
  return {ProfileBadges: component, make: component}
})
function profile(index: number): Profile {
  return {
    did: `did:plc:user${index}`,
    handle: `user${index}.test`,
    displayName: index === 1 ? '' : `Name ${index} ✓`,
    ...(index === 0 ? {associated: {labeler: true}} : {}),
  } as unknown as Profile
}
async function renderAutocomplete(prefix: string, locale = 'en') {
  const i18n = setupI18n({locale, messages: {en, de}})
  const onSelect = jest.fn()
  const r = await renderAsync(
    <I18nProvider i18n={i18n}>
      <Autocomplete prefix={prefix} onSelect={onSelect} />
    </I18nProvider>,
  )
  return {...r, onSelect, translated: i18n._.bind(i18n)}
}
beforeEach(() => {
  jest.clearAllMocks()
  mockQuery.mockReturnValue({isFetching: false})
})

test('inactive autocomplete keeps the original query hook but renders nothing', async () => {
  const r = await renderAutocomplete('')
  expect(mockQuery).toHaveBeenCalledWith('', true)
  expect(r.queryAllByTestId('autocompleteButton')).toHaveLength(0)
  expect(mockFadeIn).not.toHaveBeenCalled()
})

test('renders the first five suggestions, native animation and raw profile identities', async () => {
  const suggestions = Array.from({length: 8}, (_, i) => profile(i))
  mockQuery.mockReturnValue({data: suggestions, isFetching: false})
  const r = await renderAutocomplete('user')
  expect(mockQuery).toHaveBeenCalledWith('user', true)
  expect(mockFadeIn).toHaveBeenCalledWith(200)
  expect(mockFadeOut).toHaveBeenCalledWith(100)
  expect(mockAnimatedView.mock.lastCall?.[0].entering).toBe(
    mockFadeIn.mock.results[0].value,
  )
  expect(mockBadge.mock.calls.map(([p]) => p.profile)).toEqual(
    suggestions.slice(0, 5),
  )
  expect(mockBadge.mock.calls[0][0].profile).toBe(suggestions[0])
  expect(mockAvatar.mock.calls[0][0]).toMatchObject({
    avatar: null,
    size: 24,
    type: 'labeler',
  })
  expect(mockAvatar.mock.calls[1][0]).toMatchObject({
    avatar: null,
    size: 24,
    type: 'user',
  })
  expect(r.getByText('Name 0')).toBeTruthy()
  expect(r.queryAllByTestId('autocompleteButton')).toHaveLength(5)
  fireEvent.press(r.getAllByTestId('autocompleteButton')[1])
  expect(r.onSelect).toHaveBeenCalledWith(suggestions[1].handle)
})

test.each(['en', 'de'])(
  'preserves fetching and empty states (%s)',
  async locale => {
    mockQuery.mockReturnValue({isFetching: true})
    const loading = await renderAutocomplete('user', locale)
    expect(loading.getByText(loading.translated('Z3FXyt'))).toBeTruthy()
    await loading.unmountAsync()
    mockQuery.mockReturnValue({data: [], isFetching: false})
    const empty = await renderAutocomplete('user', locale)
    expect(empty.queryAllByTestId('autocompleteButton')).toHaveLength(0)
    // Translation is checked using the catalog ID, not an inline extracted message.
    expect(empty.getByText(empty.translated('zfN9gJ'))).toBeTruthy()
  },
)
