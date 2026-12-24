import {
  type ImagePickerAsset,
  type ImagePickerOptions,
  type ImagePickerResult,
} from 'expo-image-picker'
import {i18n} from '@lingui/core'

import {VIDEO_MAX_DURATION_MS} from '#/lib/constants'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {openPicker, openUnifiedPicker} from './pickerShared'

let mockIos = true
const mockLaunch = jest.fn<Promise<ImagePickerResult>, [ImagePickerOptions]>()
const mockToast = jest.fn<void, [string, unknown]>()
jest.mock('expo-image-picker', () => ({
  launchImageLibraryAsync: (...args: [ImagePickerOptions]) =>
    mockLaunch(...args),
  UIImagePickerPreferredAssetRepresentationMode: {Automatic: 'automatic'},
  VideoExportPreset: {Passthrough: 0},
}))
jest.mock('#/env', () => ({
  get IS_IOS() {
    return mockIos
  },
}))
jest.mock('#/components/Toast', () => ({
  show: (message: string, options: unknown) => mockToast(message, options),
}))
const image = (
  mimeType?: string,
  uri = 'data:image/jpeg;base64,abc',
): ImagePickerAsset => ({uri, width: 13, height: 17, mimeType})
beforeEach(() => {
  jest.clearAllMocks()
  mockIos = true
  mockLaunch
    .mockReset()
    .mockResolvedValue({canceled: false, assets: [image('image/jpeg')]})
  i18n.loadAndActivate({locale: 'en', messages: en})
})

test('default image-picker arguments preserve exact original order and raw asset projection', async () => {
  const input = image('image/png')
  mockLaunch.mockResolvedValueOnce({canceled: false, assets: [input]})
  const result = await openPicker()
  expect(mockLaunch.mock.calls[0]?.[0]).toEqual({
    exif: false,
    mediaTypes: ['images'],
    quality: 1,
    selectionLimit: 1,
    shouldDownloadFromNetwork: true,
    legacy: true,
    preferredAssetRepresentationMode: 'automatic',
  })
  expect(Object.keys(mockLaunch.mock.calls[0]?.[0] ?? {})).toEqual([
    'exif',
    'mediaTypes',
    'quality',
    'selectionLimit',
    'shouldDownloadFromNetwork',
    'legacy',
    'preferredAssetRepresentationMode',
  ])
  expect(result).toEqual([
    {
      mime: 'image/png',
      height: 17,
      width: 13,
      path: input.uri,
      size: Math.round((input.uri.length * 3) / 4),
    },
  ])
  expect(Object.keys(result[0] ?? {})).toEqual([
    'mime',
    'height',
    'width',
    'path',
    'size',
  ])
})

test('open option spread preserves Symbol/getters, custom override order and fixed options', async () => {
  const marker = Symbol('extra'),
    extra = {open: true}
  let reads = 0
  const custom = {
    exif: true,
    get quality() {
      reads++
      return 0.4
    },
    mediaTypes: ['videos'],
    selectionLimit: 3,
    shouldDownloadFromNetwork: false,
    legacy: false,
    preferredAssetRepresentationMode: 'current',
    extra,
    [marker]: extra,
  } as unknown as ImagePickerOptions
  await openPicker(custom)
  const args = mockLaunch.mock.calls[0]?.[0]
  expect(reads).toBe(1)
  expect(args).toEqual({
    exif: true,
    mediaTypes: ['videos'],
    quality: 0.4,
    selectionLimit: 3,
    shouldDownloadFromNetwork: true,
    legacy: true,
    preferredAssetRepresentationMode: 'automatic',
    extra,
    [marker]: extra,
  })
  expect(Reflect.ownKeys(args ?? {})).toEqual([
    'exif',
    'mediaTypes',
    'quality',
    'selectionLimit',
    'shouldDownloadFromNetwork',
    'legacy',
    'preferredAssetRepresentationMode',
    'extra',
    marker,
  ])
  expect(Reflect.get(args ?? {}, marker)).toBe(extra)
})

test('filter emits original localized warning for each non-image and preserves image order', async () => {
  const assets = [
    image('image/gif', 'gif'),
    image('video/mp4', 'video'),
    image(undefined, 'missing'),
    image('image/webp', 'webp'),
    image('IMAGE/jpeg', 'case'),
  ]
  mockLaunch.mockResolvedValueOnce({canceled: false, assets})
  const result = await openPicker()
  expect(result.map(x => x.path)).toEqual(['gif', 'webp'])
  expect(mockToast.mock.calls).toEqual(
    Array.from({length: 3}, () => [
      'Only image files are supported',
      {type: 'warning'},
    ]),
  )
  i18n.loadAndActivate({locale: 'de', messages: de})
  mockLaunch.mockResolvedValueOnce({
    canceled: false,
    assets: [image('text/plain')],
  })
  await openPicker()
  expect(mockToast.mock.calls.at(-1)?.[0]).not.toBe(
    'Only image files are supported',
  )
  expect(mockToast.mock.calls.at(-1)?.[1]).toEqual({type: 'warning'})
})

test('null and missing picker assets yield empty arrays independent of canceled flag', async () => {
  mockLaunch.mockResolvedValueOnce({canceled: true, assets: null})
  expect(await openPicker()).toEqual([])
  mockLaunch.mockResolvedValueOnce({
    canceled: false,
    assets: undefined,
  } as unknown as ImagePickerResult)
  expect(await openPicker()).toEqual([])
  expect(mockToast).not.toHaveBeenCalled()
})

test('unified picker retains SDK result identity, exact default seconds, iOS selection count and return-await turn', async () => {
  const raw = {
    canceled: false as const,
    assets: [image('image/jpeg')],
    extra: Symbol('raw result'),
  }
  mockLaunch.mockResolvedValueOnce(raw)
  let settled = false
  const promise = openUnifiedPicker({selectionCountRemaining: 4}).then(v => {
    settled = true
    return v
  })
  expect(mockLaunch.mock.calls[0]?.[0]).toEqual({
    exif: false,
    mediaTypes: ['images', 'videos'],
    quality: 1,
    allowsMultipleSelection: true,
    legacy: true,
    base64: false,
    selectionLimit: 4,
    shouldDownloadFromNetwork: true,
    preferredAssetRepresentationMode: 'automatic',
    videoExportPreset: 0,
    videoMaxDuration: VIDEO_MAX_DURATION_MS / 1000,
  })
  await Promise.resolve()
  expect(settled).toBe(false)
  expect(await promise).toBe(raw)
})

test('non-iOS selection limit explicitly undefined and explicit duration 0 does not default', async () => {
  mockIos = false
  await openUnifiedPicker({selectionCountRemaining: 5, videoMaxDurationMs: 0})
  const options = mockLaunch.mock.calls[0]?.[0]
  expect(options?.selectionLimit).toBeUndefined()
  expect(Object.hasOwn(options ?? {}, 'selectionLimit')).toBe(true)
  expect(options?.videoMaxDuration).toBe(0)
})

test('arbitrary native picker rejection passes through without inspecting raw exn tag', async () => {
  const raw = {
    get RE_EXN_ID() {
      throw new Error('do not inspect native reason')
    },
  }
  mockLaunch.mockRejectedValueOnce(raw)
  await expect(openPicker()).rejects.toBe(raw)
  const reason = Symbol('picker reject')
  mockLaunch.mockRejectedValueOnce(reason)
  await expect(openUnifiedPicker({selectionCountRemaining: 1})).rejects.toBe(
    reason,
  )
})
