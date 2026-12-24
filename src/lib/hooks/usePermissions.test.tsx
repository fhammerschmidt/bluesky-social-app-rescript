import {Linking} from 'react-native'
import {renderHook} from '@testing-library/react-native'

import * as Native from './usePermissions'
import * as Web from './usePermissions.web'

type Permission = {granted: boolean; status: string; canAskAgain: boolean}
type AlertButton = {text: string; style?: string; onPress?: () => Promise<void>}
let mockWeb = false
let mockLibraryResponse: Permission | null | undefined | false
let mockCameraResponse: Permission | null | undefined | false
const mockLibraryRequest = jest.fn<Promise<unknown>, []>()
const mockCameraRequest = jest.fn<Promise<unknown>, []>()
const mockLibraryOptions = jest.fn<void, [unknown]>()
const mockAlert = jest.fn<void, [string, string, AlertButton[]]>()
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
}))
jest.mock('#/lib/media/mediaLibrary', () => ({
  usePermissions: (options: unknown) => {
    mockLibraryOptions(options)
    return [mockLibraryResponse, mockLibraryRequest, jest.fn()]
  },
}))
jest.mock('expo-camera', () => ({
  useCameraPermissions: () => [
    mockCameraResponse,
    mockCameraRequest,
    jest.fn(),
  ],
}))
jest.mock('#/view/com/util/Alert', () => ({
  Alert: {
    alert: (...args: [string, string, AlertButton[]]) => mockAlert(...args),
  },
}))
const granted = {granted: true, status: 'granted', canAskAgain: true}
const askable = {granted: false, status: 'denied', canAskAgain: true}
const denied = {granted: false, status: 'denied', canAskAgain: false}
beforeEach(() => {
  mockWeb = false
  mockLibraryResponse = null
  mockCameraResponse = null
  mockLibraryRequest.mockReset().mockResolvedValue(granted)
  mockCameraRequest.mockReset().mockResolvedValue(granted)
  mockLibraryOptions.mockClear()
  mockAlert.mockClear()
})
afterEach(() => jest.restoreAllMocks())

test('native photo/video hooks request exact granular permission, preserve captured response and skip granted OS request', async () => {
  mockLibraryResponse = granted
  const photo = renderHook(Native.usePhotoLibraryPermission)
  const video = renderHook(Native.useVideoLibraryPermission)
  expect(mockLibraryOptions.mock.calls.map(x => x[0])).toEqual([
    {granularPermissions: ['photo']},
    {granularPermissions: ['video']},
  ])
  expect(await photo.result.current.requestPhotoAccessIfNeeded()).toBe(true)
  expect(await video.result.current.requestVideoAccessIfNeeded()).toBe(true)
  expect(mockLibraryRequest).not.toHaveBeenCalled()
  mockLibraryResponse = denied
  // Existing callbacks still capture the earlier response until the hook rerenders.
  expect(await photo.result.current.requestPhotoAccessIfNeeded()).toBe(true)
  photo.rerender(undefined)
  expect(await photo.result.current.requestPhotoAccessIfNeeded()).toBe(false)
  expect(mockAlert.mock.calls[0]?.[1]).toBe(
    'Bluesky does not have permission to access your photo library.',
  )
})

test('React Compiler memoizes native option objects and result callbacks by the actual response/request references', () => {
  mockLibraryResponse = granted
  mockCameraResponse = granted
  const photo = renderHook(Native.usePhotoLibraryPermission)
  const initial = photo.result.current
  const options = mockLibraryOptions.mock.calls[0]?.[0]
  photo.rerender(undefined)
  expect(photo.result.current).toBe(initial)
  expect(mockLibraryOptions.mock.calls.at(-1)?.[0]).toBe(options)
  mockLibraryResponse = {...granted}
  photo.rerender(undefined)
  expect(photo.result.current).not.toBe(initial)
  const camera = renderHook(Native.useCameraPermission)
  const initialCamera = camera.result.current
  camera.rerender(undefined)
  expect(camera.result.current).toBe(initialCamera)
  mockCameraResponse = {...granted}
  camera.rerender(undefined)
  expect(camera.result.current).not.toBe(initialCamera)
})

test('native library reads the original permission getters and returned getters in order, and preserves Promise turn ordering', async () => {
  const events: string[] = []
  mockLibraryResponse = {
    get granted() {
      events.push('granted')
      return false
    },
    get status() {
      events.push('status')
      return 'denied'
    },
    get canAskAgain() {
      events.push('canAskAgain')
      return true
    },
  }
  mockLibraryRequest.mockImplementationOnce(() => {
    events.push('request')
    return Promise.resolve({
      get canAskAgain() {
        events.push('updated canAskAgain')
        return true
      },
      get granted() {
        events.push('updated granted')
        return false
      },
      get status() {
        events.push('updated status')
        return 'undetermined'
      },
    })
  })
  const {result} = renderHook(Native.useVideoLibraryPermission)
  const pending = result.current.requestVideoAccessIfNeeded()
  events.push('returned')
  void pending.then(() => events.push('settled'))
  queueMicrotask(() => events.push('marker'))
  expect(await pending).toBe(false)
  expect(events).toEqual([
    'granted',
    'status',
    'canAskAgain',
    'request',
    'returned',
    'updated canAskAgain',
    'updated granted',
    'updated status',
    'marker',
    'settled',
  ])
  expect(mockAlert).not.toHaveBeenCalled()
})

