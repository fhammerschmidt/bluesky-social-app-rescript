import {createElement as mockCreateElement, type PropsWithChildren} from 'react'
import {Pressable as MockPressable, View as MockView} from 'react-native'
import {type UriString} from '@atproto/lex'
import {RichText} from '@bsky/sdk/richtext'
import {fireEvent, renderAsync} from '@testing-library/react-native'

import {type VideoTelemetry} from '#/lib/media/video/videoTelemetry'
import {type ComposerImage} from '#/state/ComposerImageState'
import {createPostgateRecord} from '#/state/queries/postgate/PostgatePolicy'
import {type ThreadgateAllowUISetting} from '#/state/queries/threadgate/types'
import {type Gif} from '#/features/gifPicker/types'
import {createPollDraft} from '#/features/polls/pollState'
import {ComposerEmbeds, ComposerPills} from './ComposerAttachments'
import {
  type ComposerAction,
  type EmbedDraft,
  type PostDraft,
  type ThreadDraft,
} from './state/composer'
import {createVideoState, videoReducer} from './state/ComposerVideoState'
import {type VideoState} from './state/video'

let mockWeb = false
const mockGallery = jest.fn((_props: unknown) => {})
const mockGif = jest.fn((_props: unknown) => {})
const mockGifAlt = jest.fn((_props: unknown) => {})
const mockLink = jest.fn((_props: unknown) => {})
const mockQuote = jest.fn((_props: unknown) => {})
const mockRemove = jest.fn((_props: unknown) => {})
const mockProcessing = jest.fn((_props: unknown) => {})
const mockPreview = jest.fn((_props: unknown) => {})
const mockSubtitle = jest.fn((_props: unknown) => {})
const mockThreadgate = jest.fn((_props: unknown) => {})
const mockLabels = jest.fn((_props: unknown) => {})
const mockLayout = jest.fn((_props: unknown) => {})
const mockAnimated = jest.fn((_props: unknown) => {})
const mockZoomIn = {animation: 'zoomIn'}
const mockZoomOut = {animation: 'zoomOut'}
const mockCaptionUpdater = (captions: VideoState['captions']) => captions
const mockNextPostgate = createPostgateRecord({post: '', embeddingRules: []})
const mockNextSettings: ThreadgateAllowUISetting[] = [{type: 'nobody'}]
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({atom: String(key)})}),
  native: (value: unknown) => (mockWeb ? undefined : value),
  useTheme: () => ({atoms: {bg: {backgroundColor: '#fff'}}}),
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {
    View: (props: PropsWithChildren<{style?: unknown}>) => {
      mockAnimated(props)
      return mockCreateElement(MockView, null, props.children)
    },
  },
  ZoomIn: mockZoomIn,
  ZoomOut: mockZoomOut,
  LayoutAnimationConfig: (
    props: PropsWithChildren<{skipExiting?: boolean}>,
  ) => {
    mockLayout(props)
    return props.children
  },
}))
jest.mock('#/view/com/composer/photos/Gallery', () => ({
  Gallery: (p: unknown) => {
    mockGallery(p)
    return mockCreateElement(MockView, {testID: 'gallery'})
  },
}))
jest.mock('#/view/com/composer/ExternalEmbed', () => ({
  ExternalEmbedGif: (p: {onRemove: () => void}) => {
    mockGif(p)
    return mockCreateElement(MockPressable, {
      testID: 'remove-gif',
      onPress: p.onRemove,
    })
  },
  ExternalEmbedLink: (p: {onRemove: () => void}) => {
    mockLink(p)
    return mockCreateElement(MockPressable, {
      testID: 'remove-link',
      onPress: p.onRemove,
    })
  },
}))
jest.mock('#/view/com/composer/GifAltText', () => ({
  GifAltTextDialog: (p: {onSubmit: (alt: string) => void}) => {
    mockGifAlt(p)
    return mockCreateElement(MockPressable, {
      testID: 'gif-alt',
      onPress: () => p.onSubmit('new alt'),
    })
  },
}))
jest.mock('#/view/com/composer/ExternalEmbedRemoveBtn', () => ({
  ExternalEmbedRemoveBtn: (p: {onRemove: () => void}) => {
    mockRemove(p)
    return mockCreateElement(MockPressable, {
      testID: 'remove-quote',
      onPress: p.onRemove,
    })
  },
}))
jest.mock('#/components/Post/Embed/LazyQuoteEmbed', () => ({
  LazyQuoteEmbed: (p: unknown) => {
    mockQuote(p)
    return mockCreateElement(MockView, {testID: 'quote'})
  },
}))
jest.mock('#/view/com/composer/videos/VideoTranscodeProgress', () => ({
  VideoTranscodeProgress: (p: {clear: () => void}) => {
    mockProcessing(p)
    return mockCreateElement(MockPressable, {
      testID: 'transcode',
      onPress: p.clear,
    })
  },
}))
jest.mock('#/view/com/composer/videos/VideoPreview', () => ({
  VideoPreview: (p: {clear: () => void}) => {
    mockPreview(p)
    return mockCreateElement(MockPressable, {
      testID: 'preview',
      onPress: p.clear,
    })
  },
}))
jest.mock('#/view/com/composer/videos/SubtitleDialog', () => ({
  SubtitleDialogBtn: (p: {
    saveAltText: (text: string) => void
    setCaptions: (updater: typeof mockCaptionUpdater) => void
  }) => {
    mockSubtitle(p)
    return mockCreateElement(
      MockView,
      null,
      mockCreateElement(MockPressable, {
        testID: 'video-alt',
        onPress: () => p.saveAltText('alt'),
      }),
      mockCreateElement(MockPressable, {
        testID: 'captions',
        onPress: () => p.setCaptions(mockCaptionUpdater),
      }),
    )
  },
}))
jest.mock('#/view/com/composer/threadgate/ThreadgateBtn', () => ({
  ThreadgateBtn: (p: {
    onChangePostgate: (v: typeof mockNextPostgate) => void
    onChangeThreadgateAllowUISettings: (v: typeof mockNextSettings) => void
  }) => {
    mockThreadgate(p)
    return mockCreateElement(
      MockView,
      null,
      mockCreateElement(MockPressable, {
        testID: 'postgate',
        onPress: () => p.onChangePostgate(mockNextPostgate),
      }),
      mockCreateElement(MockPressable, {
        testID: 'threadgate',
        onPress: () => p.onChangeThreadgateAllowUISettings(mockNextSettings),
      }),
    )
  },
}))
jest.mock('#/view/com/composer/labels/LabelsBtn', () => ({
  LabelsBtn: (p: {onChange: (labels: string[]) => void}) => {
    mockLabels(p)
    return mockCreateElement(MockPressable, {
      testID: 'labels',
      onPress: () => p.onChange(['nudity']),
    })
  },
}))
const empty: EmbedDraft = {quote: undefined, media: undefined, link: undefined}
const link = {type: 'link' as const, uri: 'https://example.com' as UriString}
const quote = {
  type: 'link' as const,
  uri: 'at://did:plc:abc/app.bsky.feed.post/3abc' as UriString,
}
const image: ComposerImage = {
  alt: 'photo',
  source: {
    id: '1',
    path: 'file://photo.jpg',
    width: 10,
    height: 20,
    mime: 'image/jpeg',
  },
}
const fmt = {
  url: 'https://example.com/gif',
  dims: [20, 20] as [number, number],
  duration: 1,
  size: 20,
}
const gif: Gif = {
  created: 1,
  hasaudio: false,
  id: 'gif1',
  media_formats: {gif: fmt, tinygif: fmt, preview: fmt},
  tags: [],
  title: '',
  content_description: '',
  itemurl: 'https://example.com/gif',
  hascaption: false,
  flags: '',
  url: fmt.url,
}
const telemetry: VideoTelemetry = {
  uploadId: 'video-test',
  engine: 'test',
  picked: jest.fn(),
  compressStarted: jest.fn(),
  probed: jest.fn(),
  compressSkipped: jest.fn(),
  compressCompleted: jest.fn(),
  compressFailed: jest.fn(),
  uploadStarted: jest.fn(),
  uploadCompleted: jest.fn(),
  uploadFailed: jest.fn(),
  processingStarted: jest.fn(),
  processingCompleted: jest.fn(),
  processingFailed: jest.fn(),
  published: jest.fn(),
}
const makeVideo = () => {
  const controller = new AbortController(),
    signal = controller.signal
  const base = createVideoState(
    {uri: 'file://input.mp4', width: 10, height: 20, type: 'video'},
    controller,
    telemetry,
  )
  const compressing = videoReducer(base, {
    type: 'update_progress',
    progress: 0.5,
    signal,
  })
  const uploading = videoReducer(compressing, {
    type: 'compressing_to_uploading',
    video: {uri: 'file://compressed.mp4', mimeType: 'video/mp4', size: 50},
    compressionSkipped: false,
    signal,
  })
  return {compressing, uploading, controller}
}
const props = (embed: EmbedDraft) => ({
  embed,
  dispatch: jest.fn(),
  clearVideo: jest.fn(),
  canRemoveQuote: true,
  isActivePost: true,
})
beforeEach(() => {
  mockWeb = false
  jest.clearAllMocks()
})

