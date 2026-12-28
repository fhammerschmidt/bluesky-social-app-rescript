import {type PropsWithChildren, type ReactNode} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEventAsync, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {ProfileCardWithFollowBtn} from './ProfileCard'
import {ProfileSubpageHeader} from './ProfileSubpageHeader'

type HeaderProps = Parameters<typeof ProfileSubpageHeader>[0]
type CardProps = Parameters<typeof ProfileCardWithFollowBtn>[0]
const mockOpen = jest.fn((_props: {images: {thumbRef: unknown}[]}) => {})
const mockReset = jest.fn(() => {})
const mockAvatar = jest.fn((_props: Record<string, unknown>) => {})
const mockLink = jest.fn((_props: Record<string, unknown>) => {})
const mockCard = jest.fn((_props: Record<string, unknown>) => {})
const mockPlaceholders = jest.fn((_props: Record<string, unknown>) => {})
const mockRef = () => {}
let mockMobile = true
let mockCanBack = true
let mockModeration: object | undefined
const mockNav = {canGoBack: () => mockCanBack}
const mockLightbox = {openLightbox: mockOpen}
const mockProfile = {did: 'did:plc:a', handle: 'a.test'}

jest.mock('@react-navigation/native', () => ({useNavigation: () => mockNav}))
jest.mock('#/lib/hooks/usePalette', () => ({
  usePalette: (name: string) => ({
    text: {color: name},
    textLight: {color: 'light'},
  }),
}))
jest.mock('#/lib/hooks/useWebMediaQueries', () => ({
  useWebMediaQueries: () => ({isMobile: mockMobile}),
}))
jest.mock('#/components/Lightbox/lightboxState', () => ({
  useLightboxControls: () => mockLightbox,
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {View: (p: PropsWithChildren) => <MockView>{p.children}</MockView>},
  useAnimatedRef: () => mockRef,
}))
jest.mock('#/components/Layout', () => ({
  Header: {
    Outer: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
    BackButton: () => <MockText>back</MockText>,
    MenuButton: () => <MockText>menu</MockText>,
    Content: () => <MockText>content</MockText>,
  },
}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  UserAvatar: (props: Record<string, unknown>) => {
    mockAvatar(props)
    return <MockText>avatar</MockText>
  },
}))
jest.mock('#/components/icons/SvgIconStarterPack', () => ({
  StarterPackMultiPathLarge: () => <MockText>starter</MockText>,
}))
jest.mock('#/state/events', () => ({
  get emitSoftReset() {
    return mockReset
  },
}))
jest.mock('#/lib/routes/links', () => ({
  makeProfileLink: (p: {did: string}) => '/profile/' + p.did,
}))
jest.mock('#/view/com/util/LegacyLink', () => ({
  TextLink: (props: {text: ReactNode; testID?: string}) => {
    mockLink(props)
    return <MockText testID={props.testID}>{props.text}</MockText>
  },
}))
jest.mock('#/view/com/util/text/Text', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/view/com/util/LoadingPlaceholder', () => {
  const component = (props: Record<string, unknown>) => {
    'use no memo'
    mockPlaceholders(props)
    return <MockText>loading</MockText>
  }
  return {LoadingPlaceholder: component, make: component}
})
jest.mock('#/state/preferences/ModerationOptions', () => ({
  useModerationOpts: () => mockModeration,
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => ({atoms: {border_contrast_low: {borderColor: 'light'}}}),
}))
jest.mock('#/components/ProfileCardMain', () => ({
  Default: (props: Record<string, unknown>) => {
    mockCard(props)
    return <MockText>card</MockText>
  },
}))

const base: HeaderProps = {
  href: '/list',
  title: 'Title',
  avatar: 'https://example.invalid/avatar',
  isOwner: false,
  creator: mockProfile,
  purpose: 'app.bsky.graph.defs#curatelist',
  avatarType: 'user',
}

beforeAll(() => i18n.load({en, de}))
beforeEach(() => {
  jest.clearAllMocks()
  mockMobile = true
  mockCanBack = true
  mockModeration = undefined
})

