import {createElement as mockCreateElement, type ReactNode} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render} from '@testing-library/react-native'

import {ComposerPrompt} from './ComposerPrompt'

let mockNative = true
let mockProfile: unknown
const mockTheme = {atoms: {text_contrast_medium: {color: 'medium'}}}
const mockTrace: unknown[][] = []
const mockAvatar = jest.fn((_props: Record<string, unknown>) => {})
const mockHover = jest.fn((_props: Record<string, unknown>) => {})
type PressProps = {
  onPress: () => void
  accessibilityRole?: string
  accessibilityLabel: string
  accessibilityHint: string
  onPointerEnter: () => void
  onPointerLeave: () => void
  style: (state: {pressed: boolean}) => unknown
  children: ReactNode
}
type MediaProps = {
  onOpenComposer: (options: Record<PropertyKey, unknown>) => void
  onShortcutPress: (shortcut: 'camera' | 'gallery') => void
}
let mockPressProps: PressProps | undefined
let mockMediaProps: MediaProps | undefined
let mockMediaRenders = 0
const mockAnalytics = {
  metric: (name: string, props: unknown) =>
    mockTrace.push(['metric', name, props]),
}
const mockComposer = {
  get openComposer() {
    mockTrace.push(['composer-read'])
    return mockOpenComposer
  },
}
function mockOpenComposer(
  this: unknown,
  options: Record<PropertyKey, unknown>,
) {
  mockTrace.push(['compose', options, this === mockComposer])
  return 87
}

jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_, key) => ({[String(key)]: true})}),
  useTheme: () => mockTheme,
  native: (style: unknown) => (mockNative ? style : undefined),
  web: (style: unknown) => (mockNative ? undefined : style),
}))
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/lib/hooks/useOpenComposer', () => ({
  useOpenComposer: () => mockComposer,
}))
jest.mock('#/state/queries/useCurrentAccountProfile', () => ({
  useCurrentAccountProfile: () => mockProfile,
}))
jest.mock('#/view/com/util/UserAvatar', () => ({
  UserAvatar: (props: Record<string, unknown>) => {
    mockAvatar(props)
    return mockCreateElement(MockView, {testID: 'avatar'})
  },
}))
jest.mock('#/components/SubtleHover', () => {
  const Hover = (props: Record<string, unknown>) => {
    mockHover(props)
    return null
  }
  return {SubtleHover: Hover, make: Hover}
})
jest.mock('#/components/ComposerPromptMediaActions', () => {
  const Media = (props: MediaProps) => {
    mockMediaRenders++
    mockMediaProps = props
    return mockCreateElement(MockView, {testID: 'shortcuts'})
  }
  return {ComposerPromptMediaActions: Media, make: Media}
})
jest.mock('#/components/Typography', () => ({
  Text: ({children, style}: {children: ReactNode; style: object}) =>
    mockCreateElement(MockText, {style}, children),
}))
jest.mock('react-native', () => {
  const native =
    jest.requireActual<typeof import('react-native')>('react-native')
  return Object.defineProperties(
    {},
    {
      ...Object.getOwnPropertyDescriptors(native),
      Pressable: {
        enumerable: true,
        value: (props: PressProps) => {
          mockPressProps = props
          return mockCreateElement(
            native.View,
            {testID: 'prompt'},
            props.children,
          )
        },
      },
    },
  )
})
const i18n = setupI18n({
  locale: 'de',
  messages: {
    de: {'AIa/f7': 'Compose DE', ybdkEK: 'Hint DE', tmQ7o0: 'What DE'},
  },
})
const wrapper = ({children}: {children: ReactNode}) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
const reset = () => {
  mockTrace.length = 0
  mockAvatar.mockClear()
  mockHover.mockClear()
  mockPressProps = undefined
  mockMediaProps = undefined
  mockMediaRenders = 0
}
const pressProps = () => {
  if (!mockPressProps) throw Error('missing prompt')
  return mockPressProps
}
const mediaProps = () => {
  if (!mockMediaProps) throw Error('missing shortcuts')
  return mockMediaProps
}
const symbol = Symbol('extra')

