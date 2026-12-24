import {createRef, type PropsWithChildren, Suspense} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {type ViewShotRef} from 'react-native-view-shot'
import {act, renderAsync} from '@testing-library/react-native'

import {hexToRgb, rgbToHex} from '#/alf/util/colorGeneration'
import {
  getInviteTheme,
  INVITE_THEME_KEYS,
  type InviteThemeVariant,
} from '../themes'
import {ThemedQrCard} from './ThemedQrCard'

const {ThemedQrCard: WebCard} = jest.requireActual<
  typeof import('./ThemedQrCard')
>('./ThemedQrCard.web.res.js')
const mockEvents: string[] = []
const mockQr = jest.fn((_props: Record<string, unknown>) => {})
const mockGradient = jest.fn((_props: Record<string, unknown>) => {})
const mockImage = jest.fn((_props: Record<string, unknown>) => {})
const mockLogo = jest.fn((_props: Record<string, unknown>) => {})
const mockText = jest.fn((_props: Record<string, unknown>) => {})
const mockShot = jest.fn((_props: Record<string, unknown>) => {})
const mockCapture = jest.fn(() => Promise.resolve('/invite.png'))
const mockNode = {capture: mockCapture}
const mockAtoms = new Proxy({}, {get: (_target, key) => ({atom: String(key)})})
let mockGate: Promise<void> | undefined
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  useTheme: () => ({palette: {white: '#ffffff'}}),
}))
jest.mock('react-native-qrcode-styled', () => ({
  __esModule: true,
  default: (props: Record<string, unknown>) => {
    mockQr(props)
    return null
  },
}))
jest.mock('expo-linear-gradient', () => ({
  LinearGradient: ({children, ...props}: PropsWithChildren) => {
    mockGradient(props)
    return <MockView>{children}</MockView>
  },
}))
jest.mock('expo-image', () => ({
  Image: (props: Record<string, unknown>) => {
    mockImage(props)
    return null
  },
}))
jest.mock('#/view/icons/Logo', () => ({
  Logo: (props: Record<string, unknown>) => {
    mockLogo(props)
    return null
  },
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children, ...props}: PropsWithChildren) => {
    mockText(props)
    return <MockText>{children}</MockText>
  },
}))
jest.mock('../../../../assets/logo.png', () => 505)
jest.mock('react-native-view-shot', () => {
  mockEvents.push('import')
  const React = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    __esModule: true,
    default: React.forwardRef<typeof mockNode, PropsWithChildren>(
      function MockShot({children, ...props}, ref) {
        'use no memo'
        mockEvents.push('render')
        React.useImperativeHandle(ref, () => mockNode)
        // oxlint-disable-next-line typescript/only-throw-error -- React Suspense waits on the pending promise
        if (mockGate) throw mockGate
        mockShot(props)
        return React.createElement(View, {testID: 'shot'}, children)
      },
    ),
  }
})
const fixture = {
  shareUrl: 'https://bsky.app/profile/example.test',
  handle: 'example.test',
}
function resetProps() {
  mockQr.mockClear()
  mockGradient.mockClear()
  mockImage.mockClear()
  mockLogo.mockClear()
  mockText.mockClear()
  mockShot.mockClear()
}

test('native card stays lazy and preserves refs, gradient, eyes, avatar and label props', async () => {
  expect(mockEvents).toEqual([])
  const ref = createRef<ViewShotRef>()
  const variant = getInviteTheme('dawn').light
  let release = () => {}
  mockGate = new Promise(resolve => {
    release = resolve
  })
  const tree = await renderAsync(
    <MockView>
      <Suspense fallback={<MockText>pending</MockText>}>
        <ThemedQrCard {...fixture} variant={variant} captureRef={ref} />
      </Suspense>
    </MockView>,
  )
  expect(mockEvents[0]).toBe('import')
  expect(tree.queryByTestId('shot')).toBeNull()
  expect(ref.current).toBeNull()
  mockGate = undefined
  await act(async () => {
    release()
    await Promise.resolve()
  })
  expect(tree.getByTestId('shot')).toBeTruthy()
  expect(ref.current).toBe(mockNode)
  await expect(ref.current?.capture()).resolves.toBe('/invite.png')
  expect(mockCapture.mock.contexts.at(-1)).toBe(mockNode)
  expect(mockQr.mock.lastCall?.[0]).toMatchObject({
    data: fixture.shareUrl,
    style: {width: 254, height: 254, backgroundColor: '#ffffff'},
    pieceSize: 7,
    padding: 4,
    pieceBorderRadius: 3.5,
    gradient: {
      type: 'linear',
      options: {
        colors: [variant.gradientFrom, variant.gradientTo],
        start: [0.5, 0],
        end: [0.5, 1],
      },
    },
    outerEyesOptions: {
      topLeft: {borderRadius: 16},
      topRight: {borderRadius: 16},
      bottomLeft: {borderRadius: 16},
    },
    logo: {hidePieces: true, padding: 2, scale: 0.95, href: 505},
  })
  expect(mockImage).not.toHaveBeenCalled()
  expect(mockLogo.mock.lastCall?.[0]).toEqual({
    allowVariants: false,
    width: 40,
    fill: variant.qrPrimary,
  })
  expect(mockText.mock.lastCall?.[0]).toMatchObject({
    numberOfLines: 1,
    ellipsizeMode: 'middle',
  })
  expect(tree.getByText('@example.test')).toBeTruthy()
  expect(mockShot.mock.lastCall?.[0]).toEqual({})
  await tree.rerenderAsync(
    <MockView>
      <Suspense fallback={<MockText>pending</MockText>}>
        <ThemedQrCard
          {...fixture}
          variant={variant}
          avatarUri="https://example.test/avatar.png"
          captureRef={ref}
        />
      </Suspense>
    </MockView>,
  )
  expect(mockQr.mock.lastCall?.[0]).toMatchObject({
    logo: {href: {uri: 'https://example.test/avatar.png'}},
  })
  expect(mockImage.mock.lastCall?.[0]).toEqual({
    source: {uri: 'https://example.test/avatar.png'},
    style: {width: 56, height: 56, borderRadius: 28},
    accessibilityIgnoresInvertColors: true,
  })
  expect(mockEvents.filter(event => event === 'import')).toHaveLength(1)
  await tree.unmountAsync()
  expect(ref.current).toBeNull()
})

