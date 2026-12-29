import {createElement, isValidElement} from 'react'
import {i18n as globalI18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render, renderHook} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {type UsePreferencesQueryResponse} from '#/state/queries/preferences/types'
import {type app} from '#/lexicons'
import {
  InvalidFeedsNotice,
  PinnedFeedItem,
  SectionHeaderText,
  UnpinnedFeedItem,
} from '../savedFeedRows'
import {isInvalidSavedFeed, useSavedFeedsDraft} from '../savedFeedsDraft'

type Feed = app.bsky.actor.defs.SavedFeed
const mockTrace: unknown[] = []
const mockMarker = Symbol('SDK own field')
const mockMoveUp = () => mockTrace.push('up')
const mockMoveDown = () => mockTrace.push('down')
let mockScreenReader = false
let mockIos = false
let mockButtons = new Map<string, Record<string, unknown>>()
const mockHaptics = {confirm: () => mockTrace.push('confirm')}
jest.mock('#/alf', () => ({
  useTheme: () => ({
    atoms: {
      bg: {backgroundColor: '#fff'},
      border_contrast_low: {borderColor: '#ddd'},
      bg_contrast_25: {backgroundColor: '#eee'},
      text_contrast_medium: {color: '#777'},
    },
    palette: {primary_500: '#0099ff', white: '#fff'},
  }),
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
}))
jest.mock('#/state/a11y', () => ({
  useA11y: () => ({screenReaderEnabled: mockScreenReader}),
}))
jest.mock('#/env', () => ({
  get IS_IOS() {
    return mockIos
  },
}))
jest.mock('#/lib/haptics/Haptics', () => ({useHaptics: () => mockHaptics}))
jest.mock('react-native', () => {
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  return Object.defineProperties(
    {},
    {
      ...Object.getOwnPropertyDescriptors(RN),
      AccessibilityInfo: {
        enumerable: true,
        value: {
          announceForAccessibilityWithOptions: (...a: unknown[]) =>
            mockTrace.push(['announce', ...a]),
        },
      },
    },
  )
})
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/Admonition', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Admonition: ({type, children}: {type: string; children: React.ReactNode}) =>
      R.createElement(RN.Text, {testID: type}, children),
  }
})
jest.mock('#/components/Button', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const RN = jest.requireActual<typeof import('react-native')>('react-native')
  return {
    Button: (
      props: Record<string, unknown> & {
        testID: string
        children: React.ReactNode
      },
    ) => {
      mockButtons.set(props.testID, props)
      return R.createElement(RN.View, {testID: props.testID}, props.children)
    },
    ButtonIcon: () => null,
  }
})
jest.mock('#/view/com/feeds/FeedSourceCard', () => {
  const R = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  const make = (p: Record<string, unknown>) =>
    R.createElement(View, {testID: 'feed-source', ...p})
  return {make, FeedSourceCard: make}
})
function normalize(v: unknown): unknown {
  if (typeof v === 'function') return '[function]'
  if (isValidElement(v))
    return {
      type: typeof v.type === 'string' ? v.type : 'component',
      props: normalize(v.props),
    }
  if (Array.isArray(v)) return v.map(normalize)
  if (v && typeof v === 'object')
    return Object.fromEntries(
      Reflect.ownKeys(v).map(key => [key, normalize(Reflect.get(v, key))]),
    )
  return v
}
const generator = 'at://did:plc:abc/app.bsky.feed.generator/test'
const list = 'at://did:plc:abc/app.bsky.graph.list/test'
const feed = (type: string, value: string, id: string, pinned: boolean): Feed =>
  ({type, value, id, pinned, [mockMarker]: id}) as Feed