const headerSnapshot = async (
  Header: typeof ProfileSubpageHeader,
  props: HeaderProps,
) => {
  jest.clearAllMocks()
  const tree = await renderAsync(
    <I18nProvider i18n={i18n}>
      <Header {...props}>
        <MockText>extra</MockText>
      </Header>
    </I18nProvider>,
  )
  const treeJSON = JSON.stringify(tree.toJSON())
  await fireEventAsync.press(tree.getByTestId('headerAviButton'))
  if (props.avatar) {
    expect(mockOpen).toHaveBeenCalledTimes(1)
    expect(mockOpen.mock.calls[0][0].images[0].thumbRef).toBe(mockRef)
    expect(mockOpen.mock.calls[0][0].images[0]).toMatchObject({
      uri: props.avatar,
      thumbUri: props.avatar,
      dimensions: {width: 1000, height: 1000},
      thumbRect: null,
      thumbDimensions: null,
      type: 'rect-avi',
    })
  } else {
    expect(mockOpen).not.toHaveBeenCalled()
  }
  if (!props.isLoading) {
    const title = mockLink.mock.calls.find(
      ([p]) => p.testID === 'headerTitle',
    )?.[0]
    expect(title?.onPress).toBe(mockReset)
    expect(title?.text).toBe(props.title || '')
    const onPress = title?.onPress
    if (onPress === mockReset) {
      await act(async () => {
        mockReset()
        await Promise.resolve()
      })
      expect(mockReset).toHaveBeenCalledTimes(1)
    }
  }
  const receipt = {
    tree: treeJSON,
    avatars: mockAvatar.mock.calls,
    links: mockLink.mock.calls,
    placeholders: mockPlaceholders.mock.calls,
    open: mockOpen.mock.calls,
  }
  await tree.unmountAsync()
  return receipt
}

it.each([
  {locale: 'en', props: base},
  {
    locale: 'de',
    props: {
      ...base,
      isOwner: true,
      purpose: 'app.bsky.graph.defs#modlist' as const,
    },
  },
  {
    locale: 'de',
    props: {
      ...base,
      avatarType: 'starter-pack' as const,
      purpose: 'app.bsky.graph.defs#referencelist' as const,
    },
  },
  {
    locale: 'en',
    props: {...base, isLoading: true, avatar: undefined, creator: undefined},
  },
  {
    locale: 'en',
    props: {
      ...base,
      title: undefined,
      purpose: undefined,
      avatar: '',
      creator: {...mockProfile, handle: ''},
    },
  },
])(
  'retains the subpage header rendering and actions ($locale, $props.purpose)',
  async ({locale, props}) => {
    i18n.activate(locale)
    mockCanBack = !props.isLoading
    mockMobile = !props.isOwner
    const receipt = await headerSnapshot(ProfileSubpageHeader, props)
    expect(JSON.stringify(receipt.tree)).toContain('extra')
    expect(receipt.avatars.length).toBe(
      props.avatarType === 'starter-pack' ? 0 : 1,
    )
    if (props.isLoading)
      expect(receipt.placeholders).toEqual([
        [{width: 200, height: 32, style: {marginVertical: 6}}],
        [{width: 50, height: 8}],
      ])
    if (props.creator && !props.isLoading && !props.isOwner && props.purpose)
      expect(
        receipt.links.some(
          ([p]) => p.href === '/profile/' + props.creator?.did,
        ),
      ).toBe(true)
  },
)

it('preserves profile card moderation gate, border, defaults and raw callback', async () => {
  const profile = mockProfile as CardProps['profile']
  const onPress = jest.fn()
  const snapshot = async (
    Card: typeof ProfileCardWithFollowBtn,
    props: CardProps,
  ) => {
    mockCard.mockClear()
    const tree = await renderAsync(<Card {...props} />)
    const result = {tree: tree.toJSON(), calls: mockCard.mock.calls.slice()}
    await tree.unmountAsync()
    return result
  }
  expect(await snapshot(ProfileCardWithFollowBtn, {profile})).toEqual({
    tree: null,
    calls: [],
  })
  expect(mockCard).not.toHaveBeenCalled()
  mockModeration = {}
  for (const props of [
    {profile, onPress},
    {
      profile,
      onPress,
      noBorder: true,
      position: 3,
      contextProfileDid: 'did:plc:b',
      logContext: 'StarterPackProfilesList' as const,
    },
  ]) {
    const actual = await snapshot(ProfileCardWithFollowBtn, props)
    expect(actual.calls).toHaveLength(1)
    expect(actual.calls[0][0].logContext).toBe(
      props.logContext ?? 'ProfileCard',
    )
    expect(actual.calls[0][0].profile).toBe(profile)
    expect(actual.calls[0][0].moderationOpts).toBe(mockModeration)
    expect(actual.calls[0][0].onPress).toBe(onPress)
  }
})