test('all themes, invalid hex fallback and empty/nonempty avatar prop shapes', async () => {
  const variants: InviteThemeVariant[] = [
    ...INVITE_THEME_KEYS.flatMap(key => [
      getInviteTheme(key).light,
      getInviteTheme(key).dark,
    ]),
    {...getInviteTheme('dawn').light, gradientFrom: 'invalid'},
    {...getInviteTheme('dawn').light, gradientTo: 'invalid'},
  ]
  for (const variant of variants) {
    // The pinned implementation's independent eye-color formula.
    const expectedEye = (t: number) => {
      const fromRgb = hexToRgb(variant.gradientFrom)
      const toRgb = hexToRgb(variant.gradientTo)
      if (!fromRgb || !toRgb) return variant.gradientFrom
      return rgbToHex(
        fromRgb.r + (toRgb.r - fromRgb.r) * t,
        fromRgb.g + (toRgb.g - fromRgb.g) * t,
        fromRgb.b + (toRgb.b - fromRgb.b) * t,
      )
    }
    const top = expectedEye(3 / 33),
      bottom = expectedEye(29 / 33)
    for (const avatarUri of [
      undefined,
      '',
      'https://example.test/avatar.png',
    ]) {
      const ref = createRef<ViewShotRef>()
      resetProps()
      const tree = await renderAsync(
        <Suspense fallback={null}>
          <ThemedQrCard
            {...fixture}
            variant={variant}
            avatarUri={avatarUri}
            captureRef={ref}
          />
        </Suspense>,
      )
      expect(mockQr.mock.lastCall?.[0]).toStrictEqual({
        data: fixture.shareUrl,
        style: {width: 254, height: 254, backgroundColor: '#ffffff'},
        pieceSize: 7,
        padding: 4,
        pieceBorderRadius: 3.5,
        gradient: {
          type: 'linear',
          options: {
            colors: [variant.gradientFrom, variant.gradientTo],
            start: [0.5, 0],
            end: [0.5, 1],
          },
        },
        outerEyesOptions: {
          topLeft: {borderRadius: 16, color: top},
          topRight: {borderRadius: 16, color: top},
          bottomLeft: {borderRadius: 16, color: bottom},
        },
        innerEyesOptions: {
          topLeft: {color: top},
          topRight: {color: top},
          bottomLeft: {color: bottom},
        },
        logo: {
          hidePieces: true,
          padding: 2,
          scale: 0.95,
          href: avatarUri ? {uri: avatarUri} : 505,
        },
      })
      expect(mockGradient.mock.lastCall?.[0]).toStrictEqual({
        colors: [variant.gradientFrom, variant.gradientTo],
        start: {x: 0.5, y: 0},
        end: {x: 0.5, y: 1},
        style: [
          {atom: 'align_center'},
          {padding: 12, borderRadius: 20, overflow: 'hidden'},
        ],
      })
      expect(mockImage.mock.lastCall?.[0]?.source).toEqual(
        avatarUri ? {uri: avatarUri} : undefined,
      )
      expect(mockLogo.mock.lastCall?.[0]).toEqual(
        avatarUri
          ? undefined
          : {allowVariants: false, width: 40, fill: variant.qrPrimary},
      )
      expect(mockText.mock.lastCall?.[0]).toStrictEqual({
        style: [
          {atom: 'font_medium'},
          {atom: 'text_md'},
          {color: variant.handleColor, paddingTop: 12, paddingBottom: 2},
        ],
        numberOfLines: 1,
        ellipsizeMode: 'middle',
      })
      expect(ref.current).toBe(mockNode)
      await tree.unmountAsync()
    }
  }
})
test('web fallback renders nothing and does not render screenshot/QR native helpers', async () => {
  resetProps()
  const ref = createRef<ViewShotRef>()
  const web = await renderAsync(
    <WebCard
      {...fixture}
      variant={getInviteTheme('night').light}
      captureRef={ref}
    />,
  )
  expect(web.toJSON()).toBeNull()
  expect(ref.current).toBeNull()
  expect(mockQr).not.toHaveBeenCalled()
  expect(mockShot).not.toHaveBeenCalled()
  await web.unmountAsync()
})
