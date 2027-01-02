import {createElement as mockCreateElement, type ReactNode} from 'react'
import {Text as MockText} from 'react-native'
import {getMain, XrpcResponseError} from '@atproto/lex'
import {i18n as globalI18n, setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {app} from '#/lexicons'
import {KnownError, PostFeedErrorMessage} from './PostFeedErrorMessage'

type Props = Parameters<typeof PostFeedErrorMessage>[0]
const mockPalette = {
  text: {color: 'text'},
  textLight: {color: 'light'},
  border: {borderColor: 'border'},
  viewLight: {backgroundColor: 'bg'},
  colors: {text: 'text'},
}
const mockTrace: unknown[][] = []
const mockNavigation = {
  navigate(this: unknown, route: string, params: unknown) {
    mockTrace.push(['navigate', route, params, this === mockNavigation])
    return 87
  },
}
const mockControl = {
  open(this: unknown) {
    mockTrace.push(['open', this === mockControl])
    return 73
  },
}
const mockLogger = {
  error(this: unknown, message: string, details: unknown) {
    mockTrace.push(['error', message, details, this === mockLogger])
  },
}
const mockButtons = new Map<string, ButtonProps>()
const mockPrompt = jest.fn((_props: PromptProps) => {})
const mockEmpty = jest.fn((_props: Record<string, unknown>) => {})
const mockError = jest.fn(
  (_props: {message: string; onPressTryAgain: () => void}) => {},
)
let mockRemove = jest.fn((_feed: unknown) =>
  Promise.resolve<unknown>(undefined),
)
type ButtonProps = {type: string; label: string; onPress: () => unknown}
type PromptProps = {
  control: unknown
  title: string
  description: string
  onConfirm: () => void
  confirmButtonCta: string
  confirmButtonColor: string
}
const mockSavedFeed = {
  id: 'ours',
  type: 'feed',
  value: 'at://did:plc:owner/app.bsky.feed.generator/example',
  pinned: true,
  [Symbol('extra')]: 42,
} as NonNullable<Props['savedFeedConfig']>
const mockFailure = {
  get RE_EXN_ID() {
    throw Error('must not inspect native exception')
  },
  reason: Symbol('raw'),
}
const mockTryAgain = jest.fn(() => mockTrace.push(['retry']))

jest.mock('#/lib/hooks/usePalette', () => ({usePalette: () => mockPalette}))
jest.mock('@react-navigation/native', () => ({
  useNavigation: () => mockNavigation,
}))
jest.mock('#/state/queries/preferences', () => ({
  useRemoveFeedMutation: () => ({
    get mutateAsync() {
      mockTrace.push(['mutation-read'])
      return mockRemove
    },
  }),
}))
jest.mock('#/logger', () => ({
  get logger() {
    return mockLogger
  },
}))
jest.mock('#/components/Prompt', () => ({
  usePromptControl: () => mockControl,
  Basic: (props: PromptProps) => {
    mockPrompt(props)
    return null
  },
}))
jest.mock('#/components/icons/SvgIconWarning', () => ({
  Warning_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/view/com/util/EmptyState', () => {
  const mockComponentAlias = (props: Record<string, unknown>) => {
    'use no memo'
    mockEmpty(props)
    return mockCreateElement(
      MockText,
      {testID: 'empty'},
      props.message as string,
    )
  }
  return {EmptyState: mockComponentAlias, make: mockComponentAlias}
})
jest.mock('#/view/com/util/error/ErrorMessage', () => ({
  ErrorMessage: (props: {message: string; onPressTryAgain: () => void}) => {
    mockError(props)
    return mockCreateElement(MockText, {testID: 'error'}, props.message)
  },
}))
jest.mock('#/view/com/util/forms/LegacyFormButton', () => ({
  Button: (props: ButtonProps) => {
    mockButtons.set(props.label, props)
    return mockCreateElement(MockText, {testID: 'button'}, props.label)
  },
}))
jest.mock('#/view/com/util/text/Text', () => ({
  Text: ({style, children}: {style: object; children: ReactNode}) =>
    mockCreateElement(MockText, {style}, children),
}))
jest.mock('#/view/com/util/LegacyToast', () => ({
  show: (message: string, icon: string) =>
    mockTrace.push(['toast', message, icon]),
}))
const locales = [
  setupI18n({locale: 'en', messages: {en: {}}}),
  setupI18n({locale: 'de', messages: {de}}),
]
const wrap = (local = locales[0]) =>
  function LocalProvider({children}: {children: ReactNode}) {
    return <I18nProvider i18n={local}>{children}</I18nProvider>
  }
const clear = () => {
  mockTrace.length = 0
  mockButtons.clear()
  mockPrompt.mockClear()
  mockEmpty.mockClear()
  mockError.mockClear()
  mockRemove.mockClear()
  mockTryAgain.mockClear()
}
beforeEach(() => globalI18n.loadAndActivate({locale: 'en', messages: {}}))
const canonicalFeed =
  'feedgen|at://did:plc:owner/app.bsky.feed.generator/example' as Props['feedDesc']
const responseError = (error: string, status = 400) =>
  new XrpcResponseError(
    getMain(app.bsky.feed.getAuthorFeed),
    new Response(JSON.stringify({error}), {
      status,
      headers: {'content-type': 'application/json'},
    }),
    {encoding: 'application/json', body: {error}},
  )
test('exported known error enum retains exact runtime spelling and order', () => {
  const keys = [
    'Block',
    'FeedgenDoesNotExist',
    'FeedgenMisconfigured',
    'FeedgenBadResponse',
    'FeedgenOffline',
    'FeedgenUnknown',
    'FeedSignedInOnly',
    'FeedTooManyRequests',
    'Unknown',
  ]
  expect(KnownError).toEqual(Object.fromEntries(keys.map(key => [key, key])))
  expect(Reflect.ownKeys(KnownError)).toEqual(keys)
})

test.each([
  {
    name: 'hidden blocked author',
    feedDesc: 'author|did:plc:owner',
    error: responseError('BlockedActor'),
    expected: 'Posts hidden',
    buttons: [],
  },
  {
    name: 'signed in only',
    feedDesc: canonicalFeed,
    error: new Error('FeedSignedInOnly'),
    expected: 'This content is not viewable without a Bluesky account.',
    buttons: [],
  },
  {
    name: 'rate limited',
    feedDesc: canonicalFeed,
    error: responseError('Other', 429),
    expected:
      'This feed is currently receiving high traffic and is temporarily unavailable. Please try again later.',
    buttons: [],
  },
  {
    name: 'deleted saved feed',
    feedDesc: canonicalFeed,
    error: new Error('could not find feed and feed unavailable'),
    savedFeedConfig: mockSavedFeed,
    expected:
      "Hmm, we're having trouble finding this feed. It may have been deleted.",
    buttons: ['Remove feed', 'View profile'],
  },
  {
    name: 'deleted unsaved feed',
    feedDesc: canonicalFeed,
    error: new Error('could not find feed'),
    expected:
      "Hmm, we're having trouble finding this feed. It may have been deleted.",
    buttons: ['View profile'],
  },
  {
    name: 'offline',
    feedDesc: canonicalFeed,
    error: new Error('feed unavailable'),
    expected:
      'Hmm, the feed server appears to be offline. Please let the feed owner know about this issue.',
    buttons: ['View profile'],
  },
  {
    name: 'misconfigured',
    feedDesc: canonicalFeed,
    error: new Error('invalid did document and invalid response'),
    expected:
      'Hmm, the feed server appears to be misconfigured. Please let the feed owner know about this issue.',
    buttons: ['View profile'],
  },
  {
    name: 'bad response',
    feedDesc: canonicalFeed,
    error: new Error('invalid response'),
    expected:
      'Hmm, the feed server gave a bad response. Please let the feed owner know about this issue.',
    buttons: ['View profile'],
  },
  {
    name: 'unknown feed',
    feedDesc: canonicalFeed,
    error: new Error('plain failure'),
    expected:
      'Hmm, some kind of issue occurred when contacting the feed server. Please let the feed owner know about this issue.',
    buttons: ['View profile'],
  },
  {
    name: 'unknown non-feed',
    feedDesc: 'author|did:plc:owner',
    error: new Error('plain failure'),
    expected: 'plain failure',
    buttons: [],
  },
])(
  'renders exact known error category and CTA for $name',
  ({feedDesc, error, expected, buttons, ...other}) => {
    clear()
    const screen = render(
      mockCreateElement(PostFeedErrorMessage, {
        feedDesc: feedDesc as Props['feedDesc'],
        error,
        onPressTryAgain: mockTryAgain,
        ...('savedFeedConfig' in other
          ? {savedFeedConfig: other.savedFeedConfig}
          : {}),
      }),
      {wrapper: wrap()},
    )
    expect(screen.getByText(expected)).toBeTruthy()
    expect([...mockButtons.keys()]).toEqual(buttons)
    if (mockError.mock.calls.length > 0) {
      mockError.mock.calls[0][0].onPressTryAgain()
      expect(mockTryAgain).toHaveBeenCalledTimes(1)
    }
    screen.unmount()
  },
)

test('malformed generator URI keeps the empty owner fallback and translated server message', () => {
  clear()
  const screen = render(
    mockCreateElement(PostFeedErrorMessage, {
      feedDesc: 'feedgen|invalid',
      error: new Error('feed unavailable'),
      onPressTryAgain: mockTryAgain,
    }),
    {wrapper: wrap()},
  )
  expect(screen.getByText('Message from server: feed unavailable')).toBeTruthy()
  mockButtons.get('View profile')?.onPress()
  expect(mockTrace.at(-1)).toEqual(['navigate', 'Profile', {name: ''}, true])
  screen.unmount()
})

test.each(['success', 'reject', 'sync-throw'] as const)(
  'preserves profile link receiver, exact remove reference, raw failure and prompt behavior (%s)',
  async scenario => {
    const capture = async (Component: typeof PostFeedErrorMessage) => {
      clear()
      let resolve!: (value: unknown) => void, reject!: (reason: unknown) => void
      const pending = new Promise<unknown>((a, b) => {
        resolve = a
        reject = b
      })
      mockRemove = jest.fn(feed => {
        mockTrace.push(['remove', feed])
        if (scenario === 'sync-throw') {
          // oxlint-disable-next-line typescript/only-throw-error -- test arbitrary native raw reason
          throw mockFailure
        }
        return pending
      })
      const screen = render(
        mockCreateElement(Component, {
          feedDesc: canonicalFeed,
          error: new Error('could not find feed'),
          savedFeedConfig: mockSavedFeed,
          onPressTryAgain: mockTryAgain,
        }),
        {wrapper: wrap()},
      )
      const remove = mockButtons.get('Remove feed'),
        view = mockButtons.get('View profile')
      if (!remove || !view) throw Error('missing CTA')
      mockTrace.length = 0
      expect(view.onPress()).toBeUndefined()
      mockPrompt.mock.lastCall?.[0].onConfirm()
      expect(mockRemove).not.toHaveBeenCalled()
      expect(mockTrace).toEqual([
        ['navigate', 'Profile', {name: 'did:plc:owner'}, true],
        ['open', true],
      ])
      const result = remove.onPress() as Promise<unknown>
      expect(mockRemove.mock.calls[0][0]).toBe(mockSavedFeed)
      if (scenario === 'reject') reject(mockFailure)
      if (scenario === 'success') resolve('ignored')
      const ticks: number[] = []
      for (let i = 0; i < 5; i++) {
        await Promise.resolve()
        ticks.push(mockTrace.length)
      }
      expect(await result).toBeUndefined()
      if (scenario !== 'success') {
        const last = mockTrace.at(-1)
        expect(last?.[0]).toBe('error')
        expect((last?.[2] as {message: unknown}).message).toBe(mockFailure)
        expect(last?.[3]).toBe(true)
      }
      const receipt = {
        trace: mockTrace.map(event =>
          event[0] === 'error'
            ? [event[0], event[1], 'raw-token', event[3]]
            : event,
        ),
        ticks,
      }
      screen.unmount()
      return receipt
    }
    await capture(PostFeedErrorMessage)
  },
)
