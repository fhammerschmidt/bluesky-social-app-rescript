import {createRef as reactCreateRef, type PropsWithChildren} from 'react'
import {type ImagePickerAsset} from 'expo-image-picker'
import {RichText} from '@bsky/sdk/richtext'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type ComposerImage} from '#/state/ComposerImageState'
import {type PollEditor as PollEditorComponent} from '#/features/polls/PollEditor'
import {createPollDraft} from '#/features/polls/pollState'
import {type ComposerEmbeds as ComposerEmbedsComponent} from './ComposerAttachments'
import {ComposerPost} from './ComposerPost'
import {type PostDraft} from './state/composer'
import {
  type TextInputProps,
  type TextInputRef,
} from './text-input/TextInput.types'
import {type TopicButton as TopicButtonComponent} from './topics/TopicButton'

type Props = React.ComponentProps<typeof ComposerPost>
let mockWeb = false
let mockNative = true
let mockProfile: {avatar?: string; associated?: {labeler?: boolean}} | undefined
const mockInput = jest.fn((_props: TextInputProps) => {})
const mockAvatar = jest.fn((_props: Record<string, unknown>) => {})
const mockTopic = jest.fn(
  (_props: React.ComponentProps<typeof TopicButtonComponent>) => {},
)
const mockEmbeds = jest.fn(
  (_props: React.ComponentProps<typeof ComposerEmbedsComponent>) => {},
)
const mockPoll = jest.fn(
  (_props: React.ComponentProps<typeof PollEditorComponent>) => {},
)
const mockDelete = jest.fn(
  (_props: PropsWithChildren<{onPress: () => void; label: string}>) => {},
)
const mockPrompt = jest.fn(
  (_props: {onConfirm: () => void; title: string}) => {},
)
const mockOpen = jest.fn()
const mockPastedImage: ComposerImage = {
  alt: '',
  source: {
    id: 'photo',
    path: 'file:photo',
    mime: 'image/png',
    width: 10,
    height: 20,
  },
}
const mockPaste = jest.fn((_uri: string): Promise<ComposerImage> =>
  Promise.resolve(mockPastedImage),
)
const mockMetadata = jest.fn((_file: File): Promise<ImagePickerAsset> =>
  Promise.resolve({
    uri: 'blob:video',
    mimeType: 'video/mp4',
    width: 10,
    height: 20,
  }),
)
const mockToast = jest.fn((_text: string, _options: {type: string}) => {})
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({atom: String(key)})}),
}))
jest.mock('#/state/session', () => ({
  useSession: () => ({currentAccount: {did: 'did:plc:a'}}),
}))
jest.mock('#/state/queries/ProfileQueries', () =>
  jest.requireMock<typeof import('#/state/queries/profile')>(
    '#/state/queries/profile',
  ),
)
jest.mock('#/state/queries/profile', () => ({
  useProfileQuery: () => ({data: mockProfile}),
}))
jest.mock('#/state/queries/threadgate', () => ({
  createThreadgateRecord: jest.fn(),
}))
jest.mock('#/state/ComposerImageState', () => ({
  pasteImage: (uri: string) => mockPaste(uri),
}))
jest.mock('./videos/ComposerVideoMetadata', () => ({
  fromFile: (file: File) => mockMetadata(file),
}))
jest.mock('#/components/Toast', () => ({
  show: (text: string, opts: {type: string}) => mockToast(text, opts),
}))
jest.mock('./ComposerLifecycle', () => ({
  useHideKeyboardOnBackground: jest.fn(),
}))
jest.mock('./text-input/TextInput', () => {
  const component = (props: TextInputProps) => {
    mockInput(props)
    return props.header ?? null
  }
  return {TextInput: component, make: component}
})
jest.mock('#/view/com/util/UserAvatar', () => ({
  UserAvatar: (props: Record<string, unknown>) => {
    mockAvatar(props)
    return null
  },
}))
jest.mock('./topics/TopicButton', () => ({
  TopicButton: (props: React.ComponentProps<typeof TopicButtonComponent>) => {
    mockTopic(props)
    return null
  },
}))
jest.mock('./ComposerAttachments', () => ({
  ComposerEmbeds: (
    props: React.ComponentProps<typeof ComposerEmbedsComponent>,
  ) => {
    mockEmbeds(props)
    return null
  },
}))
jest.mock('#/features/polls/PollEditor', () => {
  const Editor = (props: React.ComponentProps<typeof PollEditorComponent>) => {
    mockPoll(props)
    return null
  }
  return {PollEditor: Editor, make: Editor}
})
jest.mock('#/components/Button', () => ({
  Button: (props: Parameters<typeof mockDelete>[0]) => {
    mockDelete(props)
    return props.children
  },
  ButtonIcon: () => null,
}))
jest.mock('#/components/Prompt', () => ({
  usePromptControl: () => ({open: mockOpen}),
  Basic: (props: Parameters<typeof mockPrompt>[0]) => {
    mockPrompt(props)
    return null
  },
}))
jest.mock('#/components/icons/SvgIconTimes', () => ({
  TimesLarge_Stroke2_Corner0_Rounded: () => null,
}))

