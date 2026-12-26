import {createElement, isValidElement, type ReactNode} from 'react'
import {i18n as globalI18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {fireEvent, render, renderHook} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import * as Port from './BookmarkButton'
import * as DebugPort from './DiscoverDebug'

const raw = {
  get RE_EXN_ID() {
    throw new Error('must not inspect')
  },
}
const mockFatal = new Error('fallback failed')
const mockTrace: unknown[][] = []
let mockFailure: string | undefined
let mockClean = 'cleaned'
let mockRaw: unknown = 'raw text'
let mockToast: unknown
let mockInternal = false
let mockAccount: unknown
let mockEnabled: unknown = false
const mockDebugDids = Object.create(null) as Record<string, boolean>
mockDebugDids.debug = true
const mockFeatures = {
  get DebugFeedContext() {
    mockTrace.push(['flag'])
    return 'debug_feed_context'
  },
  enabled(key: unknown) {
    mockTrace.push(['enabled', this === mockFeatures, key])
    return mockEnabled
  },
}
const mockAnalytics = {
  get metric() {
    mockTrace.push(['metricGetter'])
    return function (this: unknown, event: unknown, params: unknown) {
      mockTrace.push(['metric', this === mockAnalytics, event, params])
    }
  },
  get features() {
    mockTrace.push(['features'])
    return mockFeatures
  },
}
const mockFeedback = {
  get feedDescriptor() {
    mockTrace.push(['feedDescriptor'])
    return 'feed:descriptor'
  },
  get sendUnspecced() {
    mockTrace.push(['sendGetter'])
    return function (this: unknown, payload: unknown) {
      mockTrace.push(['send', this === mockFeedback, payload])
    }
  },
}
const mockBookmark = (params: unknown) => {
  mockTrace.push(['bookmark', params])
  if (['reject', 'clean', 'failureToast'].includes(mockFailure ?? '')) {
    // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- verify raw rejection identity
    return Promise.reject(raw)
  }
  return Promise.resolve()
}
const mockCleanError = (reason: unknown) => {
  mockTrace.push(['cleanError', reason === raw])
  if (mockFailure === 'clean') throw mockFatal
  return {
    get raw() {
      mockTrace.push(['raw'])
      return mockRaw
    },
    get clean() {
      mockTrace.push(['clean'])
      return mockClean
    },
  }
}
const mockTheme = {palette: {primary_500: 'blue', contrast_400: 'grey'}}
const mockAtoms = {absolute: {position: 'absolute'}, left_0: {left: 0}}
jest.mock('#/env', () => ({
  get IS_INTERNAL() {
    return mockInternal
  },
}))
jest.mock('#/lib/constants', () => ({
  get DISCOVER_DEBUG_DIDS() {
    return mockDebugDids
  },
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: mockAccount}),
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/features/feedFeedback/FeedFeedback', () => ({
  useFeedItemFeedback: () => mockFeedback,
}))
jest.mock('#/state/queries/bookmarks/useBookmarkMutation', () => ({
  useBookmarkMutation: () => ({mutateAsync: mockBookmark}),
}))
jest.mock('#/lib/hooks/useCleanError', () => ({
  useCleanError: () => mockCleanError,
  rawText: (r: {raw: unknown}) => r.raw,
  cleanText: (r: {clean: unknown}) => r.clean,
}))
jest.mock('#/components/Toast', () => ({
  show: (v: unknown, options: unknown) => {
    if (mockFailure === 'failureToast' && options) throw mockFatal
    mockToast = v
    mockTrace.push([
      'toast',
      typeof v === 'string' ? v : v === raw ? 'same raw' : 'element',
      options,
    ])
  },
  Outer: () => null,
  Icon: () => null,
  Text: () => null,
  Action: () => null,
}))
jest.mock('#/components/PostControls/PostControlButton', () => {
  const Button = (p: Record<string, unknown>) => p.children
  return {
    PostControlButton: Button,
    make: Button,
    PostControlButtonIcon: () => null,
  }
})
jest.mock('#/components/icons/SvgIconBookmark', () => ({
  Bookmark_Filled_Corner0_Rounded: () => null,
  Bookmark_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/icons/SvgIconTrash', () => ({
  Trash_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('expo-clipboard', () => ({
  setStringAsync: (s: string) => {
    mockTrace.push(['clipboard', s])
    return Promise.resolve(true)
  },
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
const wrapper = ({children}: {children: ReactNode}) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
const reset = () => {
  mockTrace.length = 0
  mockToast = undefined
}
async function probe(bookmarked: boolean, failure?: string) {
  reset()
  mockFailure = failure
  const post = {
    get uri() {
      mockTrace.push(['uri'])
      return 'at://post'
    },
    get author() {
      mockTrace.push(['author'])
      return {
        get did() {
          mockTrace.push(['did'])
          return 'did:post'
        },
      }
    },
    get viewer() {
      mockTrace.push(['viewer'])
      return {
        get bookmarked() {
          mockTrace.push(['bookmarked'])
          return bookmarked
        },
      }
    },
  }
  const screen = renderHook(
    () =>
      Port.usePostBookmark({
        post: post as never,
        logContext: 'FeedItem',
        entryPoint: 'PostMenu',
      }),
    {wrapper},
  )
  mockTrace.length = 0
  const pending = screen.result.current.toggleBookmark()
  let result: unknown
  try {
    result = await pending
  } catch (e) {
    result =
      e === raw
        ? 'same raw'
        : e === mockFatal
          ? 'same fatal'
          : e instanceof Error
            ? e.message
            : e
  }
  const events = mockTrace.slice()
  let undo: unknown
  if (isValidElement<{children: ReactNode[]}>(mockToast)) {
    const action = mockToast.props.children.at(-1)
    if (
      isValidElement<{
        label: string
        onPress: () => Promise<unknown>
        children: unknown
      }>(action)
    ) {
      mockFailure = undefined
      mockTrace.length = 0
      const undoResult = await action.props.onPress()
      undo = {
        label: action.props.label,
        result: undoResult,
      }
    }
  }
  screen.unmount()
  return {result, events, undo}
}
test('bookmark save, raw rejection and undo preserve async results and callback order', async () => {
  i18n.activate('en')
  mockClean = 'cleaned'
  mockRaw = 'raw text'
  const saved = await probe(false)
  expect(saved.result).toBe('saved')
  expect(saved.events.map(e => e[0])).toEqual([
    'bookmark',
    'metricGetter',
    'uri',
    'author',
    'did',
    'metric',
    'send',
  ])
  const removed = await probe(true)
  expect(removed.result).toBeUndefined()
  expect(removed.undo).toMatchObject({label: 'Undo', result: true})
  const failed = await probe(false, 'reject')
  expect(failed.events).toContainEqual(['cleanError', true])
  expect(failed.events).toContainEqual(['toast', 'cleaned', {type: 'error'}])
  expect(failed.result).toBeUndefined()
  expect((await probe(false, 'clean')).result).toBe('same fatal')
  expect((await probe(false, 'failureToast')).result).toBe('same fatal')
})
test('discover debug shows only authorized feed context and stops propagation before clipboard and toast', () => {
  globalI18n.loadAndActivate({locale: 'en', messages: en})
  mockInternal = false
  mockAccount = undefined
  mockEnabled = false
  reset()
  const hidden = render(
    createElement(DebugPort.DiscoverDebug, {feedContext: 'feed'}),
  )
  expect(hidden.queryByText('feed')).toBeNull()
  hidden.unmount()
  mockEnabled = true
  reset()
  const visible = render(
    createElement(DebugPort.DiscoverDebug, {feedContext: 'feed'}),
  )
  mockTrace.length = 0
  fireEvent.press(visible.getByText('feed'), {
    stopPropagation: () => mockTrace.push(['stop']),
  })
  expect(mockTrace).toEqual([
    ['stop'],
    ['clipboard', 'feed'],
    ['toast', 'Copied to clipboard', undefined],
  ])
  visible.unmount()
})
