import {createRef, type PropsWithChildren} from 'react'
import {type StyleProp, StyleSheet, View, type ViewStyle} from 'react-native'
import {act, renderAsync} from '@testing-library/react-native'

import {type Avatar} from '../StepProfile'
import {avatarColors, emojiItems} from '../StepProfile/OnboardingAvatarTypes'
import {
  PlaceholderCanvas,
  type PlaceholderCanvasRef,
} from '../StepProfile/PlaceholderCanvas'

const mockEvents: string[] = []
const mockCapture = jest.fn(() => Promise.resolve('/avatar.jpg'))
const mockProps = jest.fn((_props: Record<string, unknown>) => {})
let mockNode: {capture?: () => Promise<string>} = {capture: mockCapture}
let mockGate: Promise<void> | undefined
let mockAvatar: Pick<Avatar, 'placeholder' | 'backgroundColor'> = {
  placeholder: emojiItems.arc,
  backgroundColor: avatarColors[0],
}
const mockAtoms = new Proxy({}, {get: (_t, key) => ({atom: String(key)})})
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  tokens: {gradients: {}},
  useTheme: () => ({palette: {primary_500: '#0085ff'}}),
}))
jest.mock('#/screens/Onboarding/StepProfile/onboardingAvatarUi', () => ({
  ...jest.requireActual('#/screens/Onboarding/StepProfile/onboardingAvatarUi'),
  useAvatar: () => ({avatar: mockAvatar}),
}))
jest.mock('#/components/icons/nano', () => ({
  withNanoGlyph: (Icon: unknown) => Icon,
}))
jest.mock('react-native-svg', () => {
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    __esModule: true,
    default: View,
    Path: () => null,
    Circle: () => null,
    Rect: () => null,
  }
})
jest.mock('react-native-view-shot', () => {
  mockEvents.push('import')
  const React = jest.requireActual<typeof import('react')>('react')
  const {View} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    __esModule: true,
    default: React.forwardRef<
      {capture?: () => Promise<string>},
      PropsWithChildren<{options?: unknown}>
    >(function MockShot(props, ref) {
      'use no memo'
      mockEvents.push('render')
      const gate = mockGate
      React.useImperativeHandle(ref, () => mockNode)
      // oxlint-disable-next-line typescript/only-throw-error -- React Suspense waits on the pending promise
      if (gate) throw gate
      mockProps(props)
      return React.createElement(View, {testID: 'shot'}, props.children)
    }),
  }
})
const flatten = (style: unknown) =>
  StyleSheet.flatten(style as StyleProp<ViewStyle>)

// Keep one lifecycle test because React.lazy caches the module for the lifetime
// of an evaluated module, including across component mounts.
test('loads the native screenshot module only on render, keeps suspense fallback and captures exact result/rejection', async () => {
  expect(mockEvents).toEqual([])
  const ref = createRef<PlaceholderCanvasRef>()
  let release = () => {}
  mockGate = new Promise(resolve => {
    release = resolve
  })
  const screen = await renderAsync(<PlaceholderCanvas ref={ref} />)
  expect(mockEvents[0]).toBe('import')
  expect(mockEvents.filter(event => event === 'import')).toHaveLength(1)
  expect(screen.queryByTestId('shot')).toBeNull()
  await expect(ref.current?.capture()).resolves.toBeUndefined()
  expect(mockCapture).not.toHaveBeenCalled()
  mockGate = undefined
  await act(async () => {
    release()
    await Promise.resolve()
  })
  expect(screen.getByTestId('shot')).toBeTruthy()
  expect(mockProps.mock.calls.at(-1)?.[0].options).toStrictEqual({
    fileName: 'placeholderAvatar',
    format: 'jpg',
    quality: 0.8,
    height: 750,
    width: 750,
  })
  const container = screen
    .UNSAFE_getAllByType(View)
    .find(
      node =>
        flatten(node.props.style)?.backgroundColor ===
          mockAvatar.backgroundColor &&
        flatten(node.props.style)?.width === 750,
    )
  expect(container?.props.collapsable).toBe(false)
  expect(flatten(container?.props.style)).toMatchObject({
    height: 750,
    width: 750,
    backgroundColor: avatarColors[0],
  })
  expect(
    screen
      .UNSAFE_getAllByType(View)
      .some(node => flatten(node.props.style)?.top === -2000),
  ).toBe(true)
  await expect(ref.current?.capture()).resolves.toBe('/avatar.jpg')
  expect(mockCapture.mock.contexts.at(-1)).toBe(mockNode)
  const reason = {kind: 'native rejection'}
  // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- verify raw native rejection identity
  mockCapture.mockImplementationOnce(() => Promise.reject(reason))
  await expect(ref.current?.capture()).rejects.toBe(reason)
  mockNode = {}
  mockAvatar = {...mockAvatar, backgroundColor: avatarColors[1]}
  await screen.rerenderAsync(<PlaceholderCanvas ref={ref} />)
  await expect(ref.current?.capture()).resolves.toBeUndefined()
  expect(
    screen
      .UNSAFE_getAllByType(View)
      .some(
        node => flatten(node.props.style)?.backgroundColor === avatarColors[1],
      ),
  ).toBe(true)
  expect(mockEvents.filter(event => event === 'import')).toHaveLength(1)
  await screen.unmountAsync()
  expect(ref.current).toBeNull()
})
