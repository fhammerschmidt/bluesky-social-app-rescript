import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {type Client} from '@atproto/lex'
import {RichText} from '@bsky/sdk/richtext'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {fireEvent, render} from '@testing-library/react-native'

import {type NavigationProp} from '#/lib/routes/types'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {
  type ComposerOpts,
  type OnPostSuccessData,
} from '#/state/shell/ShellComposerState'
import {app} from '#/lexicons'
import * as Completion from './ComposerCompletion'
import {type PostDraft} from './state/composer'

const mockShow = jest.fn(
  (_element: React.ReactElement, _options: unknown) => {},
)
jest.mock('#/components/Toast', () => ({
  Outer: MockView,
  Icon: () => null,
  Text: MockText,
  Action: ({
    children,
    label,
    onPress,
  }: {
    children: React.ReactNode
    label: string
    onPress: () => void
  }) => (
    <MockPressable
      accessibilityLabel={label}
      accessibilityHint={label}
      onPress={onPress}>
      <MockText>{children}</MockText>
    </MockPressable>
  ),
  show: (element: React.ReactElement, options: unknown) =>
    mockShow(element, options),
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
const post = (id: string): PostDraft => ({
  id,
  richtext: new RichText({text: 'text'}),
  shortenedGraphemeLength: 4,
  labels: [],
  embed: {quote: undefined, media: undefined, link: undefined},
})
const uri = 'at://did:plc:owner/app.bsky.feed.post/abc'
const item = (quoteCount?: number) => ({
  value: {$type: 'app.bsky.unspecced.defs#threadItemPost', post: {quoteCount}},
})
const replyTo = {uri: 'at://reply'} as ComposerOpts['replyTo']
beforeEach(() => {
  jest.clearAllMocks()
  jest.useFakeTimers()
  i18n.activate('en')
})
afterEach(() => jest.useRealTimers())

test('publication wait retries wrong count and nonpost views with exact API schema, delay and result identity', async () => {
  const thread = [item(), item()]
  const call = jest
    .fn()
    .mockResolvedValueOnce({thread: [item()]})
    .mockResolvedValueOnce({
      thread: [
        item(),
        {value: {$type: 'app.bsky.unspecced.defs#threadItemNotFound'}},
      ],
    })
    .mockResolvedValueOnce({thread})
  const client = {call} as unknown as Client
  const promise = Completion.waitForPublishedThread(client, uri, 2)
  await jest.advanceTimersByTimeAsync(0)
  expect(call).toHaveBeenCalledTimes(1)
  await jest.advanceTimersByTimeAsync(999)
  expect(call).toHaveBeenCalledTimes(1)
  await jest.advanceTimersByTimeAsync(1)
  expect(call).toHaveBeenCalledTimes(2)
  await jest.advanceTimersByTimeAsync(1000)
  expect(await promise).toBe(thread)
  expect(call.mock.calls).toEqual(
    Array.from({length: 3}, () => [
      app.bsky.unspecced.getPostThreadV2,
      {anchor: uri, above: false, below: 1, branchingFactor: 1},
    ]),
  )
})
test('retry propagates the final actual raw error after all five attempts and delays', async () => {
  const bad = {
    get RE_EXN_ID() {
      throw Error('must not inspect')
    },
  }
  const call = jest.fn().mockRejectedValue(bad)
  const promise = Completion.waitForPublishedThread(
    {call} as unknown as Client,
    uri,
    1,
  )
  const check = expect(promise).rejects.toBe(bad)
  await jest.advanceTimersByTimeAsync(4999)
  expect(call).toHaveBeenCalledTimes(5)
  await jest.advanceTimersByTimeAsync(1)
  await check
})
test('direct completion calls original callbacks then closes, waits 500 ms and renders localized action with navigation', async () => {
  const trace: string[] = []
  const client = {call: jest.fn()} as unknown as Client
  const onPost = jest.fn((_uri: string | undefined) => trace.push('post'))
  const onSuccess = jest.fn((_data: OnPostSuccessData) => trace.push('success'))
  const onClose = jest.fn(() => trace.push('close'))
  const navigate = jest.fn()
  const navigation = {navigate} as unknown as NavigationProp
  Completion.complete(
    client,
    undefined,
    undefined,
    uri,
    undefined,
    onPost,
    onSuccess,
    onClose,
    [post('a')],
    {handle: 'good.test'},
    navigation,
    i18n,
  )
  expect(trace).toEqual(['post', 'success', 'close'])
  expect(onPost).toHaveBeenCalledWith(uri)
  expect(onSuccess).toHaveBeenCalledWith(undefined)
  expect(mockShow).not.toHaveBeenCalled()
  await jest.advanceTimersByTimeAsync(499)
  expect(mockShow).not.toHaveBeenCalled()
  await jest.advanceTimersByTimeAsync(1)
  expect(mockShow.mock.calls[0][1]).toEqual({type: 'success'})
  const tree = render(
    <I18nProvider i18n={i18n}>{mockShow.mock.calls[0][0]}</I18nProvider>,
  )
  expect(tree.getByText('Your post was sent')).toBeTruthy()
  expect(tree.getByText('View')).toBeTruthy()
  fireEvent.press(tree.getByLabelText('View post'))
  expect(navigate).toHaveBeenCalledWith('PostThread', {
    name: 'good.test',
    rkey: 'abc',
  })
  tree.unmount()
  mockShow.mockClear()
  Completion.complete(
    client,
    undefined,
    replyTo,
    uri,
    undefined,
    onPost,
    onSuccess,
    onClose,
    [post('b'), post('c')],
    {handle: 'handle.invalid'},
    navigation,
    i18n,
  )
  i18n.activate('de')
  await jest.advanceTimersByTimeAsync(500)
  const threadToast = render(
    <I18nProvider i18n={i18n}>{mockShow.mock.calls[0][0]}</I18nProvider>,
  )
  expect(threadToast.getByText('Deine Posts wurden gesendet')).toBeTruthy()
  expect(threadToast.getByText('Ansehen')).toBeTruthy()
  fireEvent.press(threadToast.getByLabelText('Post ansehen'))
  expect(navigate).toHaveBeenLastCalledWith('PostThread', {
    name: 'did:plc:owner',
    rkey: 'abc',
  })
  threadToast.unmount()
})
test('quote completion waits for actual changed quote count while toast timing and close stay independent', async () => {
  const quoteUri = 'at://did:plc:quote/app.bsky.feed.post/xyz'
  const quote = {
    uri: quoteUri,
    quoteCount: 2,
  } as unknown as ComposerOpts['quote']
  const call = jest
    .fn()
    .mockResolvedValueOnce({thread: [item(2)]})
    .mockResolvedValueOnce({thread: [item(3)]})
  const trace: string[] = []
  const onPost = jest.fn(() => trace.push('post'))
  const onSuccess = jest.fn(() => trace.push('success'))
  const onClose = jest.fn(() => trace.push('close'))
  const data = {
    replyToUri: undefined,
    posts: [item()],
  } as unknown as OnPostSuccessData
  Completion.complete(
    {call} as unknown as Client,
    quote,
    replyTo,
    uri,
    data,
    onPost,
    onSuccess,
    onClose,
    [post('a')],
    undefined,
    {navigate: jest.fn()} as unknown as NavigationProp,
    i18n,
  )
  expect(trace).toEqual(['close'])
  await jest.advanceTimersByTimeAsync(500)
  expect(mockShow).toHaveBeenCalledTimes(1)
  expect(trace).toEqual(['close'])
  const tree = render(
    <I18nProvider i18n={i18n}>{mockShow.mock.calls[0][0]}</I18nProvider>,
  )
  expect(tree.getByText('Your reply was sent')).toBeTruthy()
  tree.unmount()
  await jest.advanceTimersByTimeAsync(500)
  expect(trace).toEqual(['close', 'post', 'success'])
  expect(onPost).toHaveBeenCalledWith(uri)
  expect(onSuccess).toHaveBeenCalledWith(data)
  expect(call.mock.calls).toEqual(
    Array.from({length: 2}, () => [
      app.bsky.unspecced.getPostThreadV2,
      {anchor: quoteUri, above: false, below: 0, branchingFactor: 0},
    ]),
  )
})
