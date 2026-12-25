import {type ReactNode} from 'react'
import {
  type StyleProp,
  StyleSheet,
  Text,
  View,
  type ViewStyle,
} from 'react-native'
import {i18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {render, screen} from '@testing-library/react-native'

import {EventStopper} from '#/view/com/util/EventStopper'
import * as actualNumber from '#/screens/PostThread/components/ThreadItemPostNumber'
import {SubtleHover} from '#/components/SubtleHover'

type Platform = 'android' | 'ios' | 'web'
let mockPlatform: Platform
let mockTouch = false
let mockFontScale = 1
let mockTheme = 'light'
const mockAtoms = {
  flex_shrink_0: {flexShrink: 0},
  rounded_full: {borderRadius: 999},
  self_start: {alignSelf: 'flex-start'},
  py_2xs: {paddingTop: 2, paddingBottom: 2},
  text_xs: {fontSize: 12},
  leading_normal: {lineHeight: 1.5},
  font_medium: {fontWeight: '500'},
  absolute: {position: 'absolute'},
  inset_0: {top: 0, bottom: 0, left: 0, right: 0},
  pointer_events_none: {pointerEvents: 'none'},
  transition_opacity: {transitionProperty: 'opacity'},
}
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  ios: (value: unknown) => (mockPlatform === 'ios' ? value : undefined),
  web: (value: unknown) => (mockPlatform === 'web' ? value : undefined),
  platform: (values: Record<Platform, unknown>) => values[mockPlatform],
  useTheme: () => ({
    name: mockTheme,
    atoms: {
      bg_contrast_50: {backgroundColor: '#123456'},
      text_contrast_medium: {color: '#abcdef'},
    },
  }),
}))
jest.mock('#/alf/util/dimensions', () => ({
  useNativeFontScale: () => mockFontScale,
}))
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockPlatform !== 'web'
  },
  get IS_WEB() {
    return mockPlatform === 'web'
  },
  get IS_WEB_TOUCH_DEVICE() {
    return mockTouch
  },
}))
beforeEach(() => {
  mockPlatform = 'ios'
  mockTouch = false
  mockFontScale = 1
  mockTheme = 'light'
  i18n.loadAndActivate({locale: 'en', messages: {}})
})
function localized(children: ReactNode) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
describe('numbering', () => {
  const {
    ThreadItemPostNumber,
    useHasThreadItemPostNumber,
    POST_NUMBER_INLINE_OFFSET,
  } = actualNumber
  test('validates missing, bounds, NaN and fractional values without coercion', () => {
    expect(POST_NUMBER_INLINE_OFFSET).toBe(14)
    for (const [value, expected] of [
      [undefined, false],
      [{}, false],
      [{opThreadPostIndex: 1}, false],
      [{opThreadPostIndex: 0, opThreadPostCount: 2}, false],
      [{opThreadPostIndex: 3, opThreadPostCount: 2}, false],
      [{opThreadPostIndex: NaN, opThreadPostCount: 5}, false],
      [{opThreadPostIndex: 1.5, opThreadPostCount: 2.5}, true],
      [{opThreadPostIndex: Infinity, opThreadPostCount: Infinity}, true],
      [{opThreadPostIndex: 1, opThreadPostCount: 1}, true],
    ] as const)
      expect(useHasThreadItemPostNumber(value)).toBe(expected)
  })
  test('renders translated accessible numbering and exact native/web baselines', () => {
    const value = {opThreadPostIndex: 2, opThreadPostCount: 5}
    for (const [platform, fontScale, expected] of [
      ['android', 0.85, 2],
      ['android', 1, 4],
      ['android', 1.18, 6],
      ['android', 1.3, 8],
      ['android', 1.5, 10],
      ['android', 1.8, 12],
      ['android', 2.2, 14],
      ['ios', 1.3, 2 + 12 * 1.3 * 0.2412],
      ['web', 2, 18],
    ] as const) {
      mockPlatform = platform
      mockFontScale = fontScale
      const result = render(localized(<ThreadItemPostNumber value={value} />))
      const style = StyleSheet.flatten(
        screen.UNSAFE_getByType(View).props.style as StyleProp<ViewStyle>,
      )
      expect(style).toMatchObject(
        platform === 'web'
          ? {lineHeight: expected}
          : {transform: [{translateY: expected}]},
      )
      expect(screen.getByText('2/5')).toBeTruthy()
      expect(screen.getByLabelText('Post 2 of 5')).toBeTruthy()
      result.unmount()
    }
    const result = render(
      localized(<ThreadItemPostNumber value={value} inline={false} />),
    )
    expect(
      StyleSheet.flatten(screen.UNSAFE_getByType(View).props.style),
    ).toMatchObject({top: -2, marginBottom: -2, alignSelf: 'flex-start'})
    result.rerender(localized(<ThreadItemPostNumber value={undefined} />))
    expect(screen.queryByText('2/5')).toBeNull()
  })
})
describe('hover', () => {
  const Hover = SubtleHover
  test('retains native/web/touch gate and all theme opacity with Safari compositing style', () => {
    const rawStyle = {padding: 7}
    for (const theme of ['dark', 'dim', 'light']) {
      mockPlatform = 'web'
      mockTheme = theme
      const result = render(<Hover hover style={rawStyle} />)
      const style = screen.UNSAFE_getByType(View).props.style as unknown[]
      expect(style[5]).toBe(rawStyle)
      expect(style[6]).toEqual({willChange: 'opacity'})
      expect(style[7]).toEqual({
        opacity: theme === 'dark' ? 0.4 : theme === 'dim' ? 0.45 : 0.5,
      })
      result.unmount()
    }
    mockTouch = true
    const touch = render(<Hover hover />)
    expect(touch.toJSON()).toBeNull()
    touch.unmount()
    mockPlatform = 'ios'
    const native = render(<Hover hover />)
    expect(native.toJSON()).toBeNull()
    native.rerender(<Hover native hover={false} />)
    expect((screen.UNSAFE_getByType(View).props.style as unknown[])[7]).toEqual(
      {opacity: 0},
    )
  })
})
describe('propagation', () => {
  const Stopper = EventStopper
  type EventProps = {
    style: unknown
    onStartShouldSetResponder: (event: object) => boolean
    onTouchEnd: (event: object) => void
    onClick: (event: object) => void
    onKeyDown?: (event: object) => void
  }
  test('all three event handlers share one callback and preserve receiver/event gate', () => {
    const style = {padding: 9}
    const result = render(
      <Stopper style={style}>
        <Text>child</Text>
      </Stopper>,
    )
    let props = screen.UNSAFE_getByType(View).props as EventProps
    expect(props.style).toBe(style)
    expect(props.onStartShouldSetResponder({})).toBe(true)
    expect(props.onTouchEnd).toBe(props.onClick)
    expect(props.onKeyDown).toBe(props.onClick)
    const event = {
      stopPropagation: jest.fn(function (this: unknown) {
        expect(this).toBe(event)
        return 'ignored'
      }),
    }
    expect(props.onTouchEnd(event)).toBeUndefined()
    expect(props.onClick(event)).toBeUndefined()
    expect(props.onKeyDown?.(event)).toBeUndefined()
    expect(event.stopPropagation).toHaveBeenCalledTimes(3)
    expect(screen.getByText('child')).toBeTruthy()
    result.rerender(<Stopper onKeyDown={false} />)
    props = screen.UNSAFE_getByType(View).props as EventProps
    expect(props.onKeyDown).toBeUndefined()
    expect(props.onClick).toBe(props.onTouchEnd)
  })
})