test.each([true, false])(
  'prompt renders native=%s accessibility, hover, styles, and raw shortcuts',
  native => {
    mockNative = native
    const capture = (
      Component: typeof ComposerPrompt,
      associated: 'labeler' | 'user' | 'none' | 'missing',
    ) => {
      reset()
      mockProfile =
        associated === 'missing'
          ? undefined
          : {
              get avatar() {
                mockTrace.push(['avatar'])
                return 'avatar-url'
              },
              get associated() {
                mockTrace.push(['associated'])
                return associated === 'none'
                  ? undefined
                  : {
                      get labeler() {
                        mockTrace.push(['labeler'])
                        return associated === 'labeler'
                      },
                    }
              },
            }
      const screen = render(mockCreateElement(Component), {wrapper})
      if (associated === 'missing') {
        expect(screen.toJSON()).toBeNull()
        expect(mockTrace).toEqual([['composer-read']])
        screen.unmount()
        return null
      }
      expect(screen.getByText('What DE')).toBeTruthy()
      const props = pressProps()
      expect(props.accessibilityRole).toBe(native ? 'button' : undefined)
      expect(props.accessibilityLabel).toBe('Compose DE')
      expect(props.accessibilityHint).toBe('Hint DE')
      expect(Object.hasOwn(props, 'accessibilityRole')).toBe(true)
      const styles = [
        props.style({pressed: false}),
        props.style({pressed: true}),
      ]
      expect(styles).toEqual(
        [false, true].map(pressed => [
          {relative: true},
          {flex_row: true},
          {align_start: true},
          {paddingLeft: 18, paddingRight: 15},
          {py_md: true},
          native ? {paddingTop: 10, paddingBottom: 10} : undefined,
          native ? undefined : {cursor: 'pointer'},
          pressed ? (native ? undefined : {outline: 'none'}) : false,
        ]),
      )
      const avatar = mockAvatar.mock.calls[0][0]
      expect(avatar).toMatchObject({
        avatar: 'avatar-url',
        size: 42,
        type: associated === 'labeler' ? 'labeler' : 'user',
      })
      expect(mockTrace.filter(event => event[0] === 'composer-read')).toEqual([
        ['composer-read'],
      ])
      mockTrace.length = 0
      act(() => props.onPointerEnter())
      expect(mockHover.mock.calls.at(-1)?.[0].hover).toBe(true)
      act(() => pressProps().onPointerLeave())
      expect(mockHover.mock.calls.at(-1)?.[0].hover).toBe(false)
      pressProps().onPress()
      const media = mediaProps()
      let reads: string[] = []
      const raw = {
        get imageUris() {
          reads.push('images')
          return [{uri: 'x', width: 1, height: 2}]
        },
        get logContext() {
          reads.push('context')
          return 'Old'
        },
        [symbol]: 42,
      }
      media.onOpenComposer(raw)
      media.onShortcutPress('camera')
      media.onShortcutPress('gallery')
      const lastCompose = mockTrace.findLast(
        event => event[0] === 'compose',
      )?.[1] as Record<PropertyKey, unknown>
      expect(lastCompose[symbol]).toBe(42)
      expect(lastCompose.logContext).toBe('Fab')
      expect(Reflect.ownKeys(lastCompose)).toEqual([
        'imageUris',
        'logContext',
        symbol,
      ])
      expect(reads).toEqual(['images', 'context'])
      expect(
        mockTrace.filter(event => event[0] === 'metric').map(event => event[1]),
      ).toEqual([
        'composerPrompt:press',
        'composerPrompt:camera:press',
        'composerPrompt:gallery:press',
      ])
      expect(
        mockTrace
          .filter(event => event[0] === 'compose')
          .every(event => event[2] === false),
      ).toBe(true)
      expect(mockMediaRenders).toBe(1)
      screen.unmount()
    }
    for (const associated of ['missing', 'labeler', 'user', 'none'] as const)
      capture(ComposerPrompt, associated)
  },
)
