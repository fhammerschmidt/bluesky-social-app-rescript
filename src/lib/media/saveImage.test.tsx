import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {renderHook} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {useSaveImageToMediaLibrary as useIosSave} from './saveImage.ios'

// The iOS Jest project otherwise resolves the family to the iOS implementation.
const {useSaveImageToMediaLibrary: useDefaultSave} =
  jest.requireActual<typeof import('./saveImage')>('./saveImage.res.js')

type Permission = {granted: boolean; canAskAgain: boolean}
const granted = {granted: true, canAskAgain: true}
const askable = {granted: false, canAskAgain: true}
const denied = {granted: false, canAskAgain: false}
const mockGet = jest.fn<Promise<Permission>, []>()
const mockRequest = jest.fn<Promise<Permission>, []>()
const mockWriteOnly = jest.fn<Promise<Permission>, [boolean]>()
const mockUse = jest.fn<void, [unknown]>()
const mockSave = jest.fn<Promise<void>, [{uri: string}]>()
const mockToast = jest.fn<void, [unknown, unknown?]>()
let mockNative = true
jest.mock('#/env', () => ({
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/lib/media/mediaLibrary', () => ({
  usePermissions: (options: unknown) => {
    mockUse(options)
    return [null, mockRequest, mockGet]
  },
  requestPermissionsAsync: (...args: [boolean]) => mockWriteOnly(...args),
}))
jest.mock('./manip', () => ({
  saveImageToMediaLibrary: (...args: [{uri: string}]) => mockSave(...args),
}))
jest.mock('#/components/Toast', () => ({
  show: (...args: [unknown, unknown?]) => mockToast(...args),
}))
const uri = 'https://example.com/image.jpg'
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function renderSave(hook: typeof useDefaultSave) {
  return renderHook(hook, {
    wrapper: ({children}) => (
      <I18nProvider i18n={i18n}>{children}</I18nProvider>
    ),
  })
}
beforeEach(() => {
  mockNative = true
  mockGet.mockReset().mockResolvedValue(granted)
  mockRequest.mockReset().mockResolvedValue(granted)
  mockWriteOnly.mockReset().mockResolvedValue(granted)
  mockUse.mockClear()
  mockSave.mockReset().mockResolvedValue(undefined)
  mockToast.mockReset()
  i18n.activate('en')
})

test('original default hook checks OS permission on each save and not on mount; memo dependencies and option keys are stable', async () => {
  const hook = renderSave(useDefaultSave)
  const initial = hook.result.current
  expect(mockGet).not.toHaveBeenCalled()
  expect(mockRequest).not.toHaveBeenCalled()
  expect(mockUse.mock.calls[0]?.[0]).toEqual({
    granularPermissions: ['photo'],
    get: false,
  })
  expect(Object.keys(mockUse.mock.calls[0]?.[0] as object)).toEqual([
    'granularPermissions',
    'get',
  ])
  const options = mockUse.mock.calls[0]?.[0]
  hook.rerender(undefined)
  expect(hook.result.current).toBe(initial)
  expect(mockUse.mock.calls.at(-1)?.[0]).toBe(options)
  await hook.result.current(uri)
  await hook.result.current(uri)
  expect(mockGet).toHaveBeenCalledTimes(2)
  expect(mockSave.mock.calls).toEqual([[{uri}], [{uri}]])
  expect(mockToast.mock.calls).toEqual([['Image saved'], ['Image saved']])
})

test('original iOS add-only hook returns a fresh handler and waits for permission before saving', async () => {
  const hook = renderSave(useIosSave)
  const initial = hook.result.current
  hook.rerender(undefined)
  expect(hook.result.current).not.toBe(initial)
  expect(mockWriteOnly).not.toHaveBeenCalled()
  let grant!: () => void
  mockWriteOnly.mockImplementationOnce(
    () =>
      new Promise(resolve => {
        grant = () => resolve(granted)
      }),
  )
  const pending = hook.result.current(uri)
  expect(mockWriteOnly.mock.calls).toEqual([[true]])
  expect(mockSave).not.toHaveBeenCalled()
  grant()
  await pending
  expect(mockSave.mock.calls).toEqual([[{uri}]])
  expect(mockToast.mock.calls).toEqual([['Image saved']])
})

test('default ask-once versus settings-denial branches keep original feedback and never save denied images', async () => {
  const hook = renderSave(useDefaultSave)
  mockGet.mockResolvedValueOnce(askable)
  mockRequest.mockResolvedValueOnce(denied)
  await hook.result.current(uri)
  expect(mockToast.mock.calls).toEqual([
    [
      'Images cannot be saved unless permission is granted to access your photo library.',
      {type: 'error'},
    ],
  ])
  mockGet.mockResolvedValueOnce(denied)
  await hook.result.current(uri)
  expect(mockToast.mock.calls.at(-1)).toEqual([
    'Permission to access your photo library was denied. Please enable it in your system settings.',
    {type: 'error'},
  ])
  expect(mockRequest).toHaveBeenCalledTimes(1)
  expect(mockSave).not.toHaveBeenCalled()
  mockGet.mockResolvedValueOnce(askable)
  mockRequest.mockResolvedValueOnce(granted)
  await hook.result.current(uri)
  expect(mockSave.mock.calls).toEqual([[{uri}]])
})

