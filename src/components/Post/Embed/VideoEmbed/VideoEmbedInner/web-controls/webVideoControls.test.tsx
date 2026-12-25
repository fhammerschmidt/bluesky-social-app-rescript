import {type ReactNode} from 'react'
import {View} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {
  act,
  fireEvent,
  render,
  renderHook,
  screen,
} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {useInteractionState} from '#/components/hooks/useInteractionState'
import {
  Provider as VolumeProvider,
  useVideoVolumeState,
} from '../../VideoVolumeContext'
import {ControlButton} from './ControlButton'
import {type Props as ScrubberProps, Scrubber} from './Scrubber'
import {type Props as VolumeProps, VolumeControl} from './VolumeControl'

let mockTouch = false
let mockSafari = false
jest.mock('#/env', () => ({
  get IS_WEB_TOUCH_DEVICE() {
    return mockTouch
  },
  get IS_WEB_SAFARI() {
    return mockSafari
  },
  IS_WEB_FIREFOX: false,
}))
jest.mock('#/alf', () => ({
  atoms: {
    absolute: {position: 'absolute'},
    relative: {position: 'relative'},
    p_xs: {padding: 4},
    rounded_full: {borderRadius: 999},
    flex_1: {flex: 1},
    w_full: {width: '100%'},
    h_full: {height: '100%'},
    flex_shrink_0: {flexShrink: 0},
    px_xs: {paddingHorizontal: 4},
    mb_xs: {marginBottom: 4},
    px_2xs: {paddingHorizontal: 2},
    py_xs: {paddingVertical: 4},
    rounded_xs: {borderRadius: 2},
    align_center: {alignItems: 'center'},
    overflow_hidden: {overflow: 'hidden'},
  },
  useTheme: () => ({palette: {white: '#fff'}}),
  web: (style: object) => style,
}))
jest.mock('#/components/icons/SvgIconMute', () => ({
  Mute_Stroke2_Corner0_Rounded: (props: object) => {
    const {createElement} = jest.requireActual<typeof import('react')>('react')
    const {View: V} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return createElement(V, {testID: 'mute-icon', ...props})
  },
}))
jest.mock('#/components/icons/SvgIconSpeaker', () => ({
  SpeakerVolumeFull_Stroke2_Corner0_Rounded: (props: object) => {
    const {createElement} = jest.requireActual<typeof import('react')>('react')
    const {View: V} =
      jest.requireActual<typeof import('react-native')>('react-native')
    return createElement(V, {testID: 'speaker-icon', ...props})
  },
}))
jest.mock('react-native-reanimated', () => {
  const {View: V} =
    jest.requireActual<typeof import('react-native')>('react-native')
  return {
    __esModule: true,
    default: {View: V},
    FadeIn: {duration: (duration: number) => ({duration})},
    FadeOut: {duration: (duration: number) => ({duration})},
  }
})

const local = setupI18n({locale: 'en', messages: {en, de}})
function Localized({children}: {children: ReactNode}) {
  return <I18nProvider i18n={local}>{children}</I18nProvider>
}
let volumeState: ReturnType<typeof useVideoVolumeState>
function VolumeProbe() {
  volumeState = useVideoVolumeState()
  return null
}
function Wrapper({children}: {children: ReactNode}) {
  return (
    <Localized>
      <VolumeProvider>
        <VolumeProbe />
        {children}
      </VolumeProvider>
    </Localized>
  )
}
function ActiveIcon(props: object) {
  return <View testID="active" {...props} />
}
function InactiveIcon(props: object) {
  return <View testID="inactive" {...props} />
}

beforeEach(() => {
  mockTouch = false
  mockSafari = false
  local.activate('en')
})

test('interaction hook retains callback identity and memoized state object across rerenders', () => {
  const {result, rerender} = renderHook(() => useInteractionState())
  const initial = result.current
  rerender({})
  expect(result.current).toBe(initial)
  act(() => initial.onIn())
  expect(result.current.state).toBe(true)
  expect(result.current.onIn).toBe(initial.onIn)
  expect(result.current.onOut).toBe(initial.onOut)
  const active = result.current
  rerender({})
  expect(result.current).toBe(active)
  act(() => initial.onOut())
  expect(result.current.state).toBe(false)
})

test('control button selects the same icon, label and action without an extra wrapper', () => {
  const onPress = jest.fn()
  const {rerender} = render(
    <ControlButton
      active
      activeIcon={ActiveIcon}
      inactiveIcon={InactiveIcon}
      activeLabel="On"
      inactiveLabel="Off"
      onPress={onPress}
    />,
    {wrapper: Localized},
  )
  expect(screen.UNSAFE_root.findAllByType(ActiveIcon)[0].props).toMatchObject({
    fill: '#fff',
    width: 20,
    'aria-hidden': true,
  })
  fireEvent.press(screen.getByRole('button', {name: 'On'}))
  expect(onPress).toHaveBeenCalledTimes(1)
  rerender(
    <ControlButton
      active={false}
      activeIcon={ActiveIcon}
      inactiveIcon={InactiveIcon}
      activeLabel="On"
      inactiveLabel="Off"
      onPress={onPress}
    />,
  )
  expect(screen.UNSAFE_root.findAllByType(ActiveIcon)).toHaveLength(0)
  expect(screen.UNSAFE_root.findAllByType(InactiveIcon)[0].props).toMatchObject(
    {fill: '#fff', width: 20, 'aria-hidden': true},
  )
  fireEvent.press(screen.getByRole('button', {name: 'Off'}))
  expect(onPress).toHaveBeenCalledTimes(2)
})

