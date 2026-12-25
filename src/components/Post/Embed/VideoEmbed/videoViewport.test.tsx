import {Text, type useWindowDimensions} from 'react-native'
import {act, render, renderHook, screen} from '@testing-library/react-native'

import {Provider, useActiveVideoWeb} from './ActiveVideoWebContext'
import {OnlyNearScreen, ViewportObserver} from './VideoViewport'

let mockWeb = true
let mockNative = false
let mockFullscreen = false
let windowHeight = 1000
jest.mock('react-native', () => {
  const actual =
    jest.requireActual<typeof import('react-native')>('react-native')
  const {createElement} = jest.requireActual<typeof import('react')>('react')
  return Object.defineProperties(
    {},
    {
      ...Object.getOwnPropertyDescriptors(actual),
      View: {
        enumerable: true,
        value: (props: Record<string, unknown>) => createElement('div', props),
      },
    },
  )
})
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/components/hooks/useFullscreen', () => ({
  useFullscreen: () => [mockFullscreen],
}))
jest.mock('#/alf', () => ({
  atoms: {flex_1: {flex: 1}, flex_row: {flexDirection: 'row'}},
}))

const descriptors = new Map<string, PropertyDescriptor | undefined>()
function install(name: string, value: unknown) {
  descriptors.set(name, Object.getOwnPropertyDescriptor(globalThis, name))
  Object.defineProperty(globalThis, name, {
    configurable: true,
    writable: true,
    value,
  })
}

beforeEach(() => {
  mockWeb = true
  mockNative = false
  mockFullscreen = false
  windowHeight = 1000
  jest
    .spyOn(require('react-native'), 'useWindowDimensions')
    .mockImplementation((): ReturnType<typeof useWindowDimensions> => ({
      width: 800,
      height: windowHeight,
      scale: 1,
      fontScale: 1,
    }))
})
afterEach(() => {
  jest.restoreAllMocks()
  for (const [name, descriptor] of descriptors) {
    if (descriptor) Object.defineProperty(globalThis, name, descriptor)
    else Reflect.deleteProperty(globalThis, name)
  }
  descriptors.clear()
})

function activePair() {
  return renderHook(
    () => ({first: useActiveVideoWeb(), second: useActiveVideoWeb()}),
    {wrapper: Provider},
  )
}

test('chooses closest view, updates current position, and keeps first arrival on ties', () => {
  const {result} = activePair()
  expect(result.current.first.currentActiveView).toBeNull()
  const firstSet = result.current.first.setActive
  const firstSend = result.current.first.sendPosition
  act(() => result.current.first.sendPosition(500))
  const firstId = result.current.first.currentActiveView
  expect(typeof firstId).toBe('string')
  expect(result.current.first.active).toBe(true)
  expect(result.current.second.currentActiveView).toBe(firstId)
  act(() => result.current.second.sendPosition(300))
  expect(result.current.first.active).toBe(true)
  act(() => result.current.second.sendPosition(390))
  expect(result.current.second.active).toBe(true)
  expect(result.current.second.currentActiveView).not.toBe(firstId)
  act(() => result.current.second.sendPosition(900))
  act(() => result.current.first.sendPosition(410))
  expect(result.current.first.active).toBe(true)
  expect(result.current.first.setActive).toBe(firstSet)
  expect(result.current.first.sendPosition).toBe(firstSend)
})

test('manual selection resists a closer view until it leaves the strict viewport bounds', () => {
  const {result} = activePair()
  act(() => result.current.first.setActive())
  act(() => result.current.second.sendPosition(400))
  expect(result.current.first.active).toBe(true)
  act(() => result.current.first.sendPosition(0))
  act(() => result.current.second.sendPosition(400))
  expect(result.current.second.active).toBe(true)
  act(() => result.current.first.setActive())
  act(() => result.current.first.sendPosition(1000))
  act(() => result.current.second.sendPosition(400))
  expect(result.current.second.active).toBe(true)
  act(() => result.current.second.sendPosition(NaN))
  act(() => result.current.first.sendPosition(400))
  expect(result.current.second.active).toBe(true)
})

test('height changes update retained callback dependencies and native reports are ignored', () => {
  const {result, rerender} = activePair()
  act(() => result.current.first.sendPosition(350))
  const firstSend = result.current.first.sendPosition
  mockNative = true
  act(() => result.current.second.sendPosition(400))
  expect(result.current.first.active).toBe(true)
  mockNative = false
  windowHeight = 1500
  // Change provider state to render it and read the new window dimensions.
  act(() => result.current.second.setActive())
  rerender({})
  expect(result.current.first.sendPosition).not.toBe(firstSend)
  act(() => result.current.second.sendPosition(1500))
  act(() => result.current.first.sendPosition(600))
  expect(result.current.first.active).toBe(true)
})

test('context boundaries throw the original messages', () => {
  expect(() => renderHook(useActiveVideoWeb)).toThrow(
    'useActiveVideoWeb must be used within a ActiveVideoWebProvider',
  )
  mockWeb = false
  expect(() => renderHook(useActiveVideoWeb, {wrapper: Provider})).toThrow(
    'ActiveVideoWebContext may only be used on web.',
  )
})

