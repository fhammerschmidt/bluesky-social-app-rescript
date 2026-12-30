import {type AnimatedRef} from 'react-native-reanimated'
import {act, render, screen} from '@testing-library/react-native'

import {type Lightbox} from '#/components/Lightbox/lightboxState'
import {type Dimensions} from '#/components/Lightbox/types'
import {type app} from '#/lexicons'
import {type EmbedType} from '#/types/bsky/post'
import {ImageEmbed} from './ImageEmbed'
import {PostEmbedViewContext} from './PostEmbedTypes'

let mockAndroid = false
let mockExpanded = false
const mockEnabled = jest.fn((_feature: string) => mockExpanded)
const mockMetric = jest.fn<void, [string, Record<string, unknown>]>()
const mockOpen = jest.fn<void, [Omit<Lightbox, 'id'>]>()
const mockPrefetch = jest.fn((_uris: string[], _policy: string) =>
  Promise.resolve(true),
)

jest.mock('#/env', () => ({
  get IS_ANDROID() {
    return mockAndroid
  },
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({
    metric: mockMetric,
    features: {enabled: mockEnabled, PostGalleryEmbedEnable: 'post-gallery'},
  }),
}))
jest.mock('#/components/Lightbox/lightboxState', () => ({
  useLightboxControls: () => ({openLightbox: mockOpen}),
}))
jest.mock('#/alf', () => ({
  atoms: {mt_sm: {marginTop: 8}},
  tokens: {borderRadius: {md: 8}},
}))
jest.mock('expo-image', () => ({Image: {prefetch: mockPrefetch}}))
jest.mock('#/components/images/AutoSizedImage', () => {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const component = (props: Record<string, unknown>) =>
    createElement('AutoSizedImage', props)
  return {AutoSizedImage: component, make: component}
})
jest.mock('#/components/images/ImageLayoutGrid', () => {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const component = (props: Record<string, unknown>) =>
    createElement('ImageLayoutGrid', props)
  return {ImageLayoutGrid: component, make: component}
})
jest.mock('#/components/images/Gallery/ImageGallery', () => {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const component = (props: Record<string, unknown>) =>
    createElement('Gallery', props)
  return {Gallery: component, make: component}
})
jest.mock('#/components/Post/Embed/ImageContextMenu', () => {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const component = ({
    children,
    ...props
  }: {children: React.ReactNode} & Record<string, unknown>) =>
    createElement('ImageContextMenu', props, children)
  return {ImageContextMenu: component, make: component}
})

beforeEach(() => {
  mockAndroid = false
  mockExpanded = false
  jest.clearAllMocks()
})
afterEach(() => jest.useRealTimers())

const image = (index: number): app.bsky.embed.images.ViewImage => ({
  thumb: `https://example.test/thumb/${index}`,
  fullsize: `https://example.test/full/${index}`,
  alt: 'alt ' + index,
  aspectRatio: {width: 20, height: 10},
})
const images = (count: number): EmbedType<'images'> => ({
  type: 'images',
  view: {
    $type: 'app.bsky.embed.images#view',
    images: Array.from({length: count}, (_, i) => image(i)),
  },
})
const gallery = (count: number): EmbedType<'gallery'> => ({
  type: 'gallery',
  view: {
    $type: 'app.bsky.embed.gallery#view',
    items: [
      ...Array.from({length: count}, (_, i) => ({
        $type: 'app.bsky.embed.gallery#viewImage' as const,
        thumbnail: image(i).thumb,
        fullsize: image(i).fullsize,
        alt: image(i).alt,
        aspectRatio: image(i).aspectRatio!,
      })),
      // A future/foreign item is deliberately not a recognized typed image.
      {
        $type: 'app.bsky.embed.gallery#viewVideo',
        cid: 'bafyvideo',
        playlist: 'https://example.test/playlist',
      } as unknown as EmbedType<'gallery'>['view']['items'][number],
    ],
  },
})
const post: app.bsky.feed.defs.PostView = {
  uri: 'at://did:plc:abc/app.bsky.feed.post/1',
  cid: 'bafypost',
  author: {did: 'did:plc:abc', handle: 'alice.test'},
  record: {},
  indexedAt: '2024-01-01T00:00:00Z',
}

type PressProps = {
  images: app.bsky.embed.images.ViewImage[]
  onPress: (
    index: number,
    refs: AnimatedRef[],
    dims: (Dimensions | null)[],
    onIndexChange?: (index: number) => void,
  ) => void
  onPressIn: (index: number) => void
}
const get = (name: string) => screen.UNSAFE_getByType(name as never)
const press = (name: string) => get(name).props as PressProps
const ref = (flag: number) => ({flag}) as unknown as AnimatedRef