const i18n = setupI18n({locale: 'en', messages: {en, de}})
function wrap(children: React.ReactNode) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
const post = (text = ''): PostDraft => ({
  id: 'p',
  richtext: new RichText({text}),
  labels: [],
  shortenedGraphemeLength: text.length,
  embed: {quote: undefined, media: undefined, link: undefined},
})
const current = (): Props => ({
  post: post(),
  dispatch: jest.fn(),
  textInputRef: reactCreateRef<TextInputRef>(),
  topicsEnabled: true,
  topicDisabled: false,
  isActive: true,
  isReply: false,
  isFirstPost: true,
  isLastPost: true,
  isPartOfThread: true,
  canRemovePost: true,
  canRemoveQuote: true,
  onClearVideo: jest.fn(),
  onSelectVideo: jest.fn(),
  onError: jest.fn(),
  onPublish: jest.fn(),
})
const latestInput = () => mockInput.mock.calls.at(-1)![0]
const flush = async (count = 12) => {
  for (let i = 0; i < count; i++) await Promise.resolve()
}

beforeEach(() => {
  jest.clearAllMocks()
  mockWeb = false
  mockNative = true
  mockProfile = undefined
  i18n.activate('en')
})

test('native body preserves focused input/labeler props, merged ref and topic/link/richtext callbacks', async () => {
  const props = current()
  mockProfile = {avatar: 'a', associated: {labeler: true}}
  const tree = await renderAsync(wrap(<ComposerPost {...props} />))
  expect(mockAvatar.mock.calls.at(-1)![0]).toMatchObject({
    avatar: 'a',
    size: 42,
    type: 'labeler',
  })
  const input = latestInput()
  expect(input).toMatchObject({
    placeholder: "What's up?",
    isActive: true,
    autoFocus: true,
    hasRightPadding: true,
    webForceMinHeight: false,
    accessible: true,
    accessibilityLabel: 'Write post',
    accessibilityHint: 'Compose posts up to 300 characters in length',
  })
  expect(input.onError).toBe(props.onError)
  expect(input.onPressPublish).toBe(props.onPublish)
  const api: TextInputRef = {
    focus: jest.fn(),
    blur: jest.fn(),
    getCursorPosition: jest.fn(),
    maybeClosePopup: jest.fn(),
  }
  if (typeof input.ref !== 'function')
    throw new Error('Expected merged ref callback')
  input.ref(api)
  expect(props.textInputRef?.current).toBe(api)
  const topic = mockTopic.mock.calls.at(-1)![0]
  expect(topic).toMatchObject({did: 'did:plc:a', disabled: false})
  topic.onSelect('topic')
  expect(props.dispatch).toHaveBeenLastCalledWith({
    type: 'update_post',
    postId: 'p',
    postAction: {type: 'update_topic', topic: {value: 'topic'}},
  })
  expect(api.focus).toHaveBeenCalledTimes(1)
  topic.onSelect(undefined)
  expect(props.dispatch).toHaveBeenLastCalledWith({
    type: 'update_post',
    postId: 'p',
    postAction: {type: 'update_topic', topic: undefined},
  })
  input.onNewLink('https://example.com')
  expect(props.dispatch).toHaveBeenLastCalledWith({
    type: 'update_post',
    postId: 'p',
    postAction: {type: 'embed_add_uri', uri: 'https://example.com'},
  })
  input.setRichText(props.post.richtext)
  expect(props.dispatch).toHaveBeenLastCalledWith({
    type: 'update_post',
    postId: 'p',
    postAction: {type: 'update_richtext', richtext: props.post.richtext},
  })
  input.onFocus()
  expect(props.dispatch).toHaveBeenLastCalledWith({
    type: 'focus_post',
    postId: 'p',
  })
  await tree.rerenderAsync(
    wrap(<ComposerPost {...props} canRemoveQuote={false} />),
  )
  expect(latestInput().onNewLink).toBe(input.onNewLink)
  mockEmbeds.mock.calls.at(-1)![0].clearVideo()
  expect(props.onClearVideo).toHaveBeenCalledWith('p')
})

