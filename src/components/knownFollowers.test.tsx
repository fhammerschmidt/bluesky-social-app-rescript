import {type PropsWithChildren} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {KnownFollowers, shouldShowKnownFollowers} from './KnownFollowers'

type Props = Parameters<typeof KnownFollowers>[0]
type Profile = Props['profile']
type Known = NonNullable<Parameters<typeof shouldShowKnownFollowers>[0]>
type P = Record<string, unknown>
let mockHovered = false
let mockPressed = false
const mockLink = jest.fn((_p: P) => {})
const mockAvatar = jest.fn((_p: P) => {})
const mockTypography = jest.fn((_p: P) => {})
const mockTrace: unknown[][] = []
const mockDecision1 = {
  ui: (name: string) => {
    mockTrace.push(['first', name])
    return {blur: false, name}
  },
}
const mockDecision2 = {
  ui: (name: string) => {
    mockTrace.push(['second', name])
    return {blur: false, name}
  },
}
const mockDecision3 = {
  ui: (name: string) => {
    mockTrace.push(['third', name])
    return {blur: true, name}
  },
}
const mockModerate = jest.fn((p: Profile, _opts: unknown) =>
  p.did === 'did:plc:a'
    ? mockDecision1
    : p.did === 'did:plc:b'
      ? mockDecision2
      : mockDecision3,
)
const mockTheme = {
  atoms: {bg: {backgroundColor: '#123'}, text_contrast_medium: {color: '#666'}},
}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
}))
jest.mock('@bsky/sdk/moderation', () => ({
  moderateProfile: (p: Profile, o: unknown) => mockModerate(p, o),
}))
jest.mock('#/components/Link', () => ({
  Link: (p: P) => {
    'use no memo'
    mockLink(p)
    return (
      <MockView>
        {(p.children as (mockState: P) => React.ReactNode)({
          hovered: mockHovered,
          pressed: mockPressed,
          focused: false,
        })}
      </MockView>
    )
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children, ...p}: PropsWithChildren<P>) => {
    'use no memo'
    mockTypography(p)
    return <MockText>{children}</MockText>
  },
}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  UserAvatar: (p: P) => {
    'use no memo'
    mockAvatar(p)
    return <MockText>{'avatar:' + String(p.avatar)}</MockText>
  },
}))

const profile = {did: 'did:plc:owner', handle: 'owner.test'} as Profile
const a = {
  did: 'did:plc:a',
  handle: 'a.test',
  displayName: '  Alice ✓  ',
  avatar: 'https://avatar-a.example',
} as Profile
const b = {
  did: 'did:plc:b',
  handle: 'b.test',
  displayName: '',
  avatar: 'https://avatar-b.example',
  associated: {labeler: true},
} as unknown as Profile
const c = {
  did: 'did:plc:c',
  handle: 'c.test',
  displayName: 'Hidden',
  avatar: 'https://avatar-c.example',
} as Profile
const d = {
  did: 'did:plc:d',
  handle: 'd.test',
  displayName: 'Fourth',
  avatar: 'https://avatar-d.example',
} as Profile
const moderationOpts = {} as Props['moderationOpts']
const known = (followers: Profile[], count: number) =>
  ({followers, count}) as unknown as Known
const withKnown = (knownFollowers: Known) =>
  ({...profile, viewer: {knownFollowers}}) as unknown as Profile
const latest = (fn: jest.Mock<void, [P]>): P => {
  const result = fn.mock.calls.at(-1)?.[0]
  if (!result) throw new Error('Missing component call')
  return result
}
function reset() {
  jest.clearAllMocks()
  mockTrace.length = 0
  mockHovered = false
  mockPressed = false
}

