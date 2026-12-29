import {BackHandler, Keyboard} from 'react-native'
import {RichText} from '@bsky/sdk/richtext'
import {type QueryClient} from '@tanstack/react-query'
import {act, renderHook} from '@testing-library/react-native'

import type * as Prompt from '#/components/Prompt'
import {type AnalyticsContextType} from '#/analytics'
import {createPollDraft} from '#/features/polls/pollState'
import * as Close from './ComposerClose'
import {type CancelRef} from './ComposerLifecycle'
import {
  type ComposerAction,
  type ComposerState,
  type PostDraft,
} from './state/composer'
import {type TextInputRef} from './text-input/TextInput.types'

let mockAndroid = false
let mockIPad = false
let mockInsets = {top: 10, bottom: 20}
const mockClearThumbnailCache = jest.fn()
const mockRevoke = jest.fn()
jest.mock('#/alf', () => ({useTheme: jest.fn()}))
jest.mock('#/lib/appState', () => ({useAppState: jest.fn()}))
jest.mock('react-native-reanimated', () => ({scrollTo: jest.fn()}))
jest.mock('react-native-worklets', () => ({}))
jest.mock('#/state/ComposerImageState', () => ({}))
jest.mock('#/logger', () => ({logger: {warn: jest.fn(), error: jest.fn()}}))
jest.mock('#/state/queries/threadgate', () => ({
  createThreadgateRecord: jest.fn(),
}))
jest.mock('#/env', () => ({
  get IS_ANDROID() {
    return mockAndroid
  },
  get IS_IPAD() {
    return mockIPad
  },
}))
jest.mock('react-native-safe-area-context', () => ({
  useSafeAreaInsets: () => mockInsets,
}))
jest.mock('./videos/VideoTranscodeBackdrop', () => ({
  clearThumbnailCache: (client: unknown) => mockClearThumbnailCache(client),
}))
jest.mock('./drafts/state/DraftMediaStorage', () => ({
  revokeAllMediaUrls: () => mockRevoke(),
}))
const post = (
  text: string,
  shortenedGraphemeLength = text.length,
): PostDraft => ({
  id: 'one',
  richtext: new RichText({text}),
  shortenedGraphemeLength,
  labels: [],
  embed: {quote: undefined, media: undefined, link: undefined},
})
const state = (posts: PostDraft[], draftId?: string, isDirty = false) =>
  ({thread: {posts}, draftId, isDirty}) as ComposerState
beforeEach(() => {
  jest.clearAllMocks()
  mockAndroid = false
  mockIPad = false
  mockInsets = {top: 10, bottom: 20}
})
afterEach(() => jest.restoreAllMocks())

test('post and clear dispatch callbacks retain dependency semantics and discard callback results', () => {
  const dispatch = jest.fn((_action: ComposerAction) => 'not returned')
  const next = jest.fn((_action: ComposerAction) => 'not returned')
  const {result, rerender} = renderHook(
    ({fn, id}: {fn: typeof dispatch; id: string}) => ({
      post: Close.useDispatchPost(fn, id),
      video: Close.useClearVideo(fn),
      clear: Close.useClearComposer(fn, undefined),
    }),
    {initialProps: {fn: dispatch, id: 'a'}},
  )
  const action = {type: 'poll_add'} as const
  expect(result.current.post(action)).toBeUndefined()
  expect(dispatch).toHaveBeenLastCalledWith({
    type: 'update_post',
    postId: 'a',
    postAction: action,
  })
  const old = result.current.post
  rerender({fn: next, id: 'a'})
  expect(result.current.post).toBe(old)
  expect(result.current.video('b')).toBeUndefined()
  expect(next).toHaveBeenLastCalledWith({
    type: 'update_post',
    postId: 'b',
    postAction: {type: 'embed_remove_video'},
  })
  expect(result.current.clear()).toBeUndefined()
  expect(next.mock.calls.at(-1)?.[0]).toStrictEqual({
    type: 'clear',
    initInteractionSettings: undefined,
  })
  rerender({fn: next, id: 'b'})
  expect(result.current.post).not.toBe(old)
  result.current.post(action)
  expect(next).toHaveBeenLastCalledWith({
    type: 'update_post',
    postId: 'b',
    postAction: action,
  })
})