test('web placeholder and height are controlled by reply, poll and content state', async () => {
  mockWeb = true
  mockNative = false
  const props = current()
  const tree = await renderAsync(wrap(<ComposerPost {...props} isReply />))
  expect(latestInput()).toMatchObject({
    placeholder: 'Write your reply',
    webForceMinHeight: true,
  })
  expect(mockTopic).not.toHaveBeenCalled()
  await tree.rerenderAsync(
    wrap(<ComposerPost {...props} isReply isFirstPost={false} />),
  )
  expect(latestInput().placeholder).toBe('Add another post')
  act(() => i18n.activate('de'))
  expect(latestInput().placeholder).toBe('Einen weiteren Post hinzufügen')
  act(() => i18n.activate('en'))
  const poll = createPollDraft()
  await tree.rerenderAsync(
    wrap(
      <ComposerPost
        {...props}
        post={{...post(''), poll}}
        pollQuestionErrorKey={3}
      />,
    ),
  )
  expect(latestInput()).toMatchObject({
    placeholder: 'Ask a question…',
    webForceMinHeight: false,
  })
  expect(mockPoll.mock.calls.at(-1)![0]).toMatchObject({
    poll,
    hasQuestion: false,
    questionErrorKey: 3,
  })
})

test('poll handlers forward canonical payloads, and delete is confirmed only for nonempty posts', async () => {
  const props = current()
  const tree = await renderAsync(wrap(<ComposerPost {...props} />))
  mockDelete.mock.calls.at(-1)![0].onPress()
  expect(props.dispatch).toHaveBeenLastCalledWith({
    type: 'remove_post',
    postId: 'p',
  })
  expect(mockOpen).not.toHaveBeenCalled()
  const poll = createPollDraft()
  await tree.rerenderAsync(
    wrap(<ComposerPost {...props} post={{...post('Question'), poll}} />),
  )
  mockDelete.mock.calls.at(-1)![0].onPress()
  expect(mockOpen).toHaveBeenCalledTimes(1)
  mockPrompt.mock.calls.at(-1)![0].onConfirm()
  expect(props.dispatch).toHaveBeenLastCalledWith({
    type: 'remove_post',
    postId: 'p',
  })
  const p = mockPoll.mock.calls.at(-1)![0]
  expect(p.hasQuestion).toBe(true)
  p.onAddOption()
  p.onRemoveOption('x')
  p.onChangeOption('x', 'text')
  p.onReorderOptions(['x'])
  p.onChangeEnd(poll.end)
  p.onChangeTheme(poll.theme)
  p.onRemove()
  p.onFocus?.()
  expect(props.dispatch).toHaveBeenLastCalledWith({
    type: 'focus_post',
    postId: 'p',
  })
  expect(props.dispatch).toHaveBeenCalledWith({
    type: 'update_post',
    postId: 'p',
    postAction: {type: 'poll_add_option'},
  })
  expect(props.dispatch).toHaveBeenCalledWith({
    type: 'update_post',
    postId: 'p',
    postAction: {type: 'poll_remove_option', optionId: 'x'},
  })
  expect(props.dispatch).toHaveBeenCalledWith({
    type: 'update_post',
    postId: 'p',
    postAction: {type: 'poll_update_option', optionId: 'x', text: 'text'},
  })
  expect(props.dispatch).toHaveBeenCalledWith({
    type: 'update_post',
    postId: 'p',
    postAction: {type: 'poll_reorder_options', optionIds: ['x']},
  })
  expect(props.dispatch).toHaveBeenCalledWith({
    type: 'update_post',
    postId: 'p',
    postAction: {type: 'poll_set_end', end: poll.end},
  })
  expect(props.dispatch).toHaveBeenCalledWith({
    type: 'update_post',
    postId: 'p',
    postAction: {type: 'poll_set_theme', theme: poll.theme},
  })
  expect(props.dispatch).toHaveBeenCalledWith({
    type: 'update_post',
    postId: 'p',
    postAction: {type: 'poll_remove'},
  })
})

