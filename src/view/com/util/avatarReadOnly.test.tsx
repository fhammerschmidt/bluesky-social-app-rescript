// oxlint-disable-next-line import/no-nodejs-modules -- Jest-only digest of the pinned original SVG path geometry.
import {createHash} from 'node:crypto'

import {type PropsWithChildren} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {renderAsync} from '@testing-library/react-native'

import {DefaultAvatar, UserAvatar} from './UserAvatar'

type P = Record<string, unknown>
const mockWeb = process.env.AVATAR_RENDER_WEB === '1'
let mockAndroid = false
const mockImage = jest.fn((_p: P) => {})
const mockRNImage = jest.fn((_p: P) => {})
const mockSvg = jest.fn((_p: P) => {})
const mockPath = jest.fn((_p: P) => {})
const mockRect = jest.fn((_p: P) => {})
const mockCircle = jest.fn((_p: P) => {})
const mockBorder = jest.fn((_p: P) => {})
const mockLive = jest.fn((_p: P) => {})
const mockTheme = {
  palette: {
    contrast_25: 'contrast',
    negative_500: 'red',
    pink: 'pink',
    white: 'white',
  },
}
const mockConvert = jest.fn((uri: string, preset: string) =>
  uri.replace('/img/avatar/', `/img/${preset}/`),
)
const hashes = {
  algo: '8a90bc569afe14833188bfa3dd83436e30316ea6e63ca202725bcab8235cff90',
  list: 'aede596cd04fac4888accba1bb0eb0accab0ed8b3d29d67ed3598061f34a513a',
  labeler: '67ebf8b57c541302e6351e2d63a18774e721246a360445ef63815b7a13e1a11c',
  user: 'e4223182e115985bdb9eb73ff3f8d814e1ce10da2915167671d7efcc25738527',
}

jest.mock('react-native', () => {
  const actual = jest.requireActual<Record<string, unknown>>('react-native')
  const d = Object.getOwnPropertyDescriptors(actual)
  delete d.Image
  return Object.defineProperties(
    {},
    {
      ...d,
      Image: {
        enumerable: true,
        value: (p: P) => {
          'use no memo'
          mockRNImage(p)
          return <MockText>RN photo</MockText>
        },
      },
    },
  )
})
jest.mock('react-native-svg', () => ({
  __esModule: true,
  default: (p: PropsWithChildren<P>) => {
    'use no memo'
    mockSvg(p)
    return <MockView testID="svg">{p.children}</MockView>
  },
  Path: (p: P) => {
    'use no memo'
    mockPath(p)
    return null
  },
  Circle: (p: P) => {
    'use no memo'
    mockCircle(p)
    return null
  },
  Rect: (p: P) => {
    'use no memo'
    mockRect(p)
    return null
  },
}))
jest.mock('expo-image', () => ({
  Image: (p: P) => {
    'use no memo'
    mockImage(p)
    return <MockText>Expo photo</MockText>
  },
}))
jest.mock('#/env', () => ({
  get IS_WEB() {
    return process.env.AVATAR_RENDER_WEB === '1'
  },
  get IS_NATIVE() {
    return process.env.AVATAR_RENDER_WEB !== '1'
  },
  get IS_ANDROID() {
    return mockAndroid
  },
  IS_WEB_TOUCH_DEVICE: false,
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({atom: String(key)})}),
  tokens: {color: {temp_purple: 'purple'}},
  useTheme: () => mockTheme,
}))
jest.mock('#/components/MediaInsetBorder', () => ({
  MediaInsetBorder: (p: P) => {
    'use no memo'
    mockBorder(p)
    return null
  },
}))
jest.mock('#/features/liveNow/components/LiveIndicator', () => {
  const C = (p: P) => {
    'use no memo'
    mockLive(p)
    return <MockText>live</MockText>
  }
  return {LiveIndicator: C, make: C}
})
jest.mock('#/lib/media/mediaUtil', () => ({
  convertCdnPreset: (uri: string, preset: string) => mockConvert(uri, preset),
}))
jest.mock('#/lib/constants', () => ({}))
jest.mock('#/lib/haptics/Haptics', () => ({}))
jest.mock('#/lib/hooks/usePermissions', () => ({}))
jest.mock('#/lib/media/manip', () => ({}))
jest.mock('#/lib/media/picker', () => ({}))
jest.mock('#/lib/routes/links', () => ({}))
jest.mock('#/lib/strings/displayNames', () => ({}))
jest.mock('#/lib/strings/errors', () => ({}))
jest.mock('#/lib/strings/handles', () => ({}))
jest.mock('#/logger', () => ({}))
jest.mock('#/state/ComposerImageState', () => ({}))
jest.mock('#/state/queries/unstableProfileCache', () => ({}))
jest.mock('#/view/com/composer/photos/EditImageDialog', () => ({}))
jest.mock('#/components/Button', () => ({}))
jest.mock('#/components/Dialog', () => ({}))
jest.mock('#/components/Dialog/DialogSheetWrapper', () => ({}))
jest.mock('#/components/icons/SvgIconCamera', () => ({}))
jest.mock('#/components/icons/SvgIconStreamingLive', () => ({}))
jest.mock('#/components/icons/SvgIconTrash', () => ({}))
jest.mock('#/components/Link', () => ({}))
jest.mock('#/components/Menu', () => ({}))
jest.mock('#/components/ProfileHoverCard', () => ({}))
jest.mock('#/analytics', () => ({}))
jest.mock('#/features/liveNow', () => ({}))
jest.mock('#/features/liveNow/liveNowState', () => ({}))
jest.mock('#/features/liveNow/components/LiveStatusDialog', () => ({}))

