import {View} from 'react-native'
import {act, render, screen} from '@testing-library/react-native'

import {type app} from '#/lexicons'
import {ImageLayoutGrid} from './ImageLayoutGrid'

let mockGtMobile = false
const mockAnimatedRefs = jest.fn<void, [React.RefObject<null>]>()
let mockLargeAlt = false
const mockTheme = {
  atoms: {
    bg: {backgroundColor: 'bg'},
    bg_contrast_25: {backgroundColor: 'placeholder'},
    text_contrast_high: {color: 'fg'},
  },
}
const mockAtoms = {
  flex_1: {flex: 1},
  aspect_square: {aspectRatio: 1},
  gap_xs: {gap: 4},
  gap_2xs: {gap: 2},
  align_center: {alignItems: 'center'},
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
jest.mock('#/state/preferences/large-alt-badge', () => ({
  useLargeAltBadgeEnabled: () => mockLargeAlt,
}))
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => mockTheme,
  tokens: {borderRadius: {md: 8}},
  useBreakpoints: () => ({gtMobile: mockGtMobile}),
  utils: {alpha: (color: string, value: number) => color + ':' + value},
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
  const border = (props: Record<string, unknown>) =>
    createElement('Border', props)
  return {MediaInsetBorder: border, make: border}
})
jest.mock('react-native-reanimated', () => {
  const {useRef} = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    __esModule: true,
    default: {View},
    useAnimatedRef: () => {
      const ref = useRef(null)
      mockAnimatedRefs(ref)
      return ref
    },
  }
})
jest.mock('expo-image', () => {
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  return {
    Image: (props: Record<string, unknown>) => createElement('Image', props),
  }
})

beforeEach(() => {
  mockLargeAlt = false
  mockGtMobile = false
  mockAnimatedRefs.mockClear()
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

const images = (count: number): app.bsky.embed.images.ViewImage[] =>
  Array.from({length: count}, (_, i) => ({
    thumb: 'https://example.test/thumb',
    fullsize: 'https://example.test/full',
    alt: i === 1 ? '' : 'alt ' + i,
    aspectRatio: {width: 100, height: i === 1 ? 0 : 50},
  }))

const all = (name: string) => screen.UNSAFE_getAllByType(name as never)
const calls = () => all('Image')
const corners = () => all('Border').map(node => node.props.style)
const expected = [
  [],
  [],
  [
    [{borderTopRightRadius: 0}, {borderBottomRightRadius: 0}],
    [{borderTopLeftRadius: 0}, {borderBottomLeftRadius: 0}],
  ],
  [
    [{borderTopRightRadius: 0}, {borderBottomRightRadius: 0}],
    [
      {borderTopLeftRadius: 0},
      {borderBottomLeftRadius: 0},
      {borderBottomRightRadius: 0},
    ],
    [
      {borderTopLeftRadius: 0},
      {borderTopRightRadius: 0},
      {borderBottomLeftRadius: 0},
    ],
  ],
  [
    [
      {borderTopRightRadius: 0},
      {borderBottomLeftRadius: 0},
      {borderBottomRightRadius: 0},
    ],
    [
      {borderTopLeftRadius: 0},
      {borderBottomLeftRadius: 0},
      {borderBottomRightRadius: 0},
    ],
    [
      {borderTopLeftRadius: 0},
      {borderTopRightRadius: 0},
      {borderBottomRightRadius: 0},
    ],
    [
      {borderTopLeftRadius: 0},
      {borderTopRightRadius: 0},
      {borderBottomLeftRadius: 0},
    ],
  ],
]

test.each([0, 1, 2, 3, 4, 5])(
  'layout uses four refs even for %i images',
  count => {
    render(<ImageLayoutGrid images={images(count)} />)
    expect(mockAnimatedRefs).toHaveBeenCalledTimes(4)
    if (count < 2 || count > 4) {
      expect(screen.UNSAFE_queryAllByType('Image' as never)).toHaveLength(0)
    } else {
      expect(calls()).toHaveLength(count)
      expect(corners()).toEqual(expected[count])
    }
  },
)

test.each([false, true])(
  'quote spacing and alt badge, large screen = %s',
  wide => {
    mockGtMobile = wide
    mockLargeAlt = wide
    const style = {margin: 17}
    render(<ImageLayoutGrid images={images(3)} style={style} isWithinQuote />)
    const views = screen.UNSAFE_getAllByType(View)
    expect(views[0].props.style).toBe(style)
    expect(views[1].props.style).toEqual([
      {gap: wide ? 4 : 2},
      {borderRadius: 8},
      {overflow: 'hidden'},
    ])
    expect(screen.getAllByText('ALT')).toHaveLength(2)
    expect(
      all('ImagePressable').map(node => node.props.accessibilityLabel),
    ).toEqual(['alt 0', 'Image', 'alt 2'])
    expect(all('ImageContextMenu').map(node => node.props.aspectRatio)).toEqual(
      [2, undefined, 2],
    )
    expect(
      all('ImageContextMenu').map(node => node.props.borderRadius),
    ).toEqual([8, 8, 8])
    expect(
      all('ImageContextMenu').map(node => node.props.onPreviewPress),
    ).toEqual([undefined, undefined, undefined])
  },
)

test('loads sparse dimensions and opens either tap or peek with shared refs', () => {
  const onPress = jest.fn<void, [number, unknown[], unknown[]]>()
  const onPressIn = jest.fn()
  const onLongPress = jest.fn()
  render(
    <ImageLayoutGrid
      images={images(3)}
      onPress={onPress}
      onPressIn={onPressIn}
      onLongPress={onLongPress}
    />,
  )
  const image = calls()[2].props as {
    onLoad: (e: {source: {width: number; height: number}}) => void
  }
  act(() => image.onLoad({source: {width: 10, height: 20}}))
  const pressable = all('ImagePressable')[2].props as {
    onPress: () => void
    onPressIn: () => void
    onLongPress: () => void
  }
  const menu = all('ImageContextMenu')[2].props as {onPreviewPress: () => void}
  expect(pressable.onPress).toBe(menu.onPreviewPress)
  act(() => {
    pressable.onPress()
    menu.onPreviewPress()
    pressable.onPressIn()
    pressable.onLongPress()
  })
  expect(onPress).toHaveBeenCalledTimes(2)
  const [index, refs, dims] = onPress.mock.calls[0]
  expect(index).toBe(2)
  const firstThree = mockAnimatedRefs.mock.calls.slice(0, 3).map(([ref]) => ref)
  expect(refs).toEqual(firstThree)
  expect(new Set(refs).size).toBe(3)
  expect(dims.length).toBe(3)
  expect(Object.keys(dims)).toEqual(['2'])
  expect(dims[2]).toEqual({width: 10, height: 20})
  expect(onPress.mock.calls[1][1]).toBe(refs)
  expect(onPress.mock.calls[1][2]).not.toBe(dims)
  expect(onPress.mock.calls[1][2]).toEqual(dims)
  expect(onPressIn).toHaveBeenCalledWith(2)
  expect(onLongPress).toHaveBeenCalledWith(2)
})
