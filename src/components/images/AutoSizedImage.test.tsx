import {Text, View} from 'react-native'
import {act, fireEvent, render, screen} from '@testing-library/react-native'

import {type app} from '#/lexicons'
import {AutoSizedImage, ConstrainedImage} from './AutoSizedImage'

let mockNative = true
let mockLargeAlt = false
const mockTheme = {
  atoms: {
    bg: {backgroundColor: 'bg'},
    bg_contrast_25: {backgroundColor: 'placeholder'},
    text_contrast_high: {color: 'fg'},
  },
}
const mockAtoms = {
  w_full: {width: '100%'},
  h_full: {height: '100%'},
  overflow_hidden: {overflow: 'hidden'},
  absolute: {position: 'absolute'},
  inset_0: {top: 0, right: 0, bottom: 0, left: 0},
  flex_row: {flexDirection: 'row'},
  rounded_md: {borderRadius: 8},
  rounded_sm: {borderRadius: 4},
  p_xs: {padding: 4},
  justify_center: {justifyContent: 'center'},
  font_bold: {fontWeight: '700'},
  text_xs: {fontSize: 12},
  transition_transform: {transitionProperty: 'transform'},
}

jest.mock('react-native', () => {
  const actual =
    jest.requireActual<typeof import('react-native')>('react-native')
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  return Object.defineProperties(
    {},
    {
      ...Object.getOwnPropertyDescriptors(actual),
      Pressable: {
        enumerable: true,
        value: ({
          children,
          ...props
        }: {children: React.ReactNode} & Record<string, unknown>) =>
          createElement('ImagePressable', props, children),
      },
    },
  )
})
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/state/preferences/large-alt-badge', () => ({
  useLargeAltBadgeEnabled: () => mockLargeAlt,
}))
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
  utils: {alpha: (color: string, value: number) => color + ':' + value},
  web: (style: unknown) => (mockNative ? undefined : style),
}))
jest.mock('@bsky.app/alf', () => ({
  utils: {alpha: (color: string, value: number) => color + ':' + value},
}))
jest.mock('@lingui/react', () => ({
  useLingui: () => ({_: (descriptor: {message: string}) => descriptor.message}),
  Trans: ({message}: {message: string}) => message,
}))
jest.mock('#/components/Typography', () => ({
  Text: jest.requireActual<typeof import('react-native')>('react-native').Text,
}))
jest.mock('#/components/MediaInsetBorder', () => {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  const border = () => createElement('Border', {})
  return {MediaInsetBorder: border, make: border}
})
jest.mock('react-native-reanimated', () => {
  const {useRef} = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    __esModule: true,
    default: {View},
    useAnimatedRef: () => useRef(null),
  }
})
jest.mock('expo-image', () => {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  return {
    Image: (props: Record<string, unknown>) => createElement('Image', props),
  }
})
jest.mock('#/components/icons/SvgIconArrowsDiagonal', () => {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  return {
    ArrowsDiagonalOut_Stroke2_Corner0_Rounded: (
      props: Record<string, unknown>,
    ) => createElement('CropBadge', props),
  }
})

beforeEach(() => {
  mockNative = true
  mockLargeAlt = false
})

const image: app.bsky.embed.images.ViewImage = {
  thumb: 'https://example.test/thumb',
  fullsize: 'https://example.test/full',
  alt: 'alt description',
  aspectRatio: {width: 100, height: 400},
}

const imageProps = () =>
  screen.UNSAFE_getByType('Image' as never).props as {
    contentFit: string
    accessibilityLabel: string
    source: string
    loading: string
    useAppleWebpCodec: boolean
    onLoad: (event: {source: {width: number; height: number}}) => void
  }

const pressableProps = () =>
  screen.UNSAFE_getByType('ImagePressable' as never).props as {
    style: (state: {pressed: boolean}) => unknown[]
    onPress: () => void
    accessibilityLabel: string
    accessibilityHint: string
    accessibilityRole: string
    android_ripple: {color: string; foreground: boolean}
  }