test.each([
  [2, false, 'ImageLayoutGrid'],
  [5, false, 'ImageLayoutGrid'],
  [2, true, 'Gallery'],
  [5, true, 'Gallery'],
] as const)(
  'images count %i, feature %s chooses %s',
  (count, expanded, target) => {
    mockExpanded = expanded
    const embed = images(count)
    render(<ImageEmbed embed={embed} />)
    expect(press(target).images).toBe(embed.view.images)
    expect(mockEnabled).toHaveBeenCalledWith('post-gallery')
  },
)
test.each([
  [0, undefined],
  [1, 'AutoSizedImage'],
  [2, 'ImageLayoutGrid'],
  [4, 'ImageLayoutGrid'],
  [5, 'Gallery'],
] as const)(
  'gallery filters only image items and chooses layout at %i',
  (count, target) => {
    mockExpanded = true
    render(<ImageEmbed embed={gallery(count)} />)
    expect(mockEnabled).not.toHaveBeenCalled()
    if (target === undefined) {
      expect(screen.toJSON()).toBeNull()
    } else if (target === 'AutoSizedImage') {
      expect(get(target).props.image).toEqual(image(0))
    } else {
      expect(press(target).images).toEqual(
        Array.from({length: count}, (_, i) => image(i)),
      )
    }
  },
)

test('single photo peek waits for the captured ref and shares original dimensions', () => {
  const embed = images(1)
  render(
    <ImageEmbed
      embed={embed}
      post={post}
      feedDescriptor="home"
      viewContext={PostEmbedViewContext.ThreadHighlighted}
    />,
  )
  const menu = get('ImageContextMenu').props as {
    onPreviewPress: () => void
    aspectRatio: number
  }
  expect(menu.aspectRatio).toBe(2)
  expect(Object.hasOwn(menu, 'style')).toBe(false)
  const child = get('AutoSizedImage').props as {
    crop: string
    onContainerRef: (ref: AnimatedRef) => void
    onDimsChange: (dims: Dimensions) => void
    onPress: (ref: AnimatedRef, dims: Dimensions | null) => void
  }
  expect(child.crop).toBe('none')
  act(() => menu.onPreviewPress())
  expect(mockOpen).not.toHaveBeenCalled()
  const captured = ref(1),
    dims = {width: 21, height: 11}
  act(() => {
    child.onContainerRef(captured)
    child.onDimsChange(dims)
    menu.onPreviewPress()
    child.onPress(captured, dims)
  })
  expect(mockOpen).toHaveBeenCalledTimes(2)
  const opened = mockOpen.mock.calls[0][0]
  expect(opened.images[0].thumbRef).toBe(captured)
  expect(opened.images[0].thumbDimensions).toBe(dims)
  expect(opened.images[0].dimensions).toBe(embed.view.images[0].aspectRatio)
  expect(opened.metricsContext).toEqual({
    layout: 'single',
    postUri: post.uri,
    postAuthorDid: post.author.did,
    feedDescriptor: 'home',
  })
  expect(mockMetric).toHaveBeenLastCalledWith('post:photoEmbed:open', {
    layout: 'single',
    fromImage: 1,
    totalImages: 1,
    postUri: post.uri,
    postAuthorDid: post.author.did,
    feedDescriptor: 'home',
  })
  expect(mockOpen.mock.calls[1][0]).toEqual(opened)
})

test('carousel selection-only mapping, callback identity, and sparse full mapping', () => {
  mockExpanded = true
  render(<ImageEmbed embed={images(3)} post={post} />)
  const child = press('Gallery'),
    selected = ref(9),
    dims = {width: 1, height: 2},
    onIndexChange = jest.fn<void, [number]>()
  act(() => child.onPress(2, [selected], [dims], onIndexChange))
  const opened = mockOpen.mock.calls[0][0]
  expect(opened.images.map(i => i.thumbRef)).toEqual([null, null, selected])
  expect(opened.images.map(i => i.thumbDimensions)).toEqual([null, null, dims])
  expect(opened.onIndexChange).toBe(onIndexChange)
  expect(Object.keys(opened.images[2])).toEqual([
    'uri',
    'thumbUri',
    'alt',
    'dimensions',
    'thumbRect',
    'thumbRef',
    'thumbDimensions',
    'thumbBorderRadius',
    'type',
  ])
  expect(mockMetric).toHaveBeenCalledWith('post:photoEmbed:open', {
    layout: 'carousel',
    fromImage: 3,
    totalImages: 3,
    postUri: post.uri,
    postAuthorDid: post.author.did,
    feedDescriptor: undefined,
  })
  const refs = new Array<AnimatedRef>(3),
    fetched = new Array<Dimensions | null>(3)
  refs[1] = selected
  fetched[1] = dims
  act(() => child.onPress(1, refs, fetched))
  expect(mockOpen.mock.calls[1][0].images.map(i => i.thumbRef)).toEqual([
    null,
    selected,
    null,
  ])
  expect(mockOpen.mock.calls[1][0].images.map(i => i.thumbDimensions)).toEqual([
    null,
    dims,
    null,
  ])
})

test.each([false, true])(
  'prefetch runs later and is skipped on Android = %s',
  android => {
    mockAndroid = android
    jest.useFakeTimers()
    const embed = images(2)
    render(<ImageEmbed embed={embed} />)
    act(() => press('ImageLayoutGrid').onPressIn(1))
    expect(mockPrefetch).not.toHaveBeenCalled()
    act(() => jest.runOnlyPendingTimers())
    if (android) expect(mockPrefetch).not.toHaveBeenCalled()
    else
      expect(mockPrefetch).toHaveBeenCalledWith(
        embed.view.images.map(i => i.fullsize),
        'memory',
      )
    act(() => press('ImageLayoutGrid').onPress(0, [], []))
    expect(mockMetric).not.toHaveBeenCalled()
    expect(mockOpen.mock.calls[0][0].metricsContext).toBeUndefined()
  },
)
