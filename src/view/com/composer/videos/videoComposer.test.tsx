import {
  createContext,
  createElement as mockCreateElement,
  type PropsWithChildren,
  useContext as mockUseContext,
} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {type ImagePickerAsset} from 'expo-image-picker'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {type QueryClient} from '@tanstack/react-query'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {type CompressedVideo} from '#/lib/media/video/types'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {isAnimatedGif} from './isAnimatedGif'
import {VideoPreview} from './VideoPreview'
import {VideoPreview as WebVideoPreview} from './VideoPreview.web'
import {
  clearThumbnailCache,
  RQKEY,
  VideoTranscodeBackdrop,
} from './VideoTranscodeBackdrop'
import {
  clearThumbnailCache as clearWebThumbnailCache,
  VideoTranscodeBackdrop as WebBackdrop,
} from './VideoTranscodeBackdrop.web'
import {VideoTranscodeProgress} from './VideoTranscodeProgress'

// The React Native test renderer can inspect web host elements; its TS type omits them.
const videoTag = 'video' as unknown as React.ComponentType<unknown>
const imageTag = 'img' as unknown as React.ComponentType<unknown>
const asset: ImagePickerAsset = {uri: 'file:///asset', width: 100, height: 300}
const video: CompressedVideo = {
  uri: 'file:///video',
  mimeType: 'video/mp4',
  size: 100,
}
const mockClear = jest.fn()
const mockConstrained = jest.fn(
  (_props: {aspectRatio: number; minMobileAspectRatio: number}) => {},
)
const mockVideo = jest.fn(
  (_props: {
    url: string
    autoplay: boolean
    beginMuted: boolean
    forceTakeover: boolean
  }) => {},
)
const mockImage = jest.fn(
  (_props: {
    source: unknown
    autoplay?: boolean
    contentFit: string
    cachePolicy: string
    blurRadius?: number
  }) => {},
)
const mockPie = jest.fn(
  (_props: {
    size: number
    borderWidth: number
    borderColor: string
    color: string
    progress: number
  }) => {},
)
const mockLog = jest.fn()
const mockDelete = jest.fn((_uri: string) => {})
const mockThumbnail = jest.fn((_uri: string) =>
  Promise.resolve({uri: 'file:///thumbnail', extra: true}),
)
const mockData = createContext<{uri: string} | undefined>(undefined)
const mockAutoplayDisabled = createContext(false)
const mockQuery = jest.fn(
  (_options: {
    queryKey: string[]
    queryFn: (context: {signal: {aborted: boolean}}) => Promise<{uri: string}>
  }) => {},
)
const mockFadeIn = {kind: 'fade'}
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, p) => ({[String(p)]: true})}),
  useTheme: () => ({
    atoms: {text: {color: 'black'}, bg_contrast_50: {backgroundColor: 'gray'}},
  }),
  flattenToCSS: (styles: object[]) => Object.assign({}, ...styles),
}))
jest.mock('#/state/preferences/PreferenceProviders', () => ({
  useAutoplayDisabled: () => mockUseContext(mockAutoplayDisabled),
}))
jest.mock('#/components/images/AutoSizedImage', () => ({
  ConstrainedImage: ({
    children,
    ...props
  }: PropsWithChildren<{
    aspectRatio: number
    minMobileAspectRatio: number
  }>) => {
    mockConstrained(props)
    return mockCreateElement(MockView, null, children)
  },
}))
jest.mock('#/view/com/composer/ExternalEmbedRemoveBtn', () => ({
  ExternalEmbedRemoveBtn: ({onRemove}: {onRemove: () => void}) =>
    mockCreateElement(MockPressable, {testID: 'remove', onPress: onRemove}),
}))
jest.mock('#/components/video/PlayButtonIcon', () => ({
  PlayButtonIcon: () => mockCreateElement(MockView, {testID: 'play'}),
}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('@bsky.app/video', () => ({
  BlueskyVideoView: (props: Parameters<typeof mockVideo>[0]) => {
    mockVideo(props)
    return mockCreateElement(MockView, {testID: 'native-video'})
  },
}))
jest.mock('expo-image', () => ({
  Image: (props: Parameters<typeof mockImage>[0]) => {
    mockImage(props)
    return mockCreateElement(MockView, {testID: 'image'})
  },
}))
jest.mock('react-native-progress', () => ({
  Pie: (props: Parameters<typeof mockPie>[0]) => {
    mockPie(props)
    return mockCreateElement(MockView, {testID: 'pie'})
  },
}))
jest.mock('react-native-reanimated', () => ({
  __esModule: true,
  default: {View: MockView},
  get FadeIn() {
    return mockFadeIn
  },
}))
jest.mock('#/logger', () => ({
  logger: {error: (...args: unknown[]) => mockLog(...args)},
}))
jest.mock('expo-file-system', () => ({
  File: class {
    constructor(private mockUri: string) {}
    delete() {
      mockDelete(this.mockUri)
    }
  },
}))
jest.mock('expo-video-thumbnails', () => ({
  getThumbnailAsync: (uri: string) => mockThumbnail(uri),
}))
jest.mock('@tanstack/react-query', () => ({
  useQuery: (options: Parameters<typeof mockQuery>[0]) => {
    mockQuery(options)
    return {data: mockUseContext(mockData)}
  },
}))

const i18n = setupI18n({locale: 'en', messages: {en, de}})
function wrap(
  children: React.ReactNode,
  disabled = false,
  thumbnail?: {uri: string},
) {
  return (
    <I18nProvider i18n={i18n}>
      <mockAutoplayDisabled.Provider value={disabled}>
        <mockData.Provider value={thumbnail}>{children}</mockData.Provider>
      </mockAutoplayDisabled.Provider>
    </I18nProvider>
  )
}
beforeEach(() => {
  jest.clearAllMocks()
  i18n.activate('en')
})

it('keeps native active-post gating, GIF/video selection, ratios and remove identity', async () => {
  const r = await renderAsync(
    wrap(
      <VideoPreview
        asset={asset}
        video={video}
        clear={mockClear}
        isActivePost={false}
      />,
    ),
  )
  expect(r.queryByTestId('native-video')).toBeNull()
  expect(mockConstrained).toHaveBeenLastCalledWith({
    aspectRatio: 0.5,
    minMobileAspectRatio: 14 / 9,
  })
  expect(mockQuery.mock.lastCall?.[0].queryKey).toEqual([
    'video-thumbnail',
    asset.uri,
  ])
  await r.rerenderAsync(
    wrap(
      <VideoPreview
        asset={{...asset, width: 100, height: 50}}
        video={video}
        clear={mockClear}
        isActivePost
      />,
      true,
    ),
  )
  expect(mockConstrained).toHaveBeenLastCalledWith({
    aspectRatio: 2,
    minMobileAspectRatio: 14 / 9,
  })
  expect(mockVideo.mock.lastCall?.[0]).toMatchObject({
    url: video.uri,
    autoplay: false,
    beginMuted: true,
    forceTakeover: true,
  })
  expect(r.queryByTestId('play')).not.toBeNull()
  await r.rerenderAsync(
    wrap(
      <VideoPreview
        asset={{...asset, width: 0}}
        video={{...video, mimeType: 'image/gif'}}
        clear={mockClear}
        isActivePost
      />,
    ),
  )
  expect(mockConstrained).toHaveBeenLastCalledWith({
    aspectRatio: 1,
    minMobileAspectRatio: 14 / 9,
  })
  expect(r.queryByTestId('native-video')).toBeNull()
  expect(r.queryByTestId('play')).toBeNull()
  expect(mockImage.mock.lastCall?.[0]).toMatchObject({
    source: {uri: video.uri},
    autoplay: true,
    cachePolicy: 'none',
    contentFit: 'contain',
  })
  fireEvent.press(r.getByTestId('remove'))
  expect(mockClear).toHaveBeenCalledTimes(1)
})

it('keeps web media errors non-destructive, persistent failure state, and GIF previews distinct', async () => {
  const r = await renderAsync(
    wrap(
      <WebVideoPreview
        asset={asset}
        video={video}
        isActivePost={false}
        clear={mockClear}
      />,
      true,
    ),
  )
  const rendered = r.UNSAFE_getByType(videoTag)
  expect(rendered.props).toMatchObject({
    src: video.uri,
    autoPlay: false,
    muted: true,
    loop: true,
    playsInline: true,
  })
  expect(r.queryByTestId('play')).not.toBeNull()
  fireEvent(rendered, 'error', {
    currentTarget: {error: {code: 4, message: 'not supported'}},
  })
  expect(mockLog).toHaveBeenLastCalledWith('Video preview failed to render', {
    safeMessage: 'code 4: not supported',
  })
  expect(mockClear).not.toHaveBeenCalled()
  expect(r.UNSAFE_queryByType(videoTag)).toBeNull()
  expect(
    r.getByText(
      'This video can’t be previewed in your browser. It will still be uploaded.',
    ),
  ).toBeTruthy()
  await r.rerenderAsync(
    wrap(
      <WebVideoPreview
        asset={asset}
        video={{...video, uri: 'next', mimeType: 'image/gif'}}
        isActivePost
        clear={mockClear}
      />,
    ),
  )
  expect(r.UNSAFE_getByType(imageTag).props).toMatchObject({
    src: 'next',
    alt: 'GIF',
    style: {width: '100%', height: '100%', objectFit: 'contain'},
  })
  await r.rerenderAsync(
    wrap(
      <WebVideoPreview
        asset={asset}
        video={{...video, uri: 'next'}}
        isActivePost
        clear={mockClear}
      />,
    ),
  )
  expect(r.UNSAFE_queryByType(videoTag)).toBeNull()
  fireEvent.press(r.getByTestId('remove'))
  expect(mockClear).toHaveBeenCalledTimes(1)
  await r.unmountAsync()
  act(() => i18n.activate('de'))
  const fresh = await renderAsync(
    wrap(
      <WebVideoPreview
        asset={asset}
        video={video}
        isActivePost
        clear={mockClear}
      />,
    ),
  )
  fireEvent(fresh.UNSAFE_getByType(videoTag), 'error', {
    currentTarget: {error: null},
  })
  expect(mockLog).toHaveBeenLastCalledWith('Video preview failed to render', {
    safeMessage: 'unknown media error',
  })
  expect(mockClear).toHaveBeenCalledTimes(1)
  // Translation is resolved from the actual app catalog, rather than a mock.
  expect(fresh.UNSAFE_queryByType(videoTag)).toBeNull()
  expect(
    fresh.getByText(
      'Dieses Video kann in deinem Browser nicht in der Vorschau angezeigt werden. Es wird trotzdem hochgeladen.',
    ),
  ).toBeTruthy()
})

it('keeps native thumbnail cancellation/deletion and web no-op cache semantics', async () => {
  expect(RQKEY).toBe('video-thumbnail')
  const thumbnail = {uri: 'file:///initial'}
  const r = await renderAsync(
    wrap(<VideoTranscodeBackdrop uri={asset.uri} />, false, thumbnail),
  )
  expect(mockImage.mock.lastCall?.[0]).toMatchObject({
    source: thumbnail.uri,
    cachePolicy: 'none',
    blurRadius: 15,
    contentFit: 'cover',
  })
  const query = mockQuery.mock.lastCall?.[0]
  if (!query) throw new Error('test query absent')
  await expect(query.queryFn({signal: {aborted: false}})).resolves.toEqual({
    uri: 'file:///thumbnail',
    extra: true,
  })
  expect(mockDelete).not.toHaveBeenCalled()
  await expect(query.queryFn({signal: {aborted: true}})).rejects.toThrow(
    'Thumbnail generation canceled',
  )
  expect(mockDelete).toHaveBeenLastCalledWith('file:///thumbnail')
  const failure = new Error('native transport')
  mockThumbnail.mockRejectedValueOnce(failure)
  await expect(query.queryFn({signal: {aborted: false}})).rejects.toBe(failure)
  const getQueriesData = jest.fn(() => [
    [['first'], {uri: 'first'}],
    [['missing'], undefined],
    [['second'], {uri: 'second'}],
  ])
  const removeQueries = jest.fn()
  const client = {getQueriesData, removeQueries} as unknown as QueryClient
  mockDelete.mockImplementationOnce(() => {
    throw failure
  })
  clearThumbnailCache(client)
  expect(getQueriesData).toHaveBeenLastCalledWith({
    queryKey: ['video-thumbnail'],
  })
  expect(mockDelete.mock.calls.slice(-2)).toEqual([['first'], ['second']])
  expect(removeQueries).toHaveBeenLastCalledWith({
    queryKey: ['video-thumbnail'],
  })
  clearWebThumbnailCache(client)
  expect(removeQueries).toHaveBeenCalledTimes(1)
  await r.rerenderAsync(
    wrap(
      <VideoTranscodeProgress
        asset={{...asset, width: NaN}}
        progress={0.8}
        clear={mockClear}
      />,
    ),
  )
  expect(mockConstrained).toHaveBeenLastCalledWith({
    aspectRatio: 1,
    minMobileAspectRatio: 14 / 9,
  })
  expect(mockPie).toHaveBeenLastCalledWith({
    size: 48,
    borderWidth: 3,
    borderColor: 'black',
    color: 'black',
    progress: 0.8,
  })
  fireEvent.press(r.getByTestId('remove'))
  expect(mockClear).toHaveBeenCalledTimes(1)
  await r.rerenderAsync(wrap(<WebBackdrop uri={asset.uri} />))
  expect(r.UNSAFE_getByType(videoTag).props).toMatchObject({
    src: asset.uri,
    muted: true,
    playsInline: true,
    style: {objectFit: 'cover', filter: 'blur(15px)', transform: 'scale(1.1)'},
  })
})

it('recognizes GIF prefixes, global/local tables, truncated and multiple frames', () => {
  const bytes = (data: number[]) => Uint8Array.from(data).buffer
  const header = [71, 73, 70, 56, 57, 97, 0, 0, 0, 0, 0, 0, 0]
  const frame = [44, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 1, 1, 0]
  expect(isAnimatedGif(bytes([71, 73, 70]))).toEqual({
    isGif: true,
    isAnimated: false,
    frames: 0,
  })
  expect(isAnimatedGif(bytes([71, 73]))).toEqual({
    isGif: false,
    isAnimated: false,
    frames: 0,
  })
  expect(isAnimatedGif(bytes(header.concat([59], frame)))).toEqual({
    isGif: true,
    isAnimated: false,
    frames: 0,
  })
  expect(isAnimatedGif(bytes(header.concat(frame, [59])))).toEqual({
    isGif: true,
    isAnimated: false,
    frames: 1,
  })
  expect(
    isAnimatedGif(bytes(header.concat(frame, [33, 249, 1, 2, 0], frame, [59]))),
  ).toEqual({isGif: true, isAnimated: true, frames: 2})
  expect(isAnimatedGif(bytes(header.concat([44])))).toEqual({
    isGif: true,
    isAnimated: false,
    frames: 1,
  })
  const global = header.slice()
  global[10] = 128
  const local = frame.slice()
  local[9] = 128
  local.splice(10, 0, 0, 0, 0, 0, 0, 0)
  expect(
    isAnimatedGif(bytes(global.concat([0, 0, 0, 0, 0, 0], local, frame, [59]))),
  ).toEqual({isGif: true, isAnimated: true, frames: 2})
})