test('explicitly denied response shows original app alert and returns real settings promise without extra wrapper', async () => {
  mockLibraryResponse = denied
  const settings = Promise.resolve()
  jest.spyOn(Linking, 'openSettings').mockReturnValue(settings)
  const {result} = renderHook(Native.useVideoLibraryPermission)
  expect(await result.current.requestVideoAccessIfNeeded()).toBe(false)
  const [title, message, buttons] = mockAlert.mock.calls[0]
  expect(title).toBe('Permission needed')
  expect(message).toBe(
    'Bluesky does not have permission to access your video library.',
  )
  expect(Object.keys(buttons[0])).toEqual(['text', 'style'])
  expect(Object.keys(buttons[1])).toEqual(['text', 'onPress'])
  expect(buttons[0]).toEqual({text: 'Cancel', style: 'cancel'})
  expect(buttons[1]?.text).toBe('Open Settings')
  expect(buttons[1]?.onPress?.()).toBe(settings)
  expect(Linking.openSettings).toHaveBeenCalledTimes(1)
  expect(mockLibraryRequest).not.toHaveBeenCalled()
})

test('non-askable returned undetermined response alerts; ordinary denied response after request does not', async () => {
  mockLibraryResponse = askable
  const {result} = renderHook(Native.usePhotoLibraryPermission)
  mockLibraryRequest.mockResolvedValueOnce({
    granted: false,
    status: 'undetermined',
    canAskAgain: false,
  })
  expect(await result.current.requestPhotoAccessIfNeeded()).toBe(false)
  expect(mockAlert).toHaveBeenCalledTimes(1)
  mockLibraryRequest.mockResolvedValueOnce(denied)
  expect(await result.current.requestPhotoAccessIfNeeded()).toBe(false)
  expect(mockAlert).toHaveBeenCalledTimes(1)
})

test('original native camera handles granted, denied, null and undefined updated responses without manufacturing a wrapper', async () => {
  mockCameraResponse = granted
  const camera = renderHook(Native.useCameraPermission)
  expect(await camera.result.current.requestCameraAccessIfNeeded()).toBe(true)
  expect(mockCameraRequest).not.toHaveBeenCalled()
  mockCameraResponse = denied
  camera.rerender(undefined)
  expect(await camera.result.current.requestCameraAccessIfNeeded()).toBe(false)
  expect(mockAlert.mock.calls[0]?.[1]).toBe(
    'Bluesky does not have permission to access your camera.',
  )
  mockCameraResponse = askable
  camera.rerender(undefined)
  for (const [response, expected] of [
    [granted, true],
    [denied, false],
    [null, undefined],
    [undefined, undefined],
  ] as const) {
    mockCameraRequest.mockResolvedValueOnce(response)
    expect(await camera.result.current.requestCameraAccessIfNeeded()).toBe(
      expected,
    )
  }
})

test('raw SDK rejection identity and native web guard are retained', async () => {
  const reason = {kind: 'arbitrary'}
  const photo = renderHook(Native.usePhotoLibraryPermission)
  const camera = renderHook(Native.useCameraPermission)
  mockLibraryRequest.mockRejectedValueOnce(reason)
  mockCameraRequest.mockRejectedValueOnce(reason)
  await expect(photo.result.current.requestPhotoAccessIfNeeded()).rejects.toBe(
    reason,
  )
  await expect(
    camera.result.current.requestCameraAccessIfNeeded(),
  ).rejects.toBe(reason)
  mockWeb = true
  mockLibraryResponse = {
    get granted(): boolean {
      throw Error('unread')
    },
    status: 'denied',
    canAskAgain: false,
  }
  photo.rerender(undefined)
  expect(await photo.result.current.requestPhotoAccessIfNeeded()).toBe(true)
})

test('web family never touches native hooks and retains distinct callback identities on each render', async () => {
  const photo = renderHook(Web.usePhotoLibraryPermission)
  const video = renderHook(Web.useVideoLibraryPermission)
  const camera = renderHook(Web.useCameraPermission)
  expect(await photo.result.current.requestPhotoAccessIfNeeded()).toBe(true)
  expect(await video.result.current.requestVideoAccessIfNeeded()).toBe(true)
  expect(await camera.result.current.requestCameraAccessIfNeeded()).toBe(false)
  const initial = photo.result.current
  photo.rerender(undefined)
  expect(photo.result.current).not.toBe(initial)
  expect(mockLibraryOptions).not.toHaveBeenCalled()
  expect(mockLibraryRequest).not.toHaveBeenCalled()
  expect(mockCameraRequest).not.toHaveBeenCalled()
})

test('original truthiness guards still request permission for an absent/falsy SDK response', async () => {
  mockLibraryResponse = false
  mockCameraResponse = false
  const photo = renderHook(Native.usePhotoLibraryPermission)
  const camera = renderHook(Native.useCameraPermission)
  expect(await photo.result.current.requestPhotoAccessIfNeeded()).toBe(true)
  expect(await camera.result.current.requestCameraAccessIfNeeded()).toBe(true)
  expect(mockAlert).not.toHaveBeenCalled()
})