describe.each([['port', KnownFollowers, shouldShowKnownFollowers]] as const)(
  'known followers %s',
  (_name, Component, shouldShow) => {
    beforeEach(reset)
    test('preserves raw nullish helper output and counts actual visible records', () => {
      expect(shouldShow(undefined)).toBeUndefined()
      expect(shouldShow(null as unknown as Known)).toBeNull()
      expect(shouldShow(known([], 90))).toBe(false)
      expect(shouldShow(known([a], 0))).toBe(true)
    })
    test.each([
      ['en', [a], 1, 'Followed by Alice'],
      ['en', [a], 3, 'Followed by Alice and 2 others'],
      ['en', [a, b], 2, 'Followed by Alice and b.test'],
      ['en', [a, b, c, d], 5, 'Followed by Alice, b.test, and 3 others'],
      ['de', [a], 1, 'Gefolgt von Alice'],
      ['de', [a], 2, 'Gefolgt von Alice und 1 weiteren Person'],
      ['de', [a, b], 2, 'Gefolgt von Alice und b.test'],
      [
        'de',
        [a, b, c, d],
        4,
        'Gefolgt von Alice, b.test und 2 weiteren Personen',
      ],
    ] as const)(
      'renders literal translated sentence and visible avatar count (%s, %p, %s)',
      async (locale, followers, count, expected) => {
        i18n.loadAndActivate({locale, messages: locale === 'en' ? en : de})
        const linkPress = jest.fn(() => false as const)
        const p = withKnown(known([...followers], count))
        mockHovered = true
        mockPressed = true
        const tree = await renderAsync(
          <I18nProvider i18n={i18n}>
            <Component
              profile={p}
              moderationOpts={moderationOpts}
              onLinkPress={linkPress}
              minimal
            />
          </I18nProvider>,
        )
        expect(tree.getByText(expected)).toBeTruthy()
        expect(mockAvatar.mock.calls.length).toBe(Math.min(3, followers.length))
        expect(mockModerate.mock.calls.map(([p]) => p)).toEqual(
          followers.slice(0, 3),
        )
        expect(mockTrace).toEqual([
          ...followers
            .slice(0, 3)
            .map((_, i) => [['first', 'second', 'third'][i], 'displayName']),
          ...followers
            .slice(0, 3)
            .map((_, i) => [['first', 'second', 'third'][i], 'avatar']),
        ])
        expect(mockAvatar.mock.calls[0][0]).toMatchObject({
          size: 20,
          avatar: 'https://avatar-a.example',
          type: 'user',
          noBorder: true,
          moderation: {blur: false, name: 'avatar'},
        })
        if (followers.length >= 2)
          expect(mockAvatar.mock.calls[1][0]).toMatchObject({
            size: 20,
            avatar: 'https://avatar-b.example',
            type: 'labeler',
            noBorder: true,
          })
        if (followers.length >= 3)
          expect(mockAvatar.mock.calls[2][0]).toMatchObject({
            size: 20,
            avatar: 'https://avatar-c.example',
            type: 'user',
            moderation: {blur: true, name: 'avatar'},
          })
        expect(latest(mockLink).onPress).toBe(linkPress)
        expect(latest(mockLink).to).toBe('/profile/owner.test/known-followers')
        expect(latest(mockLink).style).toEqual([
          {max_w_full: true},
          {flex_row: true},
          {gap_sm: true},
          {align_center: true},
          {marginLeft: -1},
        ])
        const summary = mockTypography.mock.calls.find(
          ([v]) => v.numberOfLines === 2,
        )?.[0]
        expect(summary?.style).toEqual([
          {flex_shrink: true},
          [{text_sm: true}, {leading_snug: true}, {color: '#666'}],
          {textDecorationLine: 'underline', textDecorationColor: '#666'},
          {opacity: 0.5},
        ])
        await tree.unmountAsync()
      },
    )

    test('sanitizes a blurred first display name without leaking the hidden value', async () => {
      i18n.loadAndActivate({locale: 'en', messages: en})
      const tree = await renderAsync(
        <I18nProvider i18n={i18n}>
          <Component
            profile={withKnown(known([c], 1))}
            moderationOpts={moderationOpts}
          />
        </I18nProvider>,
      )
      expect(tree.queryByText('Hidden')).toBeNull()
      expect(tree.getByText('Followed by')).toBeTruthy()
      expect(mockAvatar.mock.calls[0][0]).toMatchObject({
        moderation: {blur: true, name: 'avatar'},
      })
      await tree.unmountAsync()
    })
    test('retains first cached result per DID, even an empty result; new mount uses fresh data', async () => {
      i18n.loadAndActivate({locale: 'en', messages: en})
      const first = withKnown(known([a, b], 2))
      const second = withKnown(known([b, a], 2))
      const view = (p: Profile) => (
        <I18nProvider i18n={i18n}>
          <Component profile={p} moderationOpts={moderationOpts} showIfEmpty />
        </I18nProvider>
      )
      const tree = await renderAsync(view(first))
      expect(tree.getByText('Followed by Alice and b.test')).toBeTruthy()
      await tree.rerenderAsync(view(second))
      expect(tree.getByText('Followed by Alice and b.test')).toBeTruthy()
      expect(tree.queryByText('Followed by b.test and Alice')).toBeNull()
      const other = {
        ...withKnown(known([], 100)),
        did: 'did:plc:other',
      } as Profile
      await tree.rerenderAsync(view(other))
      expect(
        tree.getByText('Not followed by anyone you’re following'),
      ).toBeTruthy()
      await tree.rerenderAsync(
        view({...withKnown(known([a], 1)), did: other.did}),
      )
      expect(
        tree.getByText('Not followed by anyone you’re following'),
      ).toBeTruthy()
      await tree.rerenderAsync(view(first))
      expect(tree.getByText('Followed by Alice and b.test')).toBeTruthy()
      await tree.unmountAsync()
      const fresh = await renderAsync(view(second))
      expect(fresh.getByText('Followed by b.test and Alice')).toBeTruthy()
      expect(mockAvatar.mock.calls.at(-1)?.[0].size).toBe(30)
      await fresh.unmountAsync()
    })
  },
)