const paddingTop = () => {
  for (const view of screen.UNSAFE_getAllByType(View)) {
    const styles = view.props.style as unknown
    if (!Array.isArray(styles)) continue
    for (const style of styles as unknown[]) {
      if (typeof style === 'object' && style !== null && 'paddingTop' in style)
        return style.paddingTop
    }
  }
  throw new Error('constrained layout padding not found')
}

test('ConstrainedImage uses native mobile ratio cap, web square cap and placeholder style', () => {
  const tree = render(
    <ConstrainedImage aspectRatio={0.25}>
      <Text>inside</Text>
    </ConstrainedImage>,
  )
  expect(paddingTop()).toBe(String((16 / 9) * 100) + '%')
  expect(screen.getByText('inside')).toBeTruthy()
  tree.rerender(
    <ConstrainedImage
      aspectRatio={0.25}
      minMobileAspectRatio={1.5}
      fullBleed
      showPlaceholder={false}>
      <Text>inside</Text>
    </ConstrainedImage>,
  )
  expect(paddingTop()).toBe('150%')
  const style = screen.UNSAFE_getAllByType(View).at(-1)?.props.style as unknown
  expect(style).toEqual([
    mockAtoms.h_full,
    mockAtoms.rounded_md,
    mockAtoms.overflow_hidden,
    false,
    mockAtoms.w_full,
  ])
  tree.unmount()
  mockNative = false
  render(
    <ConstrainedImage aspectRatio={0.25}>
      <Text>inside</Text>
    </ConstrainedImage>,
  )
  expect(paddingTop()).toBe('100%')
})

test('default constrained crop shows ALT and crop badges, large badge updates', () => {
  const tree = render(<AutoSizedImage image={image} />)
  expect(imageProps()).toMatchObject({
    source: image.thumb,
    contentFit: 'cover',
    accessibilityLabel: image.alt,
    loading: 'lazy',
    useAppleWebpCodec: true,
  })
  expect(screen.getByText('ALT')).toBeTruthy()
  expect(screen.UNSAFE_getByType('CropBadge' as never).props.width).toBe(12)
  expect(paddingTop()).toBe(String((16 / 9) * 100) + '%')
  mockLargeAlt = true
  tree.rerender(<AutoSizedImage image={image} />)
  expect(screen.UNSAFE_getByType('CropBadge' as never).props.width).toBe(18)
  expect(pressableProps()).toMatchObject({
    accessibilityLabel: image.alt,
    accessibilityHint: 'Views full image',
    accessibilityRole: 'button',
    android_ripple: {color: 'bg:0.2', foreground: true},
  })
})

test('crop none retains max 1:4 and hides crop badge, square fills constrained width', () => {
  const tree = render(
    <AutoSizedImage
      image={{...image, aspectRatio: {width: 1, height: 10}}}
      crop="none"
    />,
  )
  expect(pressableProps().style({pressed: false})).toEqual([
    mockAtoms.w_full,
    mockAtoms.rounded_md,
    mockAtoms.overflow_hidden,
    {aspectRatio: 0.25},
    undefined,
  ])
  expect(screen.UNSAFE_queryAllByType('CropBadge' as never)).toHaveLength(0)
  expect(screen.getByText('ALT')).toBeTruthy()
  tree.unmount()
  render(<AutoSizedImage image={image} crop="square" />)
  const styles = screen
    .UNSAFE_getAllByType(View)
    .map(v => v.props.style as unknown)
  expect(styles).toContainEqual([
    mockAtoms.h_full,
    mockAtoms.rounded_md,
    mockAtoms.overflow_hidden,
    false,
    mockAtoms.w_full,
  ])
})