const latest = (f: jest.Mock<void, [P]>) => f.mock.calls.at(-1)![0]
const uri = 'https://cdn.invalid/img/avatar/did/avatar.jpg'
function reset() {
  jest.clearAllMocks()
  mockAndroid = false
}

describe.each([['port', DefaultAvatar, UserAvatar]] as const)(
  'avatar read-only %s',
  (_name, Fallback, Avatar) => {
    beforeEach(reset)
    test.each(['algo', 'list', 'labeler', 'user'] as const)(
      'fallback %s preserves original SVG geometry and coordinates',
      async kind => {
        const tree = await renderAsync(<Fallback type={kind} size={48} />)
        expect(latest(mockSvg)).toMatchObject({
          testID: 'userAvatarFallback',
          width: 48,
          height: 48,
          viewBox: kind === 'user' ? '0 0 24 24' : '0 0 32 32',
          fill: 'none',
          stroke: 'none',
          style:
            kind === 'user' ? undefined : {borderRadius: 8, overflow: 'hidden'},
        })
        expect(
          createHash('sha256')
            .update(JSON.stringify(mockPath.mock.calls.map(x => x[0].d)))
            .digest('hex'),
        ).toBe(hashes[kind])
        if (kind === 'labeler')
          expect(latest(mockRect)).toMatchObject({
            x: '0',
            y: '0',
            width: '32',
            height: '32',
            rx: '3',
            fill: 'purple',
          })
        if (kind === 'user')
          expect(mockCircle.mock.calls.map(x => x[0])).toEqual([
            {cx: '12', cy: '12', r: '12', fill: '#0070ff'},
            {cx: '12', cy: '9.5', r: '3.5', fill: '#fff'},
          ])
        await tree.unmountAsync()
      },
    )
    test('labeler override circle and small square radius', async () => {
      const tree = await renderAsync(
        <Fallback type="labeler" shape="circle" size={32} />,
      )
      expect(latest(mockCircle)).toMatchObject({
        cx: '16',
        cy: '16',
        r: '16',
        fill: 'purple',
      })
      expect(latest(mockSvg).style).toBeUndefined()
      await tree.rerenderAsync(
        <Fallback type="labeler" shape="square" size={32} />,
      )
      expect(latest(mockSvg).style).toEqual({
        borderRadius: 3,
        overflow: 'hidden',
      })
      await tree.unmountAsync()
    })
    test('image: raw style spread, thumbnail threshold, live border and memoized styles', async () => {
      const symbol = Symbol('native style'),
        sentinel = {value: 1},
        onLoad = jest.fn()
      const extraAviStyle = {
        borderRadius: 11,
        opacity: 0.75,
        [symbol]: sentinel,
      }
      const style = {marginLeft: 2}
      const tree = await renderAsync(
        <Avatar
          type="user"
          size={47}
          avatar={uri}
          style={style}
          extraAviStyle={extraAviStyle}
          live
          onLoad={onLoad}
        />,
      )
      expect(latest(mockImage)).toMatchObject({
        testID: 'userAvatarImage',
        source: {uri: uri.replace('/avatar/', '/avatar_thumbnail/')},
        contentFit: 'cover',
        blurRadius: 0,
        onLoad,
        useAppleWebpCodec: true,
      })
      const avatarStyle = latest(mockImage).style as Record<
        PropertyKey,
        unknown
      >
      expect(avatarStyle).toMatchObject({
        width: 47,
        height: 47,
        borderRadius: 11,
        backgroundColor: 'contrast',
        opacity: 0.75,
      })
      expect(avatarStyle[symbol] === sentinel).toBe(true)
      expect(latest(mockBorder).style).toEqual([
        {borderRadius: 11},
        {borderColor: 'red', borderWidth: 2, opacity: 1},
      ])
      const oldBorder = latest(mockBorder).style
      expect(latest(mockLive).size).toBe('small')
      await tree.rerenderAsync(
        <Avatar
          type="user"
          size={47}
          avatar={uri}
          style={style}
          extraAviStyle={extraAviStyle}
          live
          onLoad={onLoad}
          hideLiveBadge
        />,
      )
      expect(latest(mockImage).style === avatarStyle).toBe(true)
      expect(latest(mockBorder).style === oldBorder).toBe(true)
      expect(tree.queryByText('live')).toBeNull()
      mockConvert.mockClear()
      await tree.rerenderAsync(
        <Avatar
          type="user"
          size={90}
          avatar={uri}
          usePlainRNImage
          noBorder
          onLoad={onLoad}
        />,
      )
      expect(latest(mockRNImage)).toMatchObject({
        testID: 'userAvatarImage',
        source: {uri},
        resizeMode: 'cover',
        blurRadius: 0,
        onLoad,
        accessibilityIgnoresInvertColors: true,
      })
      expect(mockConvert).not.toHaveBeenCalled()
      await tree.unmountAsync()
    })
    test('moderation blur/alert and Android fallback; small live indicator threshold', async () => {
      const moderation = {blur: true, alert: true} as React.ComponentProps<
        typeof Avatar
      >['moderation']
      const tree = await renderAsync(
        <Avatar
          type="labeler"
          size={32}
          avatar={uri}
          moderation={moderation}
          live
          usePlainRNImage
        />,
      )
      expect(latest(mockRNImage).blurRadius).toBe(mockWeb ? 5 : 100)
      expect(tree.getByText('!')).toBeTruthy()
      expect(latest(mockLive).size).toBe('tiny')
      await tree.unmountAsync()
      mockAndroid = true
      mockImage.mockClear()
      mockRNImage.mockClear()
      mockLive.mockClear()
      const android = await renderAsync(
        <Avatar
          type="labeler"
          size={16}
          avatar={uri}
          moderation={moderation}
          live
        />,
      )
      expect(mockImage).not.toHaveBeenCalled()
      expect(mockRNImage).not.toHaveBeenCalled()
      expect(latest(mockSvg)).toMatchObject({
        testID: 'userAvatarFallback',
        width: 16,
        height: 16,
      })
      expect(latest(mockBorder).style).toEqual([
        {borderRadius: 3},
        {borderColor: 'red', borderWidth: 1, opacity: 1},
      ])
      expect(mockLive).not.toHaveBeenCalled()
      expect(android.getByText('!')).toBeTruthy()
      await android.unmountAsync()
    })
  },
)