type Entry = {
  isIntersecting: boolean
  boundingClientRect: {y: number; height: number}
}
class Observer {
  static instances: Observer[] = []
  constructor(
    readonly callback: (entries: Entry[]) => void,
    readonly options: IntersectionObserverInit,
  ) {
    Observer.instances.push(this)
  }
  observe = jest.fn()
  disconnect = jest.fn()
  emit(entries: Entry[]) {
    act(() => this.callback(entries))
  }
}
function viewportFixture(initialActive = false) {
  Observer.instances = []
  const addDocument = jest.fn<
    void,
    [string, () => void, AddEventListenerOptions]
  >()
  const removeDocument = jest.fn<
    void,
    [string, () => void, EventListenerOptions]
  >()
  const addWindow = jest.fn<
    void,
    [string, () => void, AddEventListenerOptions]
  >()
  const removeWindow = jest.fn<void, [string, () => void]>()
  const request = jest.fn<number, [() => void]>().mockReturnValue(7)
  const cancel = jest.fn()
  install('IntersectionObserver', Observer)
  install('document', {
    addEventListener: addDocument,
    removeEventListener: removeDocument,
  })
  install('addEventListener', addWindow)
  install('removeEventListener', removeWindow)
  install('requestAnimationFrame', request)
  install('cancelAnimationFrame', cancel)
  const sendPosition = jest.fn()
  const element = {
    getBoundingClientRect: jest.fn(() => ({y: 200, height: 100})),
  }
  const child = (
    <OnlyNearScreen>
      <Text testID="player">player</Text>
    </OnlyNearScreen>
  )
  const view = render(
    <ViewportObserver
      sendPosition={sendPosition}
      isAnyViewActive={initialActive}>
      {child}
    </ViewportObserver>,
    {createNodeMock: () => element},
  )
  return {
    view,
    child,
    sendPosition,
    element,
    addDocument,
    removeDocument,
    addWindow,
    removeWindow,
    request,
    cancel,
    observer: Observer.instances[0],
  }
}

test('look-ahead observer gates playback, reports exact centre, and removes capture listeners', () => {
  const f = viewportFixture()
  expect(f.sendPosition.mock.calls).toEqual([[250]])
  expect(f.observer.options).toStrictEqual({rootMargin: '50% 0px'})
  expect(f.observer.observe).toHaveBeenCalledWith(f.element)
  expect(screen.queryByTestId('player')).toBeNull()
  f.observer.emit([])
  expect(f.sendPosition).toHaveBeenCalledTimes(1)
  f.observer.emit([
    {isIntersecting: true, boundingClientRect: {y: 20, height: 50}},
  ])
  expect(screen.getByTestId('player')).toBeTruthy()
  expect(f.sendPosition.mock.calls).toEqual([[250], [45]])
  const schedule = f.addDocument.mock.calls[0][1]
  expect(f.addDocument.mock.calls[0]).toEqual([
    'scroll',
    schedule,
    {capture: true, passive: true},
  ])
  expect(f.addWindow.mock.calls[0]).toEqual([
    'resize',
    schedule,
    {passive: true},
  ])
  act(() => {
    schedule()
    schedule()
  })
  expect(f.request).toHaveBeenCalledTimes(1)
  f.element.getBoundingClientRect.mockReturnValue({y: 90, height: 70})
  act(() => f.request.mock.calls[0][0]())
  expect(f.sendPosition).toHaveBeenLastCalledWith(125)
  act(() => schedule())
  expect(f.request).toHaveBeenCalledTimes(2)
  f.observer.emit([
    {isIntersecting: false, boundingClientRect: {y: -500, height: 100}},
  ])
  expect(screen.queryByTestId('player')).toBeNull()
  expect(f.sendPosition).toHaveBeenLastCalledWith(-450)
  expect(f.removeDocument.mock.calls[0]).toEqual([
    'scroll',
    schedule,
    {capture: true},
  ])
  expect(f.removeWindow.mock.calls[0]).toEqual(['resize', schedule])
  expect(f.cancel).toHaveBeenCalledWith(7)
  f.view.unmount()
  expect(f.observer.disconnect).toHaveBeenCalledTimes(1)
})

test('fullscreen preserves near-screen mount, disconnects, and restarts observation', () => {
  const f = viewportFixture(true)
  expect(f.sendPosition).not.toHaveBeenCalled()
  f.observer.emit([
    {isIntersecting: true, boundingClientRect: {y: 40, height: 80}},
  ])
  expect(screen.getByTestId('player')).toBeTruthy()
  mockFullscreen = true
  f.view.rerender(
    <ViewportObserver sendPosition={f.sendPosition} isAnyViewActive>
      {f.child}
    </ViewportObserver>,
  )
  expect(f.observer.disconnect).toHaveBeenCalledTimes(1)
  expect(f.removeDocument).toHaveBeenCalledTimes(1)
  expect(screen.getByTestId('player')).toBeTruthy()
  mockFullscreen = false
  f.view.rerender(
    <ViewportObserver sendPosition={f.sendPosition} isAnyViewActive={false}>
      {f.child}
    </ViewportObserver>,
  )
  expect(Observer.instances).toHaveLength(2)
  expect(Observer.instances[1].observe).toHaveBeenCalledWith(f.element)
  expect(f.sendPosition).toHaveBeenLastCalledWith(250)
  f.view.unmount()
  expect(Observer.instances[1].disconnect).toHaveBeenCalledTimes(1)
})