function volumeFixture(overrides?: Partial<VolumeProps>): VolumeProps {
  return {
    muted: false,
    changeMuted: jest.fn(),
    hovered: true,
    onHover: jest.fn(),
    onEndHover: jest.fn(),
    drawFocus: jest.fn(),
    ...overrides,
  }
}
function range() {
  return screen.UNSAFE_root.findAllByType('input')[0]
}

test('range preserves numeric values, exponential volume curve and mute callback order', () => {
  const order: string[] = []
  const changeMuted = jest.fn<void, [boolean | ((prev: boolean) => boolean)]>(
    () => order.push('mute'),
  )
  const props = volumeFixture({
    changeMuted,
    drawFocus: () => order.push('focus'),
  })
  const {rerender} = render(<VolumeControl {...props} />, {wrapper: Wrapper})
  expect(range().props).toMatchObject({
    type: 'range',
    min: 0,
    max: 100,
    value: 100,
    orient: 'vertical',
    'aria-label': 'Volume',
    style: {height: '100%'},
  })
  fireEvent(range(), 'change', {target: {value: '50'}})
  expect(volumeState[0]).toBe(0.0625)
  expect(changeMuted).toHaveBeenLastCalledWith(false)
  expect(order).toEqual(['focus', 'mute'])
  expect(range().props.value).toBe(50)
  fireEvent(range(), 'change', {target: {value: '0'}})
  expect(volumeState[0]).toBe(0)
  expect(changeMuted).toHaveBeenLastCalledWith(true)
  fireEvent.press(screen.getByRole('button', {name: 'Unmute'}))
  expect(volumeState[0]).toBe(1)
  expect(changeMuted).toHaveBeenLastCalledWith(false)
  expect(order).toEqual(['focus', 'mute', 'focus', 'mute', 'focus', 'mute'])
  fireEvent.press(screen.getByRole('button', {name: 'Mute'}))
  const update = changeMuted.mock.lastCall?.[0]
  expect(typeof update).toBe('function')
  if (typeof update === 'function')
    expect([update(true), update(false)]).toEqual([false, true])
  rerender(<VolumeControl {...props} muted />)
  expect(range().props.value).toBe(0)
})

test('volume overlay follows hover/touch and retains the old Safari orient/style', () => {
  const props = volumeFixture()
  mockSafari = true
  const {rerender} = render(<VolumeControl {...props} />, {wrapper: Wrapper})
  expect(range().props).toMatchObject({
    style: {height: 92, minHeight: '100%'},
    orient: 'vertical',
  })
  rerender(<VolumeControl {...props} hovered={false} />)
  expect(screen.UNSAFE_root.findAllByType('input')).toHaveLength(0)
  mockTouch = true
  rerender(<VolumeControl {...props} />)
  expect(screen.UNSAFE_root.findAllByType('input')).toHaveLength(0)
  expect(screen.getByRole('button', {name: 'Mute'})).toBeTruthy()
})

function scrubberFixture(overrides?: Partial<ScrubberProps>): ScrubberProps {
  return {
    duration: 60,
    currentTime: 10,
    onSeek: jest.fn(),
    onSeekEnd: jest.fn(),
    onSeekStart: jest.fn(),
    seekLeft: jest.fn(),
    seekRight: jest.fn(),
    togglePlayPause: jest.fn(),
    drawFocus: jest.fn(),
    ...overrides,
  }
}
function slider() {
  return screen.UNSAFE_root.findAllByProps({role: 'slider'})[0]
}

test('scrubber duration threshold, accessible values and translated text preserve the original', () => {
  const props = scrubberFixture()
  const {rerender, unmount} = render(<Scrubber {...props} duration={2.99} />, {
    wrapper: Localized,
  })
  expect(screen.queryByTestId('scrubber')).toBeNull()
  rerender(<Scrubber {...props} />)
  expect(screen.getByTestId('scrubber')).toBeTruthy()
  expect(slider().props).toMatchObject({
    'aria-valuenow': 10,
    'aria-valuemin': 0,
    'aria-valuemax': 60,
    'aria-valuetext': '0:10 of 1:00',
    role: 'slider',
    tabIndex: 0,
  })
  expect(slider().props['aria-label']).toMatch(/Seek slider/)
  expect(slider().props.style).toMatchObject({
    left: 'calc(16.666666666666664% - 8px)',
    pointerEvents: 'none',
  })
  act(() => local.activate('de'))
  expect(slider().props['aria-valuetext']).toBe('0:10 von 1:00')
  // The actual device flag is a module constant; mount a separate device case.
  unmount()
  mockTouch = true
  render(<Scrubber {...props} currentTime={30} />, {wrapper: Localized})
  expect(slider().props['aria-valuenow']).toBe(30)
  expect(slider().props).toMatchObject({style: {left: 'calc(50% - 8px)'}})
  expect(screen.getByTestId('scrubber').props).toMatchObject({
    style: expect.arrayContaining([{height: 32, width: '100%'}]),
  })
})
