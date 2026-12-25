import {type AnimatedRef} from 'react-native-reanimated'
import {act, renderHook} from '@testing-library/react-native'

import {
  type Lightbox,
  Provider,
  useLightbox,
  useLightboxControls,
  useLightboxIsOpenSharedValue,
} from './lightboxState'
import {measureThumb} from './measureThumb'
import {type ImageSource} from './types'

const mockDisableScope = jest.fn<void, [string]>()
const mockEnableScope = jest.fn<void, [string]>()
const mockSet = jest.fn<void, [boolean]>()
const mockNanoid = jest.fn(() => 'new-id')
const mockShared = {set: mockSet}

jest.mock('#/lib/hotkeys', () => ({
  useHotkeysContext: () => ({
    disableScope: mockDisableScope,
    enableScope: mockEnableScope,
  }),
}))
jest.mock('react-native-reanimated', () => ({
  useSharedValue: () => mockShared,
}))
jest.mock('nanoid/non-secure', () => ({
  nanoid: () => mockNanoid(),
}))

beforeEach(() => {
  jest.clearAllMocks()
})

type Measure = (
  x: number,
  y: number,
  w: number,
  h: number,
  px: number,
  py: number,
) => void
const measured = {x: 1, y: 2, width: 30, height: 40, pageX: 5, pageY: 6}
const animatedRef = (measure: (callback: Measure) => void) =>
  ({current: {measure}}) as unknown as AnimatedRef

const image = (thumbRef?: AnimatedRef | null): ImageSource => ({
  uri: 'https://example.test/full',
  thumbUri: 'https://example.test/thumb',
  dimensions: null,
  thumbDimensions: null,
  thumbRect: null,
  type: 'image',
  thumbRef,
})

const useAll = () => ({
  state: useLightbox(),
  controls: useLightboxControls(),
  shared: useLightboxIsOpenSharedValue(),
})

test('default state and shared context outside provider are inert', () => {
  const {result} = renderHook(useAll)
  expect(result.current.state.activeLightbox).toBeNull()
  expect(result.current.shared).toBeNull()
  expect(result.current.controls.closeLightbox()).toBe(false)
  result.current.controls.openLightbox({images: [], index: 0})
  expect(mockSet).not.toHaveBeenCalled()
})

test('opens, measures only the selected cell, ignores duplicate open, and closes', () => {
  const measure = jest.fn((callback: Measure) => callback(1, 2, 30, 40, 5, 6))
  const thumbRef = animatedRef(measure)
  const {result} = renderHook(useAll, {wrapper: Provider})
  const controls = result.current.controls
  const shared = result.current.shared
  const first = image()
  const marker = Symbol('opaque')
  const selected = {...image(thumbRef), [marker]: 7}
  const indexChange = jest.fn<void, [number]>()
  const metricsContext = {
    layout: 'grid' as const,
    postUri: 'at://post',
    postAuthorDid: 'did:plc:a',
  }
  const payload = {
    images: [first, selected],
    index: 1,
    metricsContext,
    onIndexChange: indexChange,
    [marker]: 8,
  }
  expect(mockEnableScope).toHaveBeenLastCalledWith('global')
  act(() => controls.openLightbox(payload))
  const opened = result.current.state.activeLightbox as Lightbox & {
    [marker]: number
  }
  expect(opened.id).toBe('new-id')
  expect(opened.images[0]).toBe(first)
  expect(opened.images[1]).not.toBe(selected)
  expect(opened.images[1].thumbRef).toBe(thumbRef)
  expect(opened.images[1].thumbRect).toEqual(measured)
  expect(Reflect.get(opened.images[1], marker)).toBe(7)
  expect(opened[marker]).toBe(8)
  expect(opened.metricsContext).toBe(metricsContext)
  expect(opened.onIndexChange).toBe(indexChange)
  expect(selected.thumbRect).toBeNull()
  expect(mockDisableScope).toHaveBeenLastCalledWith('global')
  expect(mockSet).toHaveBeenLastCalledWith(true)
  expect(result.current.controls).toBe(controls)
  expect(result.current.shared).toBe(shared)
  act(() => controls.openLightbox(payload))
  expect(measure).toHaveBeenCalledTimes(2)
  expect(mockNanoid).toHaveBeenCalledTimes(1)
  expect(result.current.state.activeLightbox).toBe(opened)
  expect(mockSet).toHaveBeenCalledTimes(2)
  let wasActive = false
  act(() => {
    wasActive = controls.closeLightbox()
  })
  expect(wasActive).toBe(true)
  expect(result.current.state.activeLightbox).toBeNull()
  expect(mockSet).toHaveBeenLastCalledWith(false)
  expect(mockEnableScope).toHaveBeenLastCalledWith('global')
  act(() => {
    wasActive = controls.closeLightbox()
  })
  expect(wasActive).toBe(false)
  expect(result.current.controls).toBe(controls)
})