test('native paste ignores video and forwards original image through gallery actions', async () => {
  const props = current()
  await renderAsync(wrap(<ComposerPost {...props} />))
  expect(
    latestInput().onPhotoPasted('data:video/mp4;base64,abc'),
  ).toBeUndefined()
  await act(flush)
  expect(mockMetadata).not.toHaveBeenCalled()
  expect(mockPaste).not.toHaveBeenCalled()
  latestInput().onPhotoPasted('data:image/gif;base64,abc')
  await act(flush)
  expect(mockPaste).toHaveBeenCalledWith('data:image/gif;base64,abc')
  expect(props.dispatch).toHaveBeenCalledWith({
    type: 'update_post',
    postId: 'p',
    postAction: {
      type: 'embed_add_images',
      images: [mockPastedImage],
    },
  })
})

test('web paste uses native fetch/blob/File Promise chain, preserves video asset and never awaits selection', async () => {
  mockWeb = true
  mockNative = false
  const video = {
    uri: 'blob:video',
    width: 10,
    height: 20,
    mimeType: 'video/mp4',
  }
  const onSelectVideo = jest.fn(
    (_id: string, _asset: ImagePickerAsset) => new Promise<void>(() => {}),
  )
  const props = {...current(), onSelectVideo}
  const blob = new Blob(['x'], {type: 'video/mp4'})
  const fetchMock = jest
    .spyOn(globalThis, 'fetch')
    .mockResolvedValue({blob: () => Promise.resolve(blob)} as Response)
  mockMetadata.mockResolvedValueOnce(video)
  try {
    await renderAsync(wrap(<ComposerPost {...props} />))
    expect(
      latestInput().onPhotoPasted('data:video/mp4;base64,abc'),
    ).toBeUndefined()
    await act(flush)
    expect(fetchMock).toHaveBeenCalledWith('data:video/mp4;base64,abc')
    const file = mockMetadata.mock.calls[0][0]
    expect(file).toBeInstanceOf(File)
    expect(file.name).toBe('pasted.mp4')
    expect(file.type).toBe('video/mp4')
    expect(onSelectVideo.mock.calls[0][1]).toBe(video)
    expect(onSelectVideo).toHaveBeenCalledWith('p', video)
    latestInput().onPhotoPasted('data:video/unknown;base64,abc')
    await act(flush)
    expect(mockToast).toHaveBeenCalledWith(
      'Unsupported video type: video/unknown',
      {type: 'error'},
    )
    expect(fetchMock).toHaveBeenCalledTimes(1)
    latestInput().onPhotoPasted('data:image/gif;base64,abc')
    await act(flush)
    const gifFile = mockMetadata.mock.calls[1][0]
    expect(gifFile.name).toBe('pasted.gif')
    expect(gifFile.type).toBe('image/gif')
  } finally {
    fetchMock.mockRestore()
  }
})

test('deferred browser paste does not invoke metadata or selection before each native Promise stage', async () => {
  mockWeb = true
  mockNative = false
  const props = current()
  const blob = new Blob(['x'], {type: 'video/mp4'})
  const video = {
    uri: 'blob:video',
    width: 10,
    height: 20,
    mimeType: 'video/mp4',
  }
  let resolveResponse!: (response: Response) => void
  let resolveBlob!: (blob: Blob) => void
  let resolveMetadata!: (asset: ImagePickerAsset) => void
  const blobFn = jest.fn(
    () =>
      new Promise<Blob>(resolve => {
        resolveBlob = resolve
      }),
  )
  const fetchMock = jest.spyOn(globalThis, 'fetch').mockImplementationOnce(
    () =>
      new Promise(resolve => {
        resolveResponse = resolve
      }),
  )
  mockMetadata.mockImplementationOnce(
    () =>
      new Promise(resolve => {
        resolveMetadata = resolve
      }),
  )
  try {
    await renderAsync(wrap(<ComposerPost {...props} />))
    latestInput().onPhotoPasted('data:video/mp4;base64,test')
    expect(fetchMock).toHaveBeenCalledTimes(1)
    expect(blobFn).not.toHaveBeenCalled()
    expect(mockMetadata).not.toHaveBeenCalled()
    resolveResponse({blob: blobFn} as unknown as Response)
    await act(flush)
    expect(blobFn).toHaveBeenCalledTimes(1)
    expect(mockMetadata).not.toHaveBeenCalled()
    resolveBlob(blob)
    await act(flush)
    expect(mockMetadata).toHaveBeenCalledTimes(1)
    expect(props.onSelectVideo).not.toHaveBeenCalled()
    resolveMetadata(video)
    await act(flush)
    expect(props.onSelectVideo).toHaveBeenCalledWith('p', video)
  } finally {
    fetchMock.mockRestore()
  }
})
