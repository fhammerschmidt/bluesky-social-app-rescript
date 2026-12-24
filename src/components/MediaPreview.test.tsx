import {StyleSheet, Text, View} from 'react-native'
import {act, render, screen} from '@testing-library/react-native'

import {type app} from '#/lexicons'
import {Fill} from './Fill'
import {MediaInsetBorder} from './MediaInsetBorder'
import {Embed, ImageItem, VideoItem} from './MediaPreview'
import {ImageContextMenu} from './Post/Embed/ImageContextMenu'
import {PlayButtonIcon} from './video/PlayButtonIcon'

let mockWeb = false
let mockHighDpi = false
let mockDark = false
let mockIos = true
let mockSaveHookCalls = 0
const mockSave = jest.fn<Promise<void>, [string]>()
const mockShare = jest.fn<Promise<void>, [{uri: string}]>()
const mockThemeAtoms = {
  bg_contrast_25: {backgroundColor: 'gray'},
  border_contrast_low: {borderColor: 'low'},
  border_contrast_high: {borderColor: 'high'},
}
const mockAtoms = {
  absolute: {position: 'absolute'},
  inset_0: {top: 0, right: 0, bottom: 0, left: 0},
  rounded_md: {borderRadius: 8},
  rounded_xs: {borderRadius: 3},
  rounded_full: {borderRadius: 999},
  flex_1: {flex: 1},
  flex_grow: {flexGrow: 1},
  relative: {position: 'relative'},
  aspect_square: {aspectRatio: 1},
  flex_row: {flexDirection: 'row'},
  gap_xs: {gap: 4},
  justify_center: {justifyContent: 'center'},
  align_center: {alignItems: 'center'},
  pointer_events_none: {pointerEvents: 'none'},
  overflow_hidden: {overflow: 'hidden'},
}