test.each(['images', 'gallery'] as const)(
  'media %s forwards the exact gallery and dispatch references, hides external link',
  async type => {
    const images = [image]
    const p = props({...empty, media: {type, images}, link})
    const tree = await renderAsync(<ComposerEmbeds {...p} />)
    expect(tree.getByTestId('gallery')).toBeTruthy()
    expect(tree.queryByTestId('remove-link')).toBeNull()
    expect(mockGallery).toHaveBeenCalledWith(
      expect.objectContaining({images, dispatch: p.dispatch}),
    )
  },
)
test('GIF remove and alt actions retain exact payload and quote independently', async () => {
  const p = props({
    ...empty,
    media: {type: 'gif', gif, alt: 'old alt'},
    quote,
    link,
  })
  const tree = await renderAsync(<ComposerEmbeds {...p} />)
  expect(tree.queryByTestId('remove-link')).toBeNull()
  expect(mockGif).toHaveBeenCalledWith(expect.objectContaining({gif}))
  expect(mockGifAlt).toHaveBeenCalledWith(
    expect.objectContaining({gif, altText: 'old alt'}),
  )
  expect(mockQuote).toHaveBeenCalledWith({uri: quote.uri, linkDisabled: true})
  fireEvent.press(tree.getByTestId('remove-gif'))
  fireEvent.press(tree.getByTestId('gif-alt'))
  fireEvent.press(tree.getByTestId('remove-quote'))
  expect(p.dispatch.mock.calls).toEqual([
    [{type: 'embed_remove_gif'}],
    [{type: 'embed_update_gif', alt: 'new alt'}],
    [{type: 'embed_remove_quote'}],
  ])
})
test.each([false, true])(
  'link and quote are independent; poll style branch=%s',
  async hasPoll => {
    const p = {
      ...props({...empty, link, quote}),
      canRemoveQuote: false,
      hasPoll,
    }
    const tree = await renderAsync(<ComposerEmbeds {...p} />)
    expect(tree.queryByTestId('remove-quote')).toBeNull()
    expect(mockLink).toHaveBeenCalledWith(
      expect.objectContaining({
        uri: link.uri,
        hasQuote: true,
        style: hasPoll ? {atom: 'mb_0'} : false,
      }),
    )
    fireEvent.press(tree.getByTestId('remove-link'))
    expect(p.dispatch).toHaveBeenCalledWith({type: 'embed_remove_link'})
  },
)
test.each([false, true])(
  'video phases forward raw state, progress, signal and callbacks (web=%s)',
  async web => {
    mockWeb = web
    const {compressing, uploading, controller} = makeVideo()
    const p = props({...empty, media: {type: 'video', video: compressing}})
    const tree = await renderAsync(<ComposerEmbeds {...p} />)
    expect(tree.getByTestId('transcode')).toBeTruthy()
    expect(tree.queryByTestId('preview')).toBeNull()
    expect(mockProcessing).toHaveBeenCalledWith(
      expect.objectContaining({
        asset: compressing.asset,
        progress: 0.5,
        clear: p.clearVideo,
      }),
    )
    expect(mockLayout).toHaveBeenCalledWith(
      expect.objectContaining({skipExiting: true}),
    )
    expect(mockAnimated).toHaveBeenCalledWith(
      expect.objectContaining({
        entering: web ? undefined : mockZoomIn,
        exiting: web ? undefined : mockZoomOut,
      }),
    )
    fireEvent.press(tree.getByTestId('transcode'))
    expect(p.clearVideo).toHaveBeenCalledTimes(1)
    fireEvent.press(tree.getByTestId('video-alt'))
    fireEvent.press(tree.getByTestId('captions'))
    expect(p.dispatch.mock.calls).toEqual([
      [
        {
          type: 'embed_update_video',
          videoAction: {
            type: 'update_alt_text',
            altText: 'alt',
            signal: controller.signal,
          },
        },
      ],
      [
        {
          type: 'embed_update_video',
          videoAction: {
            type: 'update_captions',
            updater: mockCaptionUpdater,
            signal: controller.signal,
          },
        },
      ],
    ])
    expect(mockSubtitle).toHaveBeenCalledWith(
      expect.objectContaining({captions: compressing.captions}),
    )
    const next = await renderAsync(
      <ComposerEmbeds
        {...p}
        embed={{...empty, media: {type: 'video', video: uploading}}}
        isActivePost={false}
      />,
    )
    expect(next.getByTestId('preview')).toBeTruthy()
    expect(mockPreview).toHaveBeenCalledWith(
      expect.objectContaining({
        asset: uploading.asset,
        video: uploading.video,
        isActivePost: false,
        clear: p.clearVideo,
      }),
    )
  },
)
const makePost = (embed: EmbedDraft): PostDraft => ({
  id: 'post1',
  richtext: new RichText({text: 'hello'}),
  labels: [],
  embed,
  shortenedGraphemeLength: 5,
})
const makeThread = (post: PostDraft): ThreadDraft => ({
  posts: [post],
  postgate: createPostgateRecord({post: '', embeddingRules: []}),
  threadgate: [{type: 'everybody'}],
})
test('reply pills absent without media/link; labels visible for reply with media', async () => {
  const post = makePost(empty)
  const dispatch = jest.fn((_action: ComposerAction) => {})
  const absent = await renderAsync(
    <ComposerPills
      isReply
      thread={makeThread(post)}
      post={post}
      dispatch={dispatch}
      bottomBarAnimatedStyle={{opacity: 1}}
    />,
  )
  expect(absent.toJSON()).toBeNull()
  const withMedia = makePost({
    ...empty,
    media: {type: 'images', images: [image]},
  })
  const tree = await renderAsync(
    <ComposerPills
      isReply
      thread={makeThread(withMedia)}
      post={withMedia}
      dispatch={dispatch}
      bottomBarAnimatedStyle={{opacity: 1}}
    />,
  )
  expect(tree.getByTestId('labels')).toBeTruthy()
  expect(tree.queryByTestId('postgate')).toBeNull()
  fireEvent.press(tree.getByTestId('labels'))
  expect(dispatch).toHaveBeenCalledWith({
    type: 'update_post',
    postId: withMedia.id,
    postAction: {type: 'update_labels', labels: ['nudity']},
  })
})
test('nonreply threadgate carries raw postgate/settings, poll metadata and exact actions', async () => {
  const post = makePost({...empty, link})
  const first = {...makePost(empty), poll: createPollDraft()}
  const thread = {...makeThread(post), posts: [first, post]}
  const dispatch = jest.fn((_action: ComposerAction) => {})
  const style = {opacity: 0.5}
  const tree = await renderAsync(
    <ComposerPills
      isReply={false}
      thread={thread}
      post={post}
      dispatch={dispatch}
      bottomBarAnimatedStyle={style}
    />,
  )
  expect(mockThreadgate).toHaveBeenCalledWith(
    expect.objectContaining({
      postgate: thread.postgate,
      threadgateAllowUISettings: thread.threadgate,
      hasPoll: true,
      style,
    }),
  )
  fireEvent.press(tree.getByTestId('postgate'))
  fireEvent.press(tree.getByTestId('threadgate'))
  fireEvent.press(tree.getByTestId('labels'))
  expect(dispatch.mock.calls).toEqual([
    [{type: 'update_postgate', postgate: mockNextPostgate}],
    [{type: 'update_threadgate', threadgate: mockNextSettings}],
    [
      {
        type: 'update_post',
        postId: post.id,
        postAction: {type: 'update_labels', labels: ['nudity']},
      },
    ],
  ])
})

test('early video failure with no compressed video retains subtitle controls without rendering a preview', async () => {
  const {compressing, controller} = makeVideo()
  const earlyError = videoReducer(compressing, {
    type: 'to_error',
    error: 'Compression failed',
    signal: controller.signal,
  })
  expect(earlyError.video).toBeNull()
  const p = props({...empty, media: {type: 'video', video: earlyError}})
  const tree = await renderAsync(<ComposerEmbeds {...p} />)
  expect(tree.queryByTestId('transcode')).toBeNull()
  expect(tree.queryByTestId('preview')).toBeNull()
  expect(tree.getByTestId('video-alt')).toBeTruthy()
  fireEvent.press(tree.getByTestId('video-alt'))
  expect(p.dispatch).toHaveBeenCalledWith({
    type: 'embed_update_video',
    videoAction: {
      type: 'update_alt_text',
      altText: 'alt',
      signal: controller.signal,
    },
  })
})