test('close and discard report metrics before closing, retain raw text length and exact cleanup order', () => {
  const trace: string[] = []
  jest.spyOn(Keyboard, 'dismiss').mockImplementation(() => {
    trace.push('keyboard')
  })
  const client = {} as QueryClient
  mockClearThumbnailCache.mockImplementation((actual: QueryClient) => {
    expect(actual).toBe(client)
    trace.push('cache')
  })
  mockRevoke.mockImplementation(() => trace.push('revoke'))
  const close = jest.fn(() => trace.push('close'))
  const metric = jest.fn(() => trace.push('metric'))
  const ax = {metric} as unknown as AnalyticsContextType
  const {result, rerender} = renderHook(
    ({posts}: {posts: PostDraft[]}) => {
      const onClose = Close.useClose(close, client)
      return {
        onDiscard: Close.useDiscard(posts, ax, onClose),
        empty: Close.useIsComposerEmpty(posts),
        style: Close.useViewStyles(),
      }
    },
    {initialProps: {posts: [post(' 🐈 ')]}},
  )
  expect(result.current.style).toEqual({paddingTop: 0, paddingBottom: 20})
  expect(result.current.empty).toBe(false)
  expect(result.current.onDiscard()).toBeUndefined()
  expect(trace).toEqual(['metric', 'close', 'cache', 'revoke'])
  expect(metric).toHaveBeenLastCalledWith('draft:discard', {
    logContext: 'ComposerClose',
    hadContent: true,
    textLength: 4,
  })
  mockAndroid = true
  mockInsets = {top: 11, bottom: 22}
  trace.length = 0
  rerender({posts: [post('   ')]})
  expect(result.current.style).toEqual({paddingTop: 11, paddingBottom: 22})
  expect(result.current.empty).toBe(true)
  result.current.onDiscard()
  expect(trace).toEqual(['metric', 'keyboard', 'close', 'cache', 'revoke'])
  expect(metric).toHaveBeenLastCalledWith('draft:discard', {
    logContext: 'ComposerClose',
    hadContent: false,
    textLength: 3,
  })
  const withPoll = post('')
  withPoll.poll = createPollDraft()
  withPoll.poll.options[0].text = 'choice'
  rerender({posts: [withPoll]})
  expect(result.current.empty).toBe(false)
  result.current.onDiscard()
  expect(metric).toHaveBeenLastCalledWith('draft:discard', {
    logContext: 'ComposerClose',
    hadContent: true,
    textLength: 0,
  })
})

test('cancel handles saving, popup, dirty draft, Android back and imperative cleanup', () => {
  const trace: string[] = []
  const close = jest.fn(() => {
    trace.push('close')
  })
  const closeDialogs = jest.fn(() => {
    trace.push('dialogs')
    return false
  })
  const open = jest.fn(() => {
    trace.push('prompt')
  })
  const maybeClosePopup = jest.fn(() => {
    trace.push('popup')
    return false
  })
  const textInputRef = {
    current: {maybeClosePopup},
  } as unknown as React.RefObject<TextInputRef | null>
  const prompt = {open} as unknown as ReturnType<typeof Prompt.usePromptControl>
  const cancelRef = {current: null} as React.RefObject<CancelRef | null>
  jest.spyOn(Keyboard, 'dismiss').mockImplementation(() => {
    trace.push('keyboard')
  })
  const remove = jest.fn()
  const add = jest
    .spyOn(BackHandler, 'addEventListener')
    .mockReturnValue({remove})
  mockAndroid = true
  const {result, rerender, unmount} = renderHook(
    ({saving, current}: {saving: boolean; current: ComposerState}) => {
      const cancel = Close.useCancel(
        saving,
        textInputRef,
        current,
        closeDialogs,
        prompt,
        close,
      )
      Close.useCancelHandle(cancelRef, cancel, closeDialogs)
      return cancel
    },
    {initialProps: {saving: true, current: state([post('text')])}},
  )
  expect(cancelRef.current?.onPressCancel).toBe(result.current)
  act(() => result.current())
  expect(trace).toEqual([])
  rerender({saving: false, current: state([post('text')])})
  maybeClosePopup.mockImplementationOnce(() => {
    trace.push('popup')
    return true
  })
  act(() => result.current())
  expect(trace).toEqual(['popup'])
  trace.length = 0
  act(() => result.current())
  expect(trace).toEqual(['popup', 'dialogs', 'keyboard', 'prompt'])
  trace.length = 0
  rerender({saving: false, current: state([post('text')], 'draft')})
  act(() => result.current())
  expect(trace).toEqual(['popup', 'close'])
  trace.length = 0
  rerender({saving: false, current: state([post('text')], 'draft', true)})
  const callback = add.mock.calls.at(-1)![1]
  closeDialogs.mockImplementationOnce(() => {
    trace.push('dialogs')
    return true
  })
  expect(callback({} as Parameters<typeof callback>[0])).toBe(true)
  expect(trace).toEqual(['dialogs'])
  trace.length = 0
  expect(callback({} as Parameters<typeof callback>[0])).toBe(true)
  expect(trace).toEqual(['dialogs', 'popup', 'dialogs', 'keyboard', 'prompt'])
  expect(add.mock.calls.at(-1)?.[0]).toBe('hardwareBackPress')
  unmount()
  expect(remove.mock.calls.length).toBe(add.mock.calls.length)
  expect(cancelRef.current).toBeNull()
})