test('iOS denial uses original settings feedback and later save requests permission again', async () => {
  const hook = renderSave(useIosSave)
  mockWriteOnly.mockResolvedValueOnce(denied)
  await hook.result.current(uri)
  expect(mockSave).not.toHaveBeenCalled()
  expect(mockToast.mock.calls).toEqual([
    [
      'Permission to access your photo library was denied. Please enable it in your system settings.',
      {type: 'error'},
    ],
  ])
  await hook.result.current(uri)
  expect(mockWriteOnly.mock.calls).toEqual([[true], [true]])
  expect(mockSave.mock.calls).toEqual([[{uri}]])
})

test('raw native rejection bypasses exception normalization and original localized String conversion occurs once', async () => {
  i18n.activate('de')
  const reason = {
    get RE_EXN_ID() {
      throw Error('must not inspect native exception tag')
    },
    toString: jest.fn(() => 'raw reason'),
  }
  mockSave.mockRejectedValueOnce(reason)
  await renderSave(useDefaultSave).result.current(uri)
  expect(reason.toString).toHaveBeenCalledTimes(1)
  expect(mockToast.mock.calls).toEqual([
    [
      'Das Speichern des Bildes ist fehlgeschlagen: raw reason',
      {type: 'error'},
    ],
  ])
  mockWriteOnly.mockRejectedValueOnce(reason)
  await renderSave(useIosSave).result.current(uri)
  expect(reason.toString).toHaveBeenCalledTimes(2)
  expect(mockToast.mock.calls.at(-1)).toEqual([
    'Das Speichern des Bildes ist fehlgeschlagen: raw reason',
    {type: 'error'},
  ])
})

test('default permission failures remain outside the saving catch; iOS preflight remains outside its catch', async () => {
  const reason = {kind: 'permission rejected'}
  const defaultSave = renderSave(useDefaultSave).result.current
  mockGet.mockRejectedValueOnce(reason)
  await expect(defaultSave(uri)).rejects.toBe(reason)
  mockGet.mockResolvedValueOnce(askable)
  mockRequest.mockRejectedValueOnce(reason)
  await expect(defaultSave(uri)).rejects.toBe(reason)
  expect(mockToast).not.toHaveBeenCalled()
  mockNative = false
  await expect(defaultSave(uri)).rejects.toThrow(
    'useSaveImageToMediaLibrary is native only',
  )
  await expect(renderSave(useIosSave).result.current(uri)).rejects.toThrow(
    'useSaveImageToMediaLibrary is native only',
  )
  expect(mockWriteOnly).not.toHaveBeenCalled()
  expect(mockToast).not.toHaveBeenCalled()
})

test('both native catches include synchronous save error and success-toast error; a throwing failure toast escapes unchanged', async () => {
  for (const hook of [useDefaultSave, useIosSave]) {
    const save = renderSave(hook).result.current
    mockSave.mockImplementationOnce(() => {
      // oxlint-disable-next-line typescript/only-throw-error -- deliberate raw foreign rejection control
      throw 'sync save failure'
    })
    await save(uri)
    expect(mockToast.mock.calls.at(-1)).toEqual([
      'Failed to save image: sync save failure',
      {type: 'error'},
    ])
    mockToast.mockImplementationOnce(() => {
      // oxlint-disable-next-line typescript/only-throw-error -- deliberate raw foreign rejection control
      throw 'success toast failure'
    })
    await save(uri)
    expect(mockToast.mock.calls.at(-1)).toEqual([
      'Failed to save image: success toast failure',
      {type: 'error'},
    ])
    const escaped = {kind: 'error toast failure'}
    mockSave.mockRejectedValueOnce(Error('save failed'))
    mockToast.mockImplementationOnce(() => {
      // oxlint-disable-next-line typescript/only-throw-error -- deliberate raw foreign rejection control
      throw escaped
    })
    await expect(save(uri)).rejects.toBe(escaped)
  }
})

test('the success path still awaits a native undefined return and emits the same localized success', async () => {
  i18n.activate('de')
  // The host may return undefined despite its Promise<void> declaration.
  mockSave.mockImplementationOnce(() => undefined as unknown as Promise<void>)
  await renderSave(useIosSave).result.current(uri)
  expect(mockToast.mock.calls).toEqual([['Bild gespeichert']])
})

test.each([
  ['default', useDefaultSave],
  ['ios', useIosSave],
] as const)(
  'original %s permission/save/toast and promise-settlement turn order',
  async (platform, hook) => {
    const events: string[] = []
    const request = () => {
      events.push('permission')
      return Promise.resolve(granted)
    }
    mockGet.mockImplementationOnce(request)
    mockWriteOnly.mockImplementationOnce(request)
    mockSave.mockImplementationOnce(() => {
      events.push('save')
      return Promise.resolve()
    })
    mockToast.mockImplementationOnce(() => {
      events.push('toast')
    })
    const save = renderSave(hook).result.current
    const pending = save(uri)
    events.push('returned')
    void pending.then(() => events.push('settled'))
    let n = 0
    const markersDone = new Promise<void>(resolve => {
      const marker = () => {
        events.push(`marker${++n}`)
        if (n < 5) queueMicrotask(marker)
        else resolve()
      }
      queueMicrotask(marker)
    })
    await pending
    await markersDone
    const expected =
      platform === 'default'
        ? [
            'permission',
            'returned',
            'save',
            'marker1',
            'toast',
            'marker2',
            'marker3',
            'settled',
            'marker4',
            'marker5',
          ]
        : [
            'permission',
            'returned',
            'save',
            'marker1',
            'toast',
            'marker2',
            'settled',
            'marker3',
            'marker4',
            'marker5',
          ]
    expect(events).toEqual(expected)
  },
)
