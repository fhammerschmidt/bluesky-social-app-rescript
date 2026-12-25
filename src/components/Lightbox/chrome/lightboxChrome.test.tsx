import {type ReactElement} from 'react'
import {Pressable, type PressableProps, StyleSheet, View} from 'react-native'
import {BlurView} from 'expo-blur'
import {render} from '@testing-library/react-native'

import {HITSLOP_10, HITSLOP_20} from '#/lib/constants'
import {type Props as IconProps} from '#/components/icons/common'
import * as NativeButton from './CircleChromeButton'
import * as NativeDots from './PagerDots'

const WebButton = jest.requireActual<typeof NativeButton>(
  './CircleChromeButton.web.res.js',
)
const WebDots = jest.requireActual<typeof NativeDots>('./PagerDots.web.res.js')

// Keep the React Compiler's actual hook dispatcher active while observing the
// element returned by each component, before RN host prop normalization.
function capture<T>(call: () => T): T {
  const result: T[] = []
  function Probe() {
    result.push(call())
    return null
  }
  const {unmount} = render(<Probe />)
  unmount()
  return result[0]
}

const icon = (_props: IconProps) => null
const cases = [
  {
    platform: 'native',
    Button: NativeButton.CircleChromeButton,
    Dots: NativeDots.PagerDots,
    outer: 32,
    radius: 16,
    iconSize: 18,
    hitSlop: HITSLOP_20,
    blur: true,
  },
  {
    platform: 'web',
    Button: WebButton.CircleChromeButton,
    Dots: WebDots.PagerDots,
    outer: 44,
    radius: 24,
    iconSize: 24,
    hitSlop: HITSLOP_10,
    blur: false,
  },
]

describe.each(cases)(
  '$platform lightbox chrome',
  ({Button, Dots, outer, radius, iconSize, hitSlop, blur}) => {
    it('forwards press props unchanged while fixed chrome takes precedence', () => {
      const onPress = jest.fn()
      const onLongPress = jest.fn()
      const iconStyle = {transform: [{rotate: '90deg'}]}
      const element = capture(() =>
        Button({
          icon,
          iconStyle,
          label: 'Close',
          onPress,
          onLongPress,
          testID: 'close',
          accessible: false,
          disabled: true,
          hitSlop: 3,
        }),
      )
      const props = element.props as PressableProps & {
        children: ReactElement<{
          style: object
          children: ReactElement<IconProps>
          intensity?: number
          tint?: string
        }>
      }
      expect(element.type).toBe(Pressable)
      expect(props).toMatchObject({
        accessibilityRole: 'button',
        accessibilityLabel: 'Close',
        accessibilityHint: '',
        testID: 'close',
        accessible: false,
        disabled: true,
        hitSlop,
      })
      expect(props.onPress).toBe(onPress)
      expect(props.onLongPress).toBe(onLongPress)
      expect(props.children.type).toBe(blur ? BlurView : View)
      expect(props.children.props.children.type).toBe(icon)
      expect(props.children.props.children.props).toEqual({
        width: iconSize,
        fill: '#fff',
        style: iconStyle,
      })
      if (blur)
        expect(props.children.props).toMatchObject({
          intensity: 20,
          tint: 'dark',
        })
      const style = props.style as (state: {pressed: boolean}) => object
      expect(StyleSheet.flatten(style({pressed: false}))).toMatchObject({
        width: outer,
        height: outer,
        borderRadius: radius,
        overflow: 'hidden',
      })
      expect(StyleSheet.flatten(style({pressed: true}))).toMatchObject({
        opacity: 0.85,
      })
    })
    it('keeps the chrome style callback stable when the label changes', () => {
      const styles: PressableProps['style'][] = []
      function Probe({label}: {label: string}) {
        const element = Button({icon, label})
        styles.push((element.props as PressableProps).style)
        return null
      }
      const {rerender} = render(<Probe label="First" />)
      rerender(<Probe label="Second" />)
      expect(styles).toHaveLength(2)
      expect(styles[1]).toBe(styles[0])
    })

    it('reads excluded props once and retains native getter/rest order', () => {
      const order: string[] = []
      const marker = jest.fn()
      const props = {
        get icon() {
          order.push('icon')
          return icon
        },
        get iconStyle() {
          order.push('iconStyle')
          return undefined
        },
        get label() {
          order.push('label')
          return 'Close'
        },
        get onPress() {
          order.push('onPress')
          return marker
        },
        get testID() {
          order.push('testID')
          return undefined
        },
        get disabled() {
          order.push('disabled')
          return true
        },
      }
      const result = capture(() => Button(props))
      expect(order).toEqual([
        'icon',
        'iconStyle',
        'label',
        'onPress',
        'testID',
        'disabled',
      ])
      expect(result.props).toMatchObject({disabled: true, onPress: marker})
    })
    it.each([0, 1, -1])('renders no dots for count %s', count =>
      expect(capture(() => Dots({count, activeIndex: 0}))).toBeNull(),
    )
    it.each([2, 3, 2.8, NaN])(
      'uses native iterable length and exact active styles for %s',
      count => {
        const element = capture(() =>
          Dots({count, activeIndex: 1}),
        ) as ReactElement<{
          children: ReactElement<{children: ReactElement[]}> | ReactElement[]
        }>
        expect(element.type).toBe(View)
        const children = blur
          ? (element.props.children as ReactElement<{children: ReactElement[]}>)
              .props.children
          : (element.props.children as ReactElement[])
        if (blur)
          expect((element.props.children as ReactElement).type).toBe(BlurView)
        expect(children).toHaveLength(
          Number.isNaN(count) ? 0 : Math.floor(count),
        )
        for (const [index, child] of children.entries()) {
          expect(child.key).toBe(String(index))
          expect(child.type).toBe(View)
          const style = StyleSheet.flatten(
            (child.props as {style: object}).style,
          )
          expect(style).toMatchObject(
            index === 1
              ? {width: 6, height: 6, borderRadius: 3, backgroundColor: '#fff'}
              : {
                  width: 4,
                  height: 4,
                  borderRadius: 2,
                  backgroundColor: 'rgba(255, 255, 255, 0.4)',
                },
          )
        }
      },
    )
    it('reads both props even if there is no dot to render', () => {
      const order: string[] = []
      expect(
        capture(() =>
          Dots({
            get count() {
              order.push('count')
              return 1
            },
            get activeIndex() {
              order.push('activeIndex')
              return 0
            },
          }),
        ),
      ).toBeNull()
      expect(order).toEqual(['count', 'activeIndex'])
    })
  },
)
