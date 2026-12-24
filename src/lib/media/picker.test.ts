import {
  type ImagePickerOptions,
  type ImagePickerResult,
} from 'expo-image-picker'
import {
  type OpenCropperOptions,
  type OpenCropperResult,
} from '@bsky.app/expo-image-crop-tool'
import {i18n} from '@lingui/core'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {openCamera, openCropper, openPicker, openUnifiedPicker} from './picker'
import * as Web from './picker.web'
import * as Shared from './pickerShared'

const mockCamera = jest.fn<Promise<ImagePickerResult>, [ImagePickerOptions]>()
const mockCropper = jest.fn<Promise<OpenCropperResult>, [OpenCropperOptions]>()
const mockReceivers: unknown[] = []
jest.mock('expo-image-picker', () => ({
  launchCameraAsync: (...args: [ImagePickerOptions]) => mockCamera(...args),
}))
jest.mock('@bsky.app/expo-image-crop-tool', () => ({
  __esModule: true,
  default: {
    openCropperAsync(this: unknown, options: OpenCropperOptions) {
      mockReceivers.push(this)
      return mockCropper(options)
    },
  },
}))
jest.mock('#/env', () => ({IS_IOS: true}))
jest.mock('#/components/Toast', () => ({show: jest.fn()}))
const symbol = Symbol('picker-options')
const cropped = {
  path: 'file:///crop',
  mimeType: 'image/png',
  size: 12,
  width: 15,
  height: 19,
}
beforeEach(() => {
  mockCamera.mockReset()
  mockCropper.mockReset().mockResolvedValue(cropped)
  mockReceivers.length = 0
  i18n.loadAndActivate({locale: 'en', messages: en})
})

test('native and web re-export the same original shared functions', () => {
  expect(openPicker).toBe(Shared.openPicker)
  expect(openUnifiedPicker).toBe(Shared.openUnifiedPicker)
  expect(Web.openPicker).toBe(Shared.openPicker)
  expect(Web.openUnifiedPicker).toBe(Shared.openUnifiedPicker)
})

test('camera preserves open option spread keys, order, and default override', async () => {
  const reads: string[] = []
  const input = {
    get mediaTypes() {
      reads.push('mediaTypes')
      return 'videos' as const
    },
    get aspect(): [number, number] {
      reads.push('aspect')
      return [3, 1]
    },
    [symbol]: 'a',
  }
  mockCamera.mockResolvedValueOnce({
    canceled: false,
    assets: [{uri: 'file:///camera', width: 7, height: 9}],
  })
  expect(await openCamera(input)).toEqual({
    path: 'file:///camera',
    mime: 'image/jpeg',
    size: 0,
    width: 7,
    height: 9,
  })
  const options = mockCamera.mock.calls[0][0]
  expect(Reflect.ownKeys(options)).toEqual(['mediaTypes', 'aspect', symbol])
  expect(options).toEqual({mediaTypes: 'videos', aspect: [3, 1], [symbol]: 'a'})
  expect(reads).toEqual(['mediaTypes', 'aspect'])
})

test('camera reads result asset once and fields in original order with nullish-only defaults', async () => {
  const reads: string[] = []
  const asset = {
    get uri() {
      reads.push('uri')
      return 'file:///photo'
    },
    get mimeType() {
      reads.push('mime')
      return ''
    },
    get fileSize() {
      reads.push('size')
      return -0
    },
    get width() {
      reads.push('width')
      return 13
    },
    get height() {
      reads.push('height')
      return 17
    },
  }
  mockCamera.mockResolvedValueOnce({
    get canceled() {
      reads.push('canceled')
      return false as const
    },
    get assets() {
      reads.push('assets')
      return [asset]
    },
  })
  const result = await openCamera({})
  expect(reads).toEqual([
    'canceled',
    'assets',
    'uri',
    'mime',
    'size',
    'width',
    'height',
  ])
  expect(Object.keys(result!)).toEqual([
    'path',
    'mime',
    'size',
    'width',
    'height',
  ])
  expect(result?.mime).toBe('')
  expect(Object.is(result?.size, -0)).toBe(true)
})

test('canceled camera does not access the assets getter or create a wrapper', async () => {
  mockCamera.mockResolvedValueOnce({
    canceled: true,
    get assets(): null {
      throw Error('unread')
    },
  })
  expect(await openCamera({})).toBeUndefined()
})

test('empty non-canceled assets fail like the original index access', async () => {
  mockCamera.mockResolvedValueOnce({canceled: false, assets: []})
  await expect(openCamera({})).rejects.toBeInstanceOf(TypeError)
})

test('cropper preserves native method receiver, locale defaults, caller overrides, symbol spread and fixed format', async () => {
  i18n.loadAndActivate({locale: 'de', messages: de})
  const input = {
    imageUri: 'file:///original',
    format: 'png' as const,
    doneButtonText: 'custom',
    [symbol]: 'b',
  }
  const result = await openCropper(input)
  const options = mockCropper.mock.calls[0][0]
  expect(Reflect.ownKeys(options)).toEqual([
    'doneButtonText',
    'cancelButtonText',
    'imageUri',
    'format',
    symbol,
  ])
  expect(options).toEqual({
    doneButtonText: 'custom',
    cancelButtonText: 'Abbrechen',
    imageUri: 'file:///original',
    format: 'jpeg',
    [symbol]: 'b',
  })
  expect(mockReceivers[0]).toBe(
    jest.requireMock<{default: unknown}>('@bsky.app/expo-image-crop-tool')
      .default,
  )
  expect(Object.keys(result)).toEqual([
    'path',
    'mime',
    'size',
    'width',
    'height',
  ])
  expect(result).toEqual({
    path: cropped.path,
    mime: cropped.mimeType,
    size: cropped.size,
    width: cropped.width,
    height: cropped.height,
  })
})

test('camera and cropper preserve raw rejection identity', async () => {
  const reason = {name: 'arbitrary', [symbol]: 1}
  mockCamera.mockRejectedValueOnce(reason)
  await expect(openCamera({})).rejects.toBe(reason)
  mockCropper.mockRejectedValueOnce(reason)
  await expect(openCropper({imageUri: 'file:///x'})).rejects.toBe(reason)
})

test('web errors are asynchronous native Error objects and never call native picker functions', async () => {
  const camera = Web.openCamera({})
  const cropper = Web.openCropper({imageUri: 'file:///x'})
  expect(camera).toBeInstanceOf(Promise)
  expect(cropper).toBeInstanceOf(Promise)
  await expect(camera).rejects.toThrow('openCamera is not supported on web')
  await expect(cropper).rejects.toThrow(
    'openCropper is not supported on web. Use EditImageDialog instead.',
  )
  expect(mockCamera).not.toHaveBeenCalled()
  expect(mockCropper).not.toHaveBeenCalled()
})
