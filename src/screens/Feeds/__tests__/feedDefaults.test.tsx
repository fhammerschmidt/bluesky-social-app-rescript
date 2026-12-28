import {createElement} from 'react'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {type UsePreferencesQueryResponse} from '#/state/queries/preferences'
import {NoFollowingFeed} from '#/screens/Feeds/NoFollowingFeed'
import {NoSavedFeedsOfAnyType} from '#/screens/Feeds/NoSavedFeedsOfAnyType'
import {NoFeedsPinned} from '#/screens/Home/NoFeedsPinned'

const mockMarker = Symbol('raw feed metadata')
const mockTrace: unknown[] = []
const mockReason = Symbol('native raw rejection')
const mockDiscover = {
  type: 'feed',
  value: 'synthetic://discover',
  pinned: false,
  [mockMarker]: 7,
}
const mockTimeline = {
  type: 'timeline',
  value: 'following',
  pinned: false,
  [mockMarker]: 8,
}
const mockRecommended = [mockDiscover, mockTimeline]
let mockPending = false
let mockReject = false
let mockNext = 0
let mockAction: (e?: unknown) => unknown
let mockProps: unknown[] = []
const mockOverwrite = (feeds: unknown[]) => {
  mockTrace.push(['overwrite', feeds])
  if (mockReject) {
    // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- raw mutation rejection
    return Promise.reject(mockReason)
  }
  return Promise.resolve({unexpected: 'discarded'})
}
const mockAdd = (feeds: unknown[]) => {
  mockTrace.push(['add', feeds])
  return Promise.resolve()
}
const mockCallback = () => {
  mockTrace.push('callback')
}
const mockEvent = {preventDefault: () => mockTrace.push('preventDefault')}
jest.mock('#/lib/constants', () => ({
  get DISCOVER_SAVED_FEED() {
    return mockDiscover
  },
  get TIMELINE_SAVED_FEED() {
    return mockTimeline
  },
  get RECOMMENDED_SAVED_FEEDS() {
    return mockRecommended
  },
}))
jest.mock('#/state/queries/preferences', () => ({
  useOverwriteSavedFeedsMutation: () => ({
    isPending: mockPending,
    mutateAsync: mockOverwrite,
  }),
  useAddSavedFeedsMutation: () => ({
    isPending: mockPending,
    mutateAsync: mockAdd,
  }),
}))
jest.mock('@atproto/common-web', () => ({
  ...jest.requireActual<typeof import('@atproto/common-web')>(
    '@atproto/common-web',
  ),
  TID: {
    nextStr: () => {
      const id = 'tid-' + ++mockNext
      mockTrace.push(['tid', id])
      return id
    },
  },
}))
jest.mock('#/alf', () => ({
  useTheme: () => ({atoms: {text_contrast_medium: {color: '#777'}}}),
  atoms: new Proxy(
    {py_3xl: {paddingTop: 20}},
    {get: (target, key) => Reflect.get(target, key) ?? {[String(key)]: true}},
  ),
}))
jest.mock('#/components/hooks/useHeaderOffset', () => ({
  useHeaderOffset: () => 42,
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/view/com/util/Views', () => {
  const centeredView =
    jest.requireActual<typeof import('react-native')>('react-native').View
  return {CenteredView: centeredView, Centered$make: centeredView}
})
jest.mock('#/components/Button', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Button: (props: {
      onPress: (e?: unknown) => unknown
      children: React.ReactNode
    }) => {
      mockAction = props.onPress
      mockProps.push({...props, onPress: 'action', children: undefined})
      return R.createElement(RN.View, null, props.children)
    },
    ButtonIcon: () => null,
    ButtonText: RN.Text,
  }
})
jest.mock('#/components/Link', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  return {
    InlineLinkText: (props: {
      onPress: (e?: unknown) => unknown
      children: React.ReactNode
    }) => {
      mockAction = props.onPress
      mockProps.push({...props, onPress: 'action', children: undefined})
      return R.createElement(RN.Text, null, props.children)
    },
    Link: (props: {children: React.ReactNode}) => {
      mockProps.push({...props, children: undefined})
      return R.createElement(RN.View, null, props.children)
    },
  }
})
const controls = [
  {type: 'timeline', value: 'following', id: 'first-timeline', pinned: false},
  {
    type: 'timeline',
    value: 'following',
    id: 'second-timeline',
    pinned: false,
    [mockMarker]: 1,
  },
  {
    type: 'feed',
    value: mockDiscover.value,
    id: 'first-discover',
    pinned: false,
  },
  {
    type: 'feed',
    value: mockDiscover.value,
    id: 'second-discover',
    pinned: false,
    [mockMarker]: 2,
  },
  {type: 'list', value: 'synthetic://list', id: 'other', pinned: false},
]
const preferences = {
  savedFeeds: controls,
} as unknown as UsePreferencesQueryResponse
function normalize(v: unknown): unknown {
  if (typeof v === 'function') return '[function]'
  if (Array.isArray(v)) return v.map(normalize)
  if (v && typeof v === 'object')
    return Object.fromEntries(
      Reflect.ownKeys(v).map(key => [key, normalize(Reflect.get(v, key))]),
    )
  return v
}
async function run(
  kind: 'following' | 'saved' | 'pinned',
  locale: 'en' | 'de',
  pending: boolean,
  reject: boolean,
  callback: boolean,
) {
  mockTrace.length = 0
  mockProps = []
  mockNext = 0
  mockPending = pending
  mockReject = reject
  const i18n = setupI18n({locale, messages: {en: {}, de}})
  const element =
    kind === 'following'
      ? createElement(NoFollowingFeed, {
          onAddFeed: callback ? mockCallback : undefined,
        })
      : kind === 'saved'
        ? createElement(NoSavedFeedsOfAnyType, {
            onAddRecommendedFeeds: callback ? mockCallback : undefined,
          })
        : createElement(NoFeedsPinned, {preferences})
  const screen = render(createElement(I18nProvider, {i18n}, element))
  const rendered = normalize(screen.toJSON())
  const props = normalize(mockProps)
  let result: unknown, reason: unknown
  await act(async () => {
    try {
      result = await mockAction(mockEvent)
    } catch (e) {
      reason = e
    }
  })
  const mutation = mockTrace.find(
    x => Array.isArray(x) && x[0] === 'overwrite',
  ) as [string, unknown[]] | undefined
  const identities = mutation?.[1]
    .slice(2)
    .map(x => controls.indexOf(x as (typeof controls)[number]))
  const output = {
    rendered,
    props,
    result,
    reason,
    trace: [...mockTrace],
    identities,
  }
  screen.unmount()
  return output
}
test('following CTA prevents navigation and adds rather than overwrites', async () => {
  const result = await run('following', 'en', false, false, true)
  expect(result.result).toBe(false)
  expect(result.trace).toEqual([
    'preventDefault',
    ['add', [{...mockTimeline, pinned: true}]],
    'callback',
  ])
  expect(mockTimeline.pinned).toBe(false)
})
test('recommended empty CTA calls callback first and keeps raw own fields', async () => {
  const result = await run('saved', 'de', false, false, true)
  expect(result.trace).toEqual([
    'callback',
    ['tid', 'tid-1'],
    ['tid', 'tid-2'],
    [
      'overwrite',
      [
        {...mockDiscover, id: 'tid-1'},
        {...mockTimeline, id: 'tid-2'},
      ],
    ],
  ])
  expect(result.result).toBeUndefined()
  expect(result.reason).toBeUndefined()
  expect(mockDiscover.pinned).toBe(false)
})
test('unpinned CTA replaces only first matching defaults and preserves other feed identities', async () => {
  const result = await run('pinned', 'en', false, false, false)
  expect(result.trace).toEqual([
    ['tid', 'tid-1'],
    ['tid', 'tid-2'],
    [
      'overwrite',
      [
        {...mockDiscover, pinned: true, id: 'tid-1'},
        {...mockTimeline, pinned: true, id: 'tid-2'},
        controls[1],
        controls[3],
        controls[4],
      ],
    ],
  ])
  expect(result.identities).toEqual([1, 3, 4])
  expect(result.result).toBeUndefined()
})
test.each(['saved', 'pinned'] as const)(
  'pending %s state and raw rejection are preserved',
  async kind => {
    const result = await run(kind, 'de', true, true, false)
    expect(result.reason).toBe(mockReason)
    expect(result.props).toEqual(
      expect.arrayContaining([expect.objectContaining({disabled: true})]),
    )
  },
)