jest.mock('#/env', () => ({
  get IS_IOS() {
    return mockIos
  },
  get IS_HIGH_DPI() {
    return mockHighDpi
  },
}))
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  tokens: {borderRadius: {xs: 3}},
  useTheme: () => ({
    name: mockDark ? 'dark' : 'light',
    palette: {contrast_25: '#fff', contrast_975: '#111'},
    atoms: mockThemeAtoms,
  }),
  platform: (options: {native: number; web: number}) =>
    mockWeb ? options.web : options.native,
}))
jest.mock('@lingui/react', () => ({
  useLingui: () => ({_: (descriptor: {message: string}) => descriptor.message}),
  Trans: ({message}: {message: string}) => message,
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('expo-image', () => {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  return {
    Image: (props: Record<string, unknown>) => createElement('Image', props),
  }
})
jest.mock('#/lib/media/saveImage', () => ({
  useSaveImageToMediaLibrary: () => {
    mockSaveHookCalls++
    return mockSave
  },
}))
jest.mock('#/lib/media/manip', () => ({
  shareImageModal: (options: {uri: string}) => mockShare(options),
}))
jest.mock('@bsky.app/peek-menu/build/ExpoContextMenuNativeView', () => {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  return {
    __esModule: true,
    default: ({
      children,
      ...props
    }: {children: React.ReactNode} & Record<string, unknown>) =>
      createElement('PeekNative', props, children),
  }
})
jest.mock('#/components/icons/SvgIconDownload', () => ({
  Download_Stroke2_Corner0_Rounded: Object.assign(() => null, {
    svgPaths: ['download'],
    svgViewBox: '0 0 24 24',
    svgStrokeWidth: 2,
  }),
}))
jest.mock('#/components/icons/SvgIconArrowShareRight', () => ({
  ArrowShareRight_Stroke2_Corner2_Rounded: Object.assign(() => null, {
    svgPaths: ['share'],
    svgViewBox: '0 0 24 24',
    svgStrokeWidth: 2,
  }),
}))
jest.mock('#/components/icons/SvgIconPlay', () => {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  return {
    Play_Filled_Corner0_Rounded: (props: Record<string, unknown>) =>
      createElement('PlayIcon', props),
  }
})

beforeEach(() => {
  mockWeb = mockDark = mockHighDpi = false
  mockIos = true
  mockSaveHookCalls = 0
  mockSave.mockReset().mockResolvedValue(undefined)
  mockShare.mockReset().mockResolvedValue(undefined)
})
const asEmbed = (value: unknown) =>
  value as app.bsky.feed.defs.PostView['embed']

const image = (n: number) => ({
  $type: 'app.bsky.embed.images#viewImage',
  thumb: 'thumb-' + n,
  fullsize: 'full-' + n,
  alt: 'alt-' + n,
  aspectRatio: {width: 4, height: 2},
})
const images = (...items: ReturnType<typeof image>[]) =>
  asEmbed({$type: 'app.bsky.embed.images#view', images: items})
const galleryImage = (n: number) => ({
  $type: 'app.bsky.embed.gallery#viewImage',
  thumbnail: 'thumb-' + n,
  fullsize: 'full-' + n,
  alt: 'alt-' + n,
  aspectRatio: {width: 0, height: 2},
})

const imageProps = () =>
  screen.UNSAFE_queryAllByType('Image' as never).map(element => element.props)

test('Fill preserves style array and child, inset border uses native/web light/dark policy', () => {
  const style = {margin: 9}
  const tree = render(
    <Fill style={style}>
      <Text>child</Text>
    </Fill>,
  )
  expect(screen.UNSAFE_getByType(View).props.style).toEqual([
    mockAtoms.absolute,
    mockAtoms.inset_0,
    style,
  ])
  expect(screen.getByText('child')).toBeTruthy()
  tree.unmount()
  render(<MediaInsetBorder style={style} />)
  const borderStyle = () =>
    screen.UNSAFE_getByType(View).props.style as [unknown, unknown, unknown[]]
  expect(borderStyle()).toEqual([
    mockAtoms.absolute,
    mockAtoms.inset_0,
    [
      mockAtoms.rounded_md,
      {borderWidth: StyleSheet.hairlineWidth},
      [mockThemeAtoms.border_contrast_low, {opacity: 0.6}],
      mockAtoms.pointer_events_none,
      mockAtoms.overflow_hidden,
      style,
    ],
  ])
})

test('high-DPI dark web border and opaque override', () => {
  mockWeb = mockDark = mockHighDpi = true
  const tree = render(<MediaInsetBorder />)
  const borderStyle = () =>
    screen.UNSAFE_getByType(View).props.style as [unknown, unknown, unknown[]]
  expect(borderStyle()[2]).toEqual([
    mockAtoms.rounded_md,
    {borderWidth: 0.5},
    [mockThemeAtoms.border_contrast_high, {opacity: 0.6}],
    mockAtoms.pointer_events_none,
    mockAtoms.overflow_hidden,
    undefined,
  ])
  tree.rerender(<MediaInsetBorder opaque />)
  expect(borderStyle()[2][2]).toEqual([mockThemeAtoms.border_contrast_low])
})

test('PlayButtonIcon preserves default geometry and theme contrast', () => {
  const tree = render(<PlayButtonIcon />)
  expect((screen.UNSAFE_getByType(View).props.style as unknown[])[1]).toEqual({
    backgroundColor: '#fff',
    shadowColor: 'black',
    shadowRadius: 32,
    shadowOpacity: 0.5,
    elevation: 24,
    width: 32 + 32 / 1.5,
    height: 32 + 32 / 1.5,
    opacity: 0.7,
  })
  expect(screen.UNSAFE_getByType('PlayIcon' as never).props).toEqual({
    width: 32,
    fill: '#111',
    style: mockAtoms.absolute,
  })
  tree.unmount()
  mockDark = true
  render(<PlayButtonIcon size={24} />)
  expect(
    (
      screen.UNSAFE_getByType(View).props.style as [
        unknown,
        {backgroundColor: string},
      ]
    )[1].backgroundColor,
  ).toBe('#111')
  expect(screen.UNSAFE_getByType('PlayIcon' as never).props.fill).toBe('#fff')
})

test('non-thumbnail fallback accessibility and full image props', () => {
  const tree = render(
    <ImageItem alt="missing">
      <Text>placeholder</Text>
    </ImageItem>,
  )
  expect(imageProps()).toHaveLength(0)
  expect(screen.UNSAFE_getByType(View).props).toMatchObject({
    accessibilityLabel: 'missing',
    accessibilityHint: '',
    style: [
      {backgroundColor: 'black'},
      mockAtoms.flex_1,
      mockAtoms.aspect_square,
      {maxWidth: 100},
      mockAtoms.rounded_xs,
    ],
  })
  expect(screen.getByText('placeholder')).toBeTruthy()
  tree.rerender(<ImageItem thumbnail="thumb" alt="image" maxWidth={72} />)
  expect(imageProps()).toEqual([
    {
      source: {uri: 'thumb'},
      alt: 'image',
      style: [
        mockAtoms.flex_1,
        mockAtoms.rounded_xs,
        mockThemeAtoms.bg_contrast_25,
      ],
      contentFit: 'cover',
      accessible: true,
      accessibilityIgnoresInvertColors: true,
      useAppleWebpCodec: true,
    },
  ])
})

test('images use the sparse native map and stable-input memoized rendering', () => {
  const raw = images(image(1), image(2))
  const tree = render(<Embed embed={raw} />)
  expect(imageProps().map(props => props.source)).toEqual([
    {uri: 'thumb-1'},
    {uri: 'thumb-2'},
  ])
  // Same object identity: the production React Compiler memoizes the preview.
  // This is a parity control, not a recommendation to mutate live props.
  const view = raw as {images: ReturnType<typeof image>[]}
  view.images.push(image(3))
  tree.rerender(<Embed embed={raw} />)
  expect(imageProps()).toHaveLength(2)
  tree.rerender(<Embed embed={images(...view.images)} />)
  expect(imageProps()).toHaveLength(3)
  const sparse = new Array<ReturnType<typeof image>>(3)
  sparse[0] = image(1)
  sparse[2] = image(3)
  tree.rerender(<Embed embed={images(...sparse.filter(Boolean))} />)
  expect(imageProps()).toHaveLength(2)
  tree.rerender(
    <Embed
      embed={asEmbed({$type: 'app.bsky.embed.images#view', images: sparse})}
    />,
  )
  expect(imageProps().map(props => props.source)).toEqual([
    {uri: 'thumb-1'},
    {uri: 'thumb-3'},
  ])
})

test('gallery caps at four valid tiles and closes the native iterator', () => {
  const items = [
    {$type: 'unknown'},
    galleryImage(1),
    galleryImage(2),
    galleryImage(3),
    galleryImage(4),
    galleryImage(5),
    galleryImage(6),
  ]
  const trace: (number | string)[] = []
  const iterable = {
    *[Symbol.iterator]() {
      try {
        for (const [i, item] of items.entries()) {
          trace.push(i)
          yield item
        }
      } finally {
        trace.push('closed')
      }
    },
  }
  render(
    <Embed
      embed={asEmbed({$type: 'app.bsky.embed.gallery#view', items: iterable})}
    />,
  )
  expect(imageProps().map(props => props.source)).toEqual(
    [1, 2, 3, 4].map(n => ({uri: 'thumb-' + n})),
  )
  expect(trace).toEqual([0, 1, 2, 3, 4, 5, 'closed'])
})

test('actual PeekMenu sentinels generate image preview and native menu actions', () => {
  render(<Embed embed={images(image(1))} peekable />)
  const native = screen.UNSAFE_getByType('PeekNative' as never).props as {
    preview: unknown
    previewCornerRadius: number
    menuItems: unknown[]
    onItemPress: (event: {nativeEvent: {id: string}}) => void
  }
  expect(native.preview).toEqual({
    type: 'image',
    uri: 'full-1',
    thumbUri: 'thumb-1',
    aspectRatio: 2,
  })
  expect(native.previewCornerRadius).toBe(3)
  expect(native.menuItems).toEqual([
    {
      id: 'save',
      label: 'Save image',
      destructive: undefined,
      disabled: undefined,
      icon: {paths: ['download'], viewBox: '0 0 24 24', strokeWidth: 2},
    },
    {
      id: 'share',
      label: 'Share',
      destructive: undefined,
      disabled: undefined,
      icon: {paths: ['share'], viewBox: '0 0 24 24', strokeWidth: 2},
    },
  ])
  act(() => {
    native.onItemPress({nativeEvent: {id: 'save'}})
  })
  act(() => {
    native.onItemPress({nativeEvent: {id: 'share'}})
  })
  expect(mockSave.mock.calls).toEqual([['full-1']])
  expect(mockShare.mock.calls).toEqual([[{uri: 'full-1'}]])
})

test('gallery peeking maps thumbnail and zero aspect to one', () => {
  render(
    <Embed
      embed={asEmbed({
        $type: 'app.bsky.embed.gallery#view',
        items: [galleryImage(7)],
      })}
      peekable
    />,
  )
  expect(screen.UNSAFE_getByType('PeekNative' as never).props.preview).toEqual({
    type: 'image',
    uri: 'full-7',
    thumbUri: 'thumb-7',
    aspectRatio: 1,
  })
})

test('non-GIF external and unknown embeds are omitted; video and GIF presentations differ', () => {
  const tree = render(
    <Embed
      embed={asEmbed({
        $type: 'app.bsky.embed.external#view',
        external: {thumb: 'thumb', uri: 'https://example.test', title: 'x'},
      })}
    />,
  )
  expect(imageProps()).toHaveLength(0)
  tree.rerender(
    <Embed
      embed={asEmbed({
        $type: 'app.bsky.embed.external#view',
        external: {
          thumb: 'gif-thumb',
          uri: 'https://media.tenor.com/abcAAAAC/test.gif?hh=2&ww=4',
          title: 'animated',
        },
      })}
    />,
  )
  expect(imageProps()[0]).toMatchObject({
    source: {uri: 'gif-thumb'},
    alt: 'animated',
  })
  expect(screen.getByText('GIF')).toBeTruthy()
  tree.rerender(
    <Embed
      embed={asEmbed({
        $type: 'app.bsky.embed.video#view',
        thumbnail: 'thumb',
        alt: 'movie',
        presentation: 'gif',
      })}
    />,
  )
  expect(imageProps()).toHaveLength(1)
  expect(screen.getByText('GIF')).toBeTruthy()
  tree.unmount()
  const video = render(<VideoItem thumbnail="thumb" alt="movie" />)
  expect(screen.queryByText('GIF')).toBeNull()
  video.unmount()
  render(<Embed embed={asEmbed({$type: 'unknown'})} />)
  expect(imageProps()).toHaveLength(0)
})

test('record-with-media reparses raw media and drops nested peeking', () => {
  const record = {
    $type: 'app.bsky.embed.record#view',
    record: {$type: 'unknown'},
  }
  const media = {$type: 'app.bsky.embed.images#view', images: [image(1)]}
  const tree = render(
    <Embed
      embed={asEmbed({
        $type: 'app.bsky.embed.recordWithMedia#view',
        record,
        media,
      })}
      peekable
    />,
  )
  expect(imageProps()).toHaveLength(1)
  expect(screen.UNSAFE_queryAllByType('PeekNative' as never)).toHaveLength(0)
  tree.rerender(
    <Embed
      embed={asEmbed({
        $type: 'app.bsky.embed.recordWithMedia#view',
        record,
        media: {$type: 'app.bsky.embed.recordWithMedia#view', record, media},
      })}
    />,
  )
  expect(imageProps()).toHaveLength(0)
})

test('ImageContextMenu preserves non-iOS children and still calls the hooks', () => {
  mockIos = false
  render(
    <ImageContextMenu fullsizeUri="full" aspectRatio={undefined}>
      <Text>child</Text>
    </ImageContextMenu>,
  )
  expect(screen.getByText('child')).toBeTruthy()
  expect(screen.UNSAFE_queryAllByType('PeekNative' as never)).toHaveLength(0)
  expect(mockSaveHookCalls).toBe(1)
})

test('ImageContextMenu preserves raw preview keys, aspect fallback, callbacks and style', () => {
  const onPreviewPress = jest.fn<void, []>()
  const style = {margin: 3}
  const tree = render(
    <ImageContextMenu
      fullsizeUri="full"
      aspectRatio={NaN}
      style={style}
      onPreviewPress={onPreviewPress}>
      <Text>child</Text>
    </ImageContextMenu>,
  )
  const nativeProps = () =>
    screen.UNSAFE_getByType('PeekNative' as never).props as {
      preview: {
        type: string
        uri: string
        thumbUri?: string
        aspectRatio: number
      }
      previewCornerRadius: number
      style: unknown[]
      onPreviewPress: () => void
      onItemPress: (event: {nativeEvent: {id: string}}) => void
    }
  expect(nativeProps().preview).toEqual({
    type: 'image',
    uri: 'full',
    thumbUri: undefined,
    aspectRatio: 1,
  })
  expect(Object.keys(nativeProps().preview)).toEqual([
    'type',
    'uri',
    'thumbUri',
    'aspectRatio',
  ])
  expect(nativeProps().previewCornerRadius).toBe(0)
  expect(nativeProps().style).toEqual([style, undefined])
  act(() => nativeProps().onPreviewPress())
  act(() => nativeProps().onItemPress({nativeEvent: {id: 'save'}}))
  act(() => nativeProps().onItemPress({nativeEvent: {id: 'share'}}))
  expect(onPreviewPress).toHaveBeenCalledTimes(1)
  expect(mockSave.mock.calls).toEqual([['full']])
  expect(mockShare.mock.calls).toEqual([[{uri: 'full'}]])
  for (const ratio of [-1, 0, undefined, 2, Infinity]) {
    tree.rerender(
      <ImageContextMenu
        fullsizeUri="new"
        thumbUri="thumb"
        aspectRatio={ratio}
        borderRadius={4}>
        <Text>child</Text>
      </ImageContextMenu>,
    )
    expect(nativeProps().preview).toEqual({
      type: 'image',
      uri: 'new',
      thumbUri: 'thumb',
      aspectRatio: ratio && ratio > 0 ? ratio : 1,
    })
    expect(nativeProps().previewCornerRadius).toBe(4)
  }
})
