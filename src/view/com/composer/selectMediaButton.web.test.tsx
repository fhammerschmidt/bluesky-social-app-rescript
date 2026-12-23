import './selectMediaButton.testSupport'

import {waitFor} from '@testing-library/react-native'

import {SelectMediaButton} from './SelectMediaButton'
import {
  asset,
  gifBytes,
  mockBlob,
  mockHasCodecs,
  mockOpenPicker,
  mockPhotoAccess,
  mockVideoAccess,
  rawBrowserFile,
  renderMedia,
  resetMediaMocks,
  selectAssets,
} from './selectMediaButton.testSupport'

jest.mock('#/env', () => ({IS_NATIVE: false, IS_WEB: true}))

beforeEach(resetMediaMocks)
afterEach(() => jest.restoreAllMocks())

test('infers MIME, preserves open asset fields and browser File identity, converts only images', async () => {
  const {file} = rawBrowserFile()
  const symbol = Symbol('future')
  const raw = {
    ...asset('data:image/png;base64,raw', undefined, {file}),
    future: {value: 42},
    [symbol]: 'symbol',
  }
  const rawWithUndefined = asset('data:image/png;base64,second', undefined, {
    mimeType: undefined,
  })
  selectAssets([raw, rawWithUndefined])
  const r = await renderMedia(SelectMediaButton)
  await r.press()
  expect(mockPhotoAccess).not.toHaveBeenCalled()
  expect(mockVideoAccess).not.toHaveBeenCalled()
  expect(mockBlob.mock.calls).toEqual([[file]])
  const result = r.onSelect.mock.lastCall![0]
  expect(result.type).toBe('image')
  expect(result.assets[0]).toEqual({
    mimeType: 'image/png',
    ...raw,
    uri: 'data:image/png;base64,converted',
  })
  expect(result.assets[0].file).toBe(file)
  expect((result.assets[0] as typeof raw).future).toBe(raw.future)
  expect((result.assets[0] as typeof raw)[symbol]).toBe('symbol')
  // The original spread overwrites inferred MIME if an explicit undefined is present.
  expect(result.assets[1].mimeType).toBeUndefined()
  expect(Object.hasOwn(result.assets[1], 'mimeType')).toBe(true)
  expect(result.errors).toEqual([])
})

test('unsupported classification preserves the undefined type, and web HEIC is rejected', async () => {
  const r = await renderMedia(SelectMediaButton)
  selectAssets([
    asset('not-a-valid-media-uri'),
    asset('blob:bad', 'application/pdf'),
  ])
  await r.press()
  expect(r.onSelect.mock.lastCall?.[0]).toEqual({
    type: undefined,
    assets: [],
    errors: [r.translated('OAODKf')],
  })
  selectAssets([asset('blob:heic', 'image/heic')])
  await r.press()
  expect(r.onSelect.mock.lastCall?.[0]).toEqual({
    type: 'image',
    assets: [],
    errors: [r.translated('OAODKf')],
  })
})

test('web video guards size and MIME, converts duration on the copy, and limits videos', async () => {
  const raw = asset('blob:video', 'video/mp4', {
    duration: 5,
    fileSize: 300000001,
  })
  const r = await renderMedia(SelectMediaButton)
  mockHasCodecs.mockReturnValue(false)
  selectAssets([raw])
  await r.press()
  expect(r.onSelect.mock.lastCall?.[0]).toEqual({
    type: 'video',
    assets: [],
    errors: [r.translated('11BHJh', {VIDEO_MAX_SIZE_MB: 300})],
  })
  mockHasCodecs.mockReturnValue(true)
  selectAssets([
    raw,
    asset('blob:bad', 'video/avi', {duration: 1}),
    asset('blob:second', 'video/webm', {duration: 1}),
  ])
  await r.press()
  expect(r.onSelect.mock.lastCall?.[0]).toEqual({
    type: 'video',
    assets: [{...raw, duration: 5000}],
    errors: [r.translated('OAODKf'), r.translated('ttd7Y4')],
  })
  expect(raw.duration).toBe(5)
  expect(mockBlob).not.toHaveBeenCalled()
})

