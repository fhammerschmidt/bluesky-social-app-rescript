import {type ComponentProps, type PropsWithChildren} from 'react'
import {
  Pressable as MockPressable,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEventAsync, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {boostInterests, InterestTabs} from '../InterestTabs'

type TabProps = ComponentProps<
  NonNullable<ComponentProps<typeof InterestTabs>['TabComponent']>
>
type Callbacks = {
  onLayout: (evt: {nativeEvent: {layout: {width: number}}}) => void
  onContentSizeChange: (width: number, height: number) => void
  onScroll: (evt: {nativeEvent: {contentOffset: {x: number}}}) => void
}
type ButtonProps = PropsWithChildren<
  Record<string, unknown> & {
    label: string
    onPress: () => void
    onPressIn?: () => void
    onPressOut?: () => void
    children?:
      | React.ReactNode
      | ((state: {
          hovered: boolean
          pressed: boolean
          focused: boolean
        }) => React.ReactNode)
  }
>
type ScrollTarget = {
  scrollTo: (options: {x: number; animated: boolean}) => void
}
type MockScrollProps = Callbacks &
  PropsWithChildren<Record<string, unknown>> & {
    ref?: import('react').Ref<ScrollTarget>
  }
let mockWeb = true
const mockEvents: unknown[][] = []
const mockScrollTo = jest.fn((options: {x: number; animated: boolean}) => {
  mockEvents.push(['scroll', options])
})
const mockScroll = jest.fn((_props: MockScrollProps) => {})
const mockTab = jest.fn((_props: TabProps) => {})
const mockButton = jest.fn((_props: ButtonProps) => {})
const mockSelect = jest.fn((name: string) => {
  mockEvents.push(['select', name])
})
const mockTarget = {scrollTo: mockScrollTo}
const mockTheme = {
  atoms: {
    bg: {backgroundColor: '#010203'},
    bg_contrast_25: {backgroundColor: '#eee'},
    border_contrast_medium: {borderColor: '#bbb'},
    border_contrast_low: {borderColor: '#ccc'},
    text: {color: '#111'},
    text_contrast_medium: {color: '#444'},
  },
  palette: {primary_300: '#f00', primary_25: '#fefefe'},
}
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('#/alf', () => ({
  atoms: new Proxy({}, {get: (_target, key) => ({atom: String(key)})}),
  tokens: {space: {lg: 16}},
  useTheme: () => mockTheme,
  web: (style: unknown) => (mockWeb ? style : undefined),
}))
jest.mock('#/view/com/pager/DraggableScrollView', () => {
  const React = jest.requireActual<typeof import('react')>('react')
  function MockDraggableScrollView(props: MockScrollProps) {
    'use no memo'
    React.useImperativeHandle(props.ref, () => mockTarget, [])
    mockScroll(props)
    return <MockView testID="scroll">{props.children}</MockView>
  }
  return {DraggableScrollView: MockDraggableScrollView}
})
jest.mock('#/view/shell/BlockDrawerGesture', () => ({
  BlockDrawerGesture: ({children}: PropsWithChildren) => (
    <MockView>{children}</MockView>
  ),
}))
jest.mock('#/components/Typography', () => ({
  Text: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
}))
jest.mock('#/components/icons/SvgIconArrow', () => ({
  ArrowLeft_Stroke2_Corner0_Rounded: () => null,
  ArrowRight_Stroke2_Corner0_Rounded: () => null,
}))
jest.mock('#/components/Button', () => ({
  Button: (props: ButtonProps) => {
    mockButton(props)
    const child =
      typeof props.children === 'function'
        ? props.children({hovered: false, pressed: false, focused: false})
        : props.children
    return (
      <MockPressable
        accessibilityRole="button"
        accessibilityLabel={props.label}
        accessibilityHint=""
        onPress={props.onPress}>
        {child}
      </MockPressable>
    )
  },
  ButtonIcon: () => null,
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function Wrapper({children}: PropsWithChildren) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
function CustomTab(props: TabProps) {
  mockTab(props)
  return <MockText>{props.interestsDisplayName}</MockText>
}
const interests = ['art', 'books', 'music']
const names = {art: 'Art', books: 'Books', music: 'Music'}
const base = {
  onSelectTab: mockSelect,
  interests,
  selectedInterest: 'books',
  interestsDisplayNames: names,
  TabComponent: CustomTab,
  gutterWidth: 10,
}
function scrollProps() {
  const props = mockScroll.mock.calls.at(-1)?.[0]
  if (!props) throw new Error('Expected scroll props')
  return props
}
function tabProps(index: number) {
  const props = mockTab.mock.calls
    .filter(args => args[0].index === index)
    .at(-1)?.[0]
  if (!props) throw new Error('Expected tab props')
  return props
}
function buttonProps(label: string) {
  const props = mockButton.mock.calls
    .filter(args => args[0].label === label)
    .at(-1)?.[0]
  if (!props) throw new Error('Expected button props')
  return props
}
const layout = (total: number, content: number, x: number) =>
  act(() => {
    const props = scrollProps()
    props.onLayout({nativeEvent: {layout: {width: total}}})
    props.onContentSizeChange(content, 0)
    props.onScroll({nativeEvent: {contentOffset: {x}}})
  })
beforeEach(() => {
  jest.clearAllMocks()
  mockEvents.length = 0
  mockWeb = true
  i18n.activate('en')
})
afterEach(() => {
  jest.restoreAllMocks()
  jest.useRealTimers()
})

test('out-of-order sparse measurements establish offsets once and center selection', async () => {
  const screen = await renderAsync(<InterestTabs {...base} />, {
    wrapper: Wrapper,
  })
  expect(scrollProps().contentContainerStyle).toStrictEqual([
    {atom: 'gap_sm'},
    {paddingHorizontal: 10},
    undefined,
  ])
  expect(tabProps(1).active).toBe(true)
  expect(tabProps(0).active).toBe(false)
  expect(scrollProps().snapToOffsets).toBeUndefined()
  layout(100, 300, 0)
  act(() => {
    tabProps(2).onLayout(2, 220, 40)
  })
  expect(scrollProps().snapToOffsets).toBeUndefined()
  act(() => {
    tabProps(0).onLayout(0, 10, 40)
  })
  expect(scrollProps().snapToOffsets).toBeUndefined()
  expect(mockScrollTo).not.toHaveBeenCalled()
  act(() => {
    tabProps(1).onLayout(1, 130, 40)
  })
  expect(scrollProps().snapToOffsets).toStrictEqual([0, 120, 210])
  expect(mockEvents).toEqual([['scroll', {x: 100, animated: true}]])
  act(() => {
    tabProps(1).onLayout(1, 500, 40)
  })
  expect(scrollProps().snapToOffsets).toStrictEqual([0, 120, 210])
  act(() => {
    tabProps(2).onSelectTab(2)
  })
  expect(mockEvents.slice(-2)).toEqual([
    ['select', 'music'],
    ['scroll', {x: 190, animated: true}],
  ])
  await screen.rerenderAsync(
    <InterestTabs {...base} selectedInterest="music" disabled />,
  )
  expect(tabProps(2).active).toBe(false)
  expect(mockEvents).toHaveLength(3)
})

test('web arrows clamp jumps and ceil right boundary, native arrows remain absent', async () => {
  const screen = await renderAsync(<InterestTabs {...base} />, {
    wrapper: Wrapper,
  })
  layout(100, 500, 150)
  await fireEventAsync.press(screen.getByRole('button', {name: 'Scroll left'}))
  await fireEventAsync.press(screen.getByRole('button', {name: 'Scroll right'}))
  expect(mockEvents).toEqual([
    ['scroll', {x: 0, animated: true}],
    ['scroll', {x: 350, animated: true}],
  ])
  layout(100, 500, 399.1)
  expect(screen.queryByRole('button', {name: 'Scroll right'})).toBeNull()
  expect(screen.getByRole('button', {name: 'Scroll left'})).toBeTruthy()
  await screen.unmountAsync()
  mockWeb = false
  const native = await renderAsync(<InterestTabs {...base} />, {
    wrapper: Wrapper,
  })
  layout(100, 500, 150)
  expect(native.queryByRole('button', {name: 'Scroll left'})).toBeNull()
  expect(native.queryByRole('button', {name: 'Scroll right'})).toBeNull()
})

test('500ms hold, 3px RAF steps, release cancellation and 100ms press guard', async () => {
  const screen = await renderAsync(<InterestTabs {...base} />, {
    wrapper: Wrapper,
  })
  layout(100, 500, 100)
  jest.useFakeTimers()
  const frames = new Map<number, FrameRequestCallback>()
  let next = 1
  const start = jest
    .spyOn(globalThis, 'requestAnimationFrame')
    .mockImplementation(callback => {
      const id = next++
      frames.set(id, callback)
      return id
    })
  const cancel = jest
    .spyOn(globalThis, 'cancelAnimationFrame')
    .mockImplementation(id => {
      if (typeof id === 'number') frames.delete(id)
    })
  expect(start).not.toHaveBeenCalled()
  act(() => {
    buttonProps('Scroll right').onPressIn?.()
  })
  act(() => {
    jest.advanceTimersByTime(499)
  })
  expect(mockScrollTo).not.toHaveBeenCalled()
  act(() => {
    jest.advanceTimersByTime(1)
  })
  expect(mockEvents).toEqual([['scroll', {x: 103, animated: false}]])
  expect(start).toHaveBeenCalledTimes(1)
  act(() => {
    const cb = frames.get(1)
    frames.delete(1)
    cb?.(16)
  })
  expect(mockEvents.at(-1)).toEqual(['scroll', {x: 106, animated: false}])
  expect(start).toHaveBeenCalledTimes(2)
  act(() => {
    buttonProps('Scroll right').onPressOut?.()
  })
  expect(cancel).toHaveBeenLastCalledWith(2)
  expect(frames.size).toBe(0)
  act(() => {
    buttonProps('Scroll right').onPress()
  })
  expect(mockEvents).toHaveLength(2)
  act(() => {
    jest.advanceTimersByTime(99)
    buttonProps('Scroll right').onPress()
  })
  expect(mockEvents).toHaveLength(2)
  act(() => {
    jest.advanceTimersByTime(1)
    buttonProps('Scroll right').onPress()
  })
  expect(mockEvents.at(-1)).toEqual(['scroll', {x: 300, animated: true}])
  act(() => {
    buttonProps('Scroll right').onPressIn?.()
    jest.advanceTimersByTime(500)
  })
  expect(frames.size).toBe(1)
  const before = mockEvents.length
  await screen.unmountAsync()
  expect(frames.size).toBe(0)
  act(() => {
    jest.advanceTimersByTime(1000)
  })
  expect(mockEvents).toHaveLength(before)
})

test('hold at edge stops requesting frames and short press retains jump', async () => {
  await renderAsync(<InterestTabs {...base} />, {wrapper: Wrapper})
  layout(100, 500, 398)
  jest.useFakeTimers()
  const start = jest.spyOn(globalThis, 'requestAnimationFrame')
  act(() => {
    buttonProps('Scroll right').onPressIn?.()
    jest.advanceTimersByTime(500)
  })
  expect(mockEvents).toEqual([['scroll', {x: 400, animated: false}]])
  expect(start).not.toHaveBeenCalled()
  act(() => {
    buttonProps('Scroll right').onPressOut?.()
    jest.advanceTimersByTime(100)
  })
  layout(100, 500, 200)
  act(() => {
    buttonProps('Scroll left').onPressIn?.()
    jest.advanceTimersByTime(100)
    buttonProps('Scroll left').onPressOut?.()
    buttonProps('Scroll left').onPress()
  })
  expect(mockEvents.at(-1)).toEqual(['scroll', {x: 0, animated: true}])
  act(() => {
    jest.advanceTimersByTime(1000)
  })
  expect(mockEvents).toHaveLength(2)
})

test('default tab accessibility messages and native comparator ties', async () => {
  const screen = await renderAsync(
    <InterestTabs
      onSelectTab={mockSelect}
      interests={interests}
      selectedInterest="art"
      interestsDisplayNames={names}
    />,
    {wrapper: Wrapper},
  )
  expect(
    screen.getByRole('button', {name: '"Art" category (active)'}),
  ).toBeTruthy()
  expect(
    screen.getByRole('button', {name: 'Select "Books" category'}),
  ).toBeTruthy()
  expect(scrollProps().contentContainerStyle).toStrictEqual([
    {atom: 'gap_sm'},
    {paddingHorizontal: 16},
    undefined,
  ])
  await fireEventAsync.press(
    screen.getByRole('button', {name: 'Select "Books" category'}),
  )
  expect(mockSelect).toHaveBeenLastCalledWith('books')
  act(() => {
    i18n.activate('de')
  })
  expect(
    screen.getByRole('button', {name: 'Kategorie „Art“ (aktiv)'}),
  ).toBeTruthy()
  expect(
    screen.getByRole('button', {name: 'Kategorie „Books“ auswählen'}),
  ).toBeTruthy()
  expect(boostInterests(['b', 'a'])('x', 'y')).toBeNaN()
  expect(boostInterests(['b', 'a'])('b', 'x')).toBe(-Infinity)
  expect(['x', 'a', 'b', 'y'].sort(boostInterests(['b', 'a']))).toEqual([
    'b',
    'a',
    'x',
    'y',
  ])
  expect(boostInterests()('a', 'b')).toBeNaN()
})