test('absent thumbnail leaves the original array and sparse holes unchanged', () => {
  const {result} = renderHook(useAll, {wrapper: Provider})
  const images: ImageSource[] = new Array(3)
  images[2] = image(null)
  act(() => result.current.controls.openLightbox({images, index: 1}))
  expect(result.current.state.activeLightbox?.images).toBe(images)
  expect(Object.keys(images)).toEqual(['2'])
})

test('selected thumbnail uses native sparse map and preserves original index reads', () => {
  const {result} = renderHook(useAll, {wrapper: Provider})
  const ref = animatedRef(callback => callback(1, 2, 30, 40, 5, 6))
  const images: ImageSource[] = new Array(3)
  images[2] = image(ref)
  const reads: string[] = []
  const payload = {
    get images() {
      reads.push('images')
      return images
    },
    get index() {
      reads.push('index')
      return 2
    },
  }
  act(() => result.current.controls.openLightbox(payload))
  expect(
    Object.keys(result.current.state.activeLightbox?.images ?? []),
  ).toEqual(['2'])
  expect(result.current.state.activeLightbox?.images[2].thumbRect).toEqual(
    measured,
  )
  expect(reads).toEqual([
    'images',
    'index',
    'images',
    'index',
    'images',
    'index',
  ])
})

test('measurement preserves the native receiver, ignores unmounted/zero, and returns synchronously', () => {
  expect(measureThumb(undefined)).toBeNull()
  expect(measureThumb(null)).toBeNull()
  expect(measureThumb({current: null} as unknown as AnimatedRef)).toBeNull()
  const ref = animatedRef(callback => callback(1, 2, 0, 40, 5, 6))
  expect(measureThumb(ref)).toBeNull()
  const host = {
    measure(this: unknown, callback: Measure) {
      expect(this).toBe(host)
      callback(1, 2, 30, 40, 5, 6)
      callback(0, 0, 0, 0, 0, 0)
    },
  }
  expect(measureThumb({current: host} as unknown as AnimatedRef)).toEqual(
    measured,
  )
  let later: Measure | undefined
  expect(
    measureThumb(
      animatedRef(callback => {
        later = callback
      }),
    ),
  ).toBeNull()
  later?.(1, 2, 30, 40, 5, 6)
})

test('foreign arrays with explicit null at the selected index remain untouched', () => {
  const {result} = renderHook(useAll, {wrapper: Provider})
  const images = [null] as unknown as ImageSource[]
  act(() => result.current.controls.openLightbox({images, index: 0}))
  expect(result.current.state.activeLightbox?.images).toBe(images)
})

test('native measurement failures propagate their original identity', () => {
  const failure = new Error('native measure failure')
  const ref = animatedRef(() => {
    throw failure
  })
  let caught: unknown
  try {
    measureThumb(ref)
  } catch (error) {
    caught = error
  }
  expect(caught).toBe(failure)
})