const baseline = [
  feed('timeline', 'following', 'timeline', true),
  feed('feed', generator, 'good', true),
  feed('feed', list, 'bad', true),
  feed('list', 'malformed', 'bad', false),
  feed('list', list, 'list', false),
]
function prefs(savedFeeds: Feed[]): UsePreferencesQueryResponse {
  return {savedFeeds} as unknown as UsePreferencesQueryResponse
}
function testDraft(hook: typeof useSavedFeedsDraft) {
  const first = prefs(baseline)
  const screen = renderHook((p: UsePreferencesQueryResponse) => hook(p), {
    initialProps: first,
  })
  const snapshot = () => ({
    current: screen.result.current.currentFeeds.map(f => f.id),
    invalid: screen.result.current.invalidCount,
    removed: screen.result.current.removedInvalidCount,
  })
  const initial = {
    ...snapshot(),
    arrayIdentity: screen.result.current.currentFeeds === baseline,
  }
  const setter = screen.result.current.setCurrentFeeds
  const reordered = [baseline[1], baseline[0], baseline[4]]
  act(() => setter(reordered))
  const changed = {
    ...snapshot(),
    arrayIdentity: screen.result.current.currentFeeds === reordered,
  }
  const changedResult = screen.result.current
  screen.rerender(prefs([feed('feed', 'malformed', 'newRemote', true)]))
  const afterRemote = {
    ...snapshot(),
    setterIdentity: screen.result.current.setCurrentFeeds === setter,
    returnIdentity: screen.result.current === changedResult,
  }
  let updaterIdentity = false
  act(() =>
    setter(prev => {
      updaterIdentity = prev === reordered
      return [...prev, baseline[2]]
    }),
  )
  const afterUpdater = {...snapshot(), updaterIdentity}
  screen.unmount()
  return {initial, changed, afterRemote, afterUpdater}
}
type RowScenario = {
  locale: 'en' | 'de'
  pinned: boolean
  kind: 'timeline' | 'feed' | 'list' | 'invalid'
  accessible: boolean
  index?: number
  total?: number
  action?: 'toggle' | 'remove' | 'up' | 'down'
}
function runRow(
  pinnedComponent: typeof PinnedFeedItem,
  unpinnedComponent: typeof UnpinnedFeedItem,
  scenario: RowScenario,
) {
  const {locale, pinned, kind, accessible, index, total, action} = scenario
  mockTrace.length = 0
  mockButtons = new Map()
  const source = feed(
    kind === 'invalid' ? 'feed' : kind,
    kind === 'timeline'
      ? 'following'
      : kind === 'feed'
        ? generator
        : kind === 'list'
          ? list
          : 'malformed',
    'target',
    pinned,
  )
  Object.defineProperty(source, 'pinned', {
    enumerable: true,
    get() {
      mockTrace.push('pinned:get')
      return pinned
    },
  })
  const duplicate = feed('feed', generator, 'target', !pinned)
  const other = feed('list', list, 'other', false)
  const captured = [source, duplicate, other]
  const latest = [...captured, feed('list', list, 'latest', false)]
  let applied: Feed[] | undefined
  let updateKind = 'none'
  const setter: React.Dispatch<React.SetStateAction<Feed[]>> = value => {
    updateKind = typeof value === 'function' ? 'updater' : 'direct'
    applied = typeof value === 'function' ? value(latest) : value
  }
  const i18n = setupI18n({locale, messages: {en: {}, de}})
  const dragHandle = createElement('View', {testID: 'drag-handle'})
  const element = pinned
    ? createElement(pinnedComponent, {
        feed: source,
        currentFeeds: captured,
        setCurrentFeeds: setter,
        dragHandle,
        index,
        total,
        onMoveUp: accessible ? mockMoveUp : undefined,
        onMoveDown: accessible ? mockMoveDown : undefined,
      })
    : createElement(unpinnedComponent, {
        feed: source,
        currentFeeds: captured,
        setCurrentFeeds: setter,
      })
  const screen = render(createElement(I18nProvider, {i18n}, element))
  const snapshot = {
    tree: normalize(screen.toJSON()),
    buttons: normalize([...mockButtons.entries()]),
    upIdentity:
      mockButtons.get('feed-' + source.type + '-moveUp')?.onPress ===
      mockMoveUp,
    downIdentity:
      mockButtons.get('feed-' + source.type + '-moveDown')?.onPress ===
      mockMoveDown,
  }
  mockTrace.length = 0
  if (action) {
    const key =
      action === 'up'
        ? 'feed-' + source.type + '-moveUp'
        : action === 'down'
          ? 'feed-' + source.type + '-moveDown'
          : kind === 'invalid'
            ? 'feed-target-removeInvalid'
            : action === 'remove'
              ? 'feed-' + source.value + '-toggleSave'
              : 'feed-' + source.type + '-togglePin'
    const fn = mockButtons.get(key)?.onPress
    if (typeof fn !== 'function')
      throw Error(
        'Missing button ' +
          key +
          ' actual ' +
          [...mockButtons.keys()].join(', '),
      )
    act(() => {
      ;(fn as () => void)()
    })
  }
  const trace = [...mockTrace]
  const result = {
    snapshot,
    updateKind,
    applied: normalize(applied),
    ids: applied?.map(f => f.id),
    otherIdentity: applied?.find(f => f.id === 'other') === other,
    duplicateIdentities: applied
      ?.filter(f => f.id === 'target')
      .map(f => f === source || f === duplicate),
    trace,
  }
  screen.unmount()
  return result
}
function notice(
  Component: typeof InvalidFeedsNotice,
  locale: 'en' | 'de',
  ios: boolean,
  screenReader: boolean,
) {
  mockIos = ios
  mockScreenReader = screenReader
  mockTrace.length = 0
  globalI18n.load({en: {}, de})
  globalI18n.activate(locale)
  const i18n = setupI18n({locale, messages: {en: {}, de}})
  const element = (invalidCount: number, removedCount: number) =>
    createElement(
      I18nProvider,
      {i18n},
      createElement(Component, {invalidCount, removedCount}),
    )
  const screen = render(element(2, 0))
  const views: unknown[] = [normalize(screen.toJSON())]
  for (const [invalid, removed] of [
    [1, 1],
    [1, 1],
    [0, 2],
    [0, 0],
    [1, 0],
  ]) {
    screen.rerender(element(invalid, removed))
    views.push(normalize(screen.toJSON()))
  }
  const trace = [...mockTrace]
  screen.unmount()
  return {views, trace}
}
test('SDK validation preserves timeline bypass and unknown-type list fallback', () => {
  expect(isInvalidSavedFeed(feed('timeline', 'malformed', 'id', true))).toBe(
    false,
  )
  expect(isInvalidSavedFeed(feed('feed', generator, 'id', true))).toBe(false)
  expect(isInvalidSavedFeed(feed('feed', list, 'id', true))).toBe(true)
  expect(isInvalidSavedFeed(feed('list', generator, 'id', false))).toBe(true)
  expect(isInvalidSavedFeed(feed('list', list, 'id', false))).toBe(false)
  expect(isInvalidSavedFeed(feed('unknown', list, 'id', false))).toBe(false)
  expect(isInvalidSavedFeed(feed('feed', 'malformed', 'id', false))).toBe(true)
})
test('actual lazy draft retains direct array and updater identity across remote refresh', () => {
  expect(testDraft(useSavedFeedsDraft)).toEqual({
    initial: {
      current: ['timeline', 'good', 'bad', 'bad', 'list'],
      invalid: 2,
      removed: 0,
      arrayIdentity: true,
    },
    changed: {
      current: ['good', 'timeline', 'list'],
      invalid: 0,
      removed: 2,
      arrayIdentity: true,
    },
    afterRemote: {
      current: ['good', 'timeline', 'list'],
      invalid: 0,
      removed: 2,
      setterIdentity: true,
      returnIdentity: true,
    },
    afterUpdater: {
      current: ['good', 'timeline', 'list', 'bad'],
      invalid: 1,
      removed: 0,
      updaterIdentity: true,
    },
  })
})
const defaults: RowScenario = {
  locale: 'en',
  pinned: true,
  kind: 'feed',
  accessible: true,
  index: 0,
  total: 2,
}
test('drag and screen-reader move controls are exclusive, callbacks retain identity', () => {
  const drag = runRow(PinnedFeedItem, UnpinnedFeedItem, {
    ...defaults,
    accessible: false,
  })
  expect(drag.snapshot.upIdentity).toBe(false)
  expect(drag.snapshot.downIdentity).toBe(false)
  const up = runRow(PinnedFeedItem, UnpinnedFeedItem, {
    ...defaults,
    action: 'up',
  })
  expect(up.snapshot.upIdentity).toBe(true)
  expect(up.snapshot.downIdentity).toBe(true)
  expect(up.trace).toEqual(['up'])
  expect(up.snapshot.buttons).toEqual(
    expect.arrayContaining([
      ['feed-feed-moveUp', expect.objectContaining({disabled: true})],
      ['feed-feed-moveDown', expect.objectContaining({disabled: false})],
    ]),
  )
  expect(
    runRow(PinnedFeedItem, UnpinnedFeedItem, {
      ...defaults,
      index: 1,
      action: 'down',
    }).trace,
  ).toEqual(['down'])
})
test.each([true, false])(
  'raw toggle duplicate records reads spread then pinned getter (%s)',
  pinned => {
    const result = runRow(PinnedFeedItem, UnpinnedFeedItem, {
      ...defaults,
      pinned,
      action: 'toggle',
    })
    expect(result.updateKind).toBe('direct')
    expect(result.ids).toEqual(['target', 'target', 'other'])
    expect(result.otherIdentity).toBe(true)
    expect(result.duplicateIdentities).toEqual([false, false])
    expect(result.trace).toEqual([
      'confirm',
      'pinned:get',
      'pinned:get',
      'pinned:get',
      'pinned:get',
    ])
    expect(result.applied).toEqual(
      expect.arrayContaining([
        expect.objectContaining({pinned: !pinned, [mockMarker]: 'target'}),
      ]),
    )
  },
)
test('invalid pinned removal uses latest array updater; unpinned uses captured array', () => {
  const pinned = runRow(PinnedFeedItem, UnpinnedFeedItem, {
    ...defaults,
    kind: 'invalid',
    action: 'remove',
  })
  expect(pinned.updateKind).toBe('updater')
  expect(pinned.ids).toEqual(['other', 'latest'])
  const unpinned = runRow(PinnedFeedItem, UnpinnedFeedItem, {
    ...defaults,
    pinned: false,
    kind: 'invalid',
    action: 'remove',
  })
  expect(unpinned.updateKind).toBe('direct')
  expect(unpinned.ids).toEqual(['other'])
})
test('localized iOS announcement transitions preserve native queue option', () => {
  const result = notice(InvalidFeedsNotice, 'en', true, true)
  const remaining =
    'Some saved feeds are invalid. Remove them before saving your changes.'
  expect(result.trace).toEqual([
    [
      'announce',
      '1 invalid saved feed marked for removal. Save your changes to apply. ' +
        remaining,
      {queue: true},
    ],
    [
      'announce',
      '2 invalid saved feeds marked for removal. Save your changes to apply.',
      {queue: true},
    ],
    ['announce', remaining, {queue: true}],
  ])
  expect(notice(InvalidFeedsNotice, 'de', true, false).trace).toEqual([])
  expect(notice(InvalidFeedsNotice, 'de', false, true).trace).toEqual([])
  globalI18n.activate('en')
})
test('section header structure', () => {
  const screen = render(
    <SectionHeaderText>Synthetic section</SectionHeaderText>,
  )
  expect(screen.getByText('Synthetic section')).toBeTruthy()
})