test('web pressed transform, native omission and event callbacks', () => {
  mockNative = false
  const onLongPress = jest.fn<void, []>()
  const onPressIn = jest.fn<void, []>()
  render(
    <AutoSizedImage
      image={image}
      crop="none"
      onLongPress={onLongPress}
      onPressIn={onPressIn}
    />,
  )
  expect(pressableProps().style({pressed: true})).toEqual([
    mockAtoms.w_full,
    mockAtoms.rounded_md,
    mockAtoms.overflow_hidden,
    {aspectRatio: 0.25},
    [
      mockAtoms.transition_transform,
      {transitionDuration: '200ms'},
      {transform: [{scale: 0.99}]},
    ],
  ])
  expect(pressableProps().style({pressed: false}).at(-1)).toEqual([
    mockAtoms.transition_transform,
    {transitionDuration: '200ms'},
    false,
  ])
  fireEvent(screen.UNSAFE_getByType('ImagePressable' as never), 'longPress')
  fireEvent(screen.UNSAFE_getByType('ImagePressable' as never), 'pressIn')
  expect(onLongPress).toHaveBeenCalledTimes(1)
  expect(onPressIn).toHaveBeenCalledTimes(1)
})

test('real ref and fetched dimensions stay identical across press and ref effect updates', () => {
  const onContainerRef = jest.fn<void, [unknown]>()
  const onDimsChange = jest.fn<void, [{width: number; height: number}]>()
  const onPress = jest.fn<
    void,
    [unknown, {width: number; height: number} | null]
  >()
  const tree = render(
    <AutoSizedImage
      image={image}
      onContainerRef={onContainerRef}
      onDimsChange={onDimsChange}
      onPress={onPress}
    />,
  )
  expect(onContainerRef).toHaveBeenCalledTimes(1)
  const originalRef = onContainerRef.mock.calls[0][0]
  act(() => pressableProps().onPress())
  expect(onPress.mock.calls).toEqual([[originalRef, null]])
  act(() => imageProps().onLoad({source: {width: 320, height: 240}}))
  const dims = onDimsChange.mock.calls[0][0]
  act(() => pressableProps().onPress())
  expect(onPress.mock.calls[1][0]).toBe(originalRef)
  expect(onPress.mock.calls[1][1]).toBe(dims)
  tree.rerender(
    <AutoSizedImage
      image={image}
      onContainerRef={onContainerRef}
      onDimsChange={onDimsChange}
      onPress={onPress}
    />,
  )
  expect(onContainerRef).toHaveBeenCalledTimes(1)
  const replacementRef = jest.fn<void, [unknown]>()
  tree.rerender(
    <AutoSizedImage
      image={image}
      onContainerRef={replacementRef}
      onDimsChange={onDimsChange}
      onPress={onPress}
    />,
  )
  expect(replacementRef.mock.calls[0][0]).toBe(originalRef)
})

test('unknown or NaN aspect contains without reporting natural dimensions; Infinity is cover', () => {
  const onDimsChange = jest.fn<void, [{width: number; height: number}]>()
  const onPress = jest.fn<void, [unknown, unknown]>()
  const tree = render(
    <AutoSizedImage
      image={{...image, aspectRatio: undefined}}
      onDimsChange={onDimsChange}
      onPress={onPress}
    />,
  )
  expect(imageProps().contentFit).toBe('contain')
  act(() => imageProps().onLoad({source: {width: 55, height: 99}}))
  expect(onDimsChange).not.toHaveBeenCalled()
  act(() => pressableProps().onPress())
  expect(onPress.mock.calls[0][1]).toBeNull()
  tree.rerender(
    <AutoSizedImage
      image={{...image, aspectRatio: {width: 0, height: 0}}}
      onDimsChange={onDimsChange}
    />,
  )
  expect(imageProps().contentFit).toBe('contain')
  tree.rerender(
    <AutoSizedImage
      image={{...image, aspectRatio: {width: 1, height: 0}}}
      onDimsChange={onDimsChange}
    />,
  )
  expect(imageProps().contentFit).toBe('cover')
  act(() => imageProps().onLoad({source: {width: 55, height: 99}}))
  expect(onDimsChange.mock.calls).toEqual([[{width: 55, height: 99}]])
})
