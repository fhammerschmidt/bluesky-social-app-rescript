import './selectMediaButton.testSupport'

import {Keyboard} from 'react-native'
import {act, waitFor} from '@testing-library/react-native'

import {SelectMediaButton} from './SelectMediaButton'
import {
  asset,
  gifBytes,
  mockBlob,
  mockButton,
  mockFileData,
  mockFileReads,
  mockIcon,
  mockOpenPicker,
  mockPhotoAccess,
  mockSheet,
  mockToast,
  mockVideoAccess,
  renderMedia,
  resetMediaMocks,
  selectAssets,
} from './selectMediaButton.testSupport'

jest.mock('#/env', () => ({IS_NATIVE: true, IS_WEB: false}))

beforeEach(resetMediaMocks)
afterEach(() => jest.restoreAllMocks())

test('requests both permissions and denies without opening the picker', async () => {
  mockPhotoAccess.mockResolvedValue(false)
  mockVideoAccess.mockResolvedValue(false)
  const r = await renderMedia(SelectMediaButton)
  await r.press()
  expect(mockPhotoAccess).toHaveBeenCalledTimes(1)
  expect(mockVideoAccess).toHaveBeenCalledTimes(1)
  expect(mockToast).toHaveBeenCalledWith(r.translated('8uE4MI'), {
    type: 'error',
  })
  expect(mockOpenPicker).not.toHaveBeenCalled()
  expect(r.onSelect).not.toHaveBeenCalled()
})

test('dismisses the visible native keyboard and preserves native HEIC selection and picker options', async () => {
  mockVideoAccess.mockResolvedValue(false)
  const order: string[] = []
  jest.spyOn(Keyboard, 'isVisible').mockReturnValue(true)
  jest.spyOn(Keyboard, 'dismiss').mockImplementation(() => {
    order.push('dismiss')
  })
  const selected = asset('file://still.heic', 'image/heic')
  mockOpenPicker.mockImplementationOnce(() => {
    order.push('picker')
    return Promise.resolve({canceled: false, assets: [selected]})
  })
  const r = await renderMedia(SelectMediaButton, {selectedAssetsCount: 3})
  await r.press()
  expect(order).toEqual(['dismiss', 'picker'])
  expect(mockOpenPicker).toHaveBeenCalledWith({
    selectionCountRemaining: 7,
    videoMaxDurationMs: 600000,
  })
  expect(mockSheet.mock.calls[0][0]).toBe(mockOpenPicker.mock.results[0].value)
  expect(r.onSelect).toHaveBeenCalledWith({
    type: 'image',
    assets: [selected],
    errors: [],
  })
  expect(mockBlob).not.toHaveBeenCalled()
})

test('auto-opens once only when enabled and a canceled picker never selects assets', async () => {
  const r = await renderMedia(SelectMediaButton, {
    autoOpen: true,
    disabled: true,
  })
  expect(mockIcon.mock.lastCall?.[0].style).toEqual({color: 'gray'})
  expect(mockOpenPicker).not.toHaveBeenCalled()
  await r.rerenderAsync(r.render({...r.props, disabled: false}))
  await waitFor(() => expect(mockOpenPicker).toHaveBeenCalledTimes(1))
  await act(async () => {
    await Promise.resolve()
  })
  await r.rerenderAsync(
    r.render({...r.props, disabled: false, selectedAssetsCount: 1}),
  )
  expect(mockOpenPicker).toHaveBeenCalledTimes(1)
  expect(mockIcon.mock.lastCall?.[0].style).toBe(false)
  expect(r.onSelect).not.toHaveBeenCalled()
})

test('classifies native GIF bytes, retains first GIF and preserves error order', async () => {
  const first = asset('file://animated.gif', 'image/gif')
  const second = asset('file://missing.gif', 'image/gif')
  const still = asset('file://still.gif', 'image/gif')
  mockFileData.set(first.uri, gifBytes(true))
  mockFileData.set(still.uri, gifBytes(false))
  selectAssets([first, second, still])
  const r = await renderMedia(SelectMediaButton)
  await r.press()
  expect(mockFileReads.mock.calls).toEqual([[first.uri], [still.uri]])
  expect(r.onSelect).toHaveBeenCalledWith({
    type: 'gif',
    assets: [first],
    errors: [r.translated('nmBfb2'), r.translated('ggfZRG')],
  })
})

test('native video accepts unknown video MIME but rejects excessive or missing duration', async () => {
  const r = await renderMedia(SelectMediaButton)
  const a = asset('file://video.avi', 'video/avi', {duration: 600001})
  selectAssets([a])
  await r.press()
  expect(r.onSelect.mock.lastCall?.[0]).toEqual({
    type: 'video',
    assets: [],
    errors: [r.translated('GeWRdf')],
  })
  selectAssets([asset('file://video.avi', 'video/avi', {duration: 0})])
  await r.press()
  expect(r.onSelect.mock.lastCall?.[0]).toEqual({
    type: 'video',
    assets: [],
    errors: [r.translated('OAODKf')],
  })
  selectAssets([asset('file://video.avi', 'video/avi', {duration: 600000})])
  await r.press()
  expect(r.onSelect.mock.lastCall?.[0].assets).toHaveLength(1)
})

test('ignores the returned selection promise instead of awaiting it', async () => {
  let settled = false
  let finish!: () => void
  const deferred = new Promise<void>(resolve => {
    finish = () => {
      settled = true
      resolve()
    }
  })
  const onSelectAssets = jest.fn(() => deferred)
  selectAssets([asset('file://image.png', 'image/png')])
  const r = await renderMedia(SelectMediaButton, {onSelectAssets})
  await r.press()
  expect(onSelectAssets).toHaveBeenCalledTimes(1)
  expect(settled).toBe(false)
  finish()
  await deferred
  expect(mockButton.mock.lastCall?.[0].disabled).toBeUndefined()
})