test.each(['en', 'de'])(
  'preserves gallery-cap and mixed-type localization (%s)',
  async locale => {
    const r = await renderMedia(
      SelectMediaButton,
      {selectedAssetsCount: 8},
      locale,
    )
    const photos = [1, 2, 3].map(n => asset('blob:photo' + n, 'image/png'))
    selectAssets([...photos, asset('blob:video', 'video/mp4', {duration: 1})])
    await r.press()
    expect(r.onSelect.mock.lastCall?.[0]).toEqual({
      type: 'image',
      assets: photos.slice(0, 2),
      errors: [
        r.translated('nmBfb2'),
        r.translated('hUwbAb', {MAX_GALLERY_IMAGES: 10}),
      ],
    })
  },
)

test('web GIF bytes distinguish static from animated and keep missing-file fallback', async () => {
  const still = rawBrowserFile(gifBytes(false))
  const animated = rawBrowserFile(gifBytes(true))
  const r = await renderMedia(SelectMediaButton)
  selectAssets([
    asset('blob:still', 'image/gif', {file: still.file}),
    asset('blob:animated', 'image/gif', {file: animated.file}),
  ])
  await r.press()
  expect(still.arrayBuffer).toHaveBeenCalledTimes(1)
  expect(animated.arrayBuffer).toHaveBeenCalledTimes(1)
  expect(mockBlob.mock.calls).toEqual([[still.file]])
  expect(r.onSelect.mock.lastCall?.[0].type).toBe('image')
  expect(r.onSelect.mock.lastCall?.[0].errors).toEqual([r.translated('nmBfb2')])
  selectAssets([
    asset('blob:missing', 'image/gif'),
    asset('blob:large', 'image/gif', {fileSize: 300000001}),
  ])
  await r.press()
  expect(r.onSelect.mock.lastCall?.[0]).toEqual({
    type: 'gif',
    assets: [asset('blob:missing', 'image/gif')],
    errors: [r.translated('11BHJh', {VIDEO_MAX_SIZE_MB: 300})],
  })
})

test('reads validated image files sequentially before reporting assets', async () => {
  const first = rawBrowserFile().file,
    second = rawBrowserFile().file
  let resolveFirst!: (url: string) => void
  let resolveSecond!: (url: string) => void
  mockBlob
    .mockImplementationOnce(
      () =>
        new Promise(resolve => {
          resolveFirst = resolve
        }),
    )
    .mockImplementationOnce(
      () =>
        new Promise(resolve => {
          resolveSecond = resolve
        }),
    )
  selectAssets([
    asset('blob:first', 'image/png', {file: first}),
    asset('blob:second', 'image/png', {file: second}),
  ])
  const r = await renderMedia(SelectMediaButton)
  const pending = r.press()
  await waitFor(() => expect(mockBlob.mock.calls).toEqual([[first]]))
  expect(r.onSelect).not.toHaveBeenCalled()
  resolveFirst('data:image/png;base64,first')
  await waitFor(() => expect(mockBlob.mock.calls).toEqual([[first], [second]]))
  expect(r.onSelect).not.toHaveBeenCalled()
  resolveSecond('data:image/png;base64,second')
  await pending
  expect(r.onSelect.mock.lastCall?.[0].assets.map(a => a.uri)).toEqual([
    'data:image/png;base64,first',
    'data:image/png;base64,second',
  ])
})

test('propagates the original raw picker rejection identity', async () => {
  const reason = {reason: 'failure'}
  mockOpenPicker.mockRejectedValueOnce(reason)
  const r = await renderMedia(SelectMediaButton)
  await expect(r.press()).rejects.toBe(reason)
  expect(r.onSelect).not.toHaveBeenCalled()
})

test('enforces explicit media kind and preserves the existing negative slice cap semantics', async () => {
  const r = await renderMedia(SelectMediaButton, {allowedAssetTypes: 'video'})
  const video = asset('blob:video', 'video/mp4', {duration: 1})
  selectAssets([asset('blob:image', 'image/png'), video])
  await r.press()
  expect(r.onSelect.mock.lastCall?.[0]).toEqual({
    type: 'video',
    assets: [{...video, duration: 1000}],
    errors: [r.translated('nmBfb2')],
  })
  await r.rerenderAsync(
    r.render({
      ...r.props,
      allowedAssetTypes: undefined,
      selectedAssetsCount: 11,
    }),
  )
  const photos = [
    asset('blob:first', 'image/png'),
    asset('blob:second', 'image/png'),
  ]
  selectAssets(photos)
  await r.press()
  expect(r.onSelect.mock.lastCall?.[0]).toEqual({
    type: 'image',
    assets: [photos[0]],
    errors: [r.translated('hUwbAb', {MAX_GALLERY_IMAGES: 10})],
  })
})
