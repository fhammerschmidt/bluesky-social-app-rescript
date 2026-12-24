import {PermissionStatus} from 'expo'
import * as ExpoMediaLibrary from 'expo-media-library'

import * as Native from './mediaLibrary'
import * as Web from './mediaLibrary.web'

jest.mock('expo', () => ({PermissionStatus: {UNDETERMINED: 'undetermined'}}))
jest.mock('expo-media-library', () => {
  class Album {
    static create = jest.fn()
    static get = jest.fn()
  }
  class Asset {
    static create = jest.fn()
  }
  return {
    Album,
    Asset,
    requestPermissionsAsync: jest.fn(),
    usePermissions: jest.fn(),
  }
})
const mockRequestPermissions = jest.mocked(
  ExpoMediaLibrary.requestPermissionsAsync,
)
const mockUsePermissions = jest.mocked(ExpoMediaLibrary.usePermissions)

test('native exports are the exact original SDK class and function objects, not wrappers', async () => {
  expect(Native.Album).toBe(ExpoMediaLibrary.Album)
  expect(Native.Asset).toBe(ExpoMediaLibrary.Asset)
  expect(Native.requestPermissionsAsync).toBe(
    ExpoMediaLibrary.requestPermissionsAsync,
  )
  expect(Native.usePermissions).toBe(ExpoMediaLibrary.usePermissions)
  mockRequestPermissions.mockClear()
  mockUsePermissions.mockClear()
  await Native.requestPermissionsAsync()
  Native.usePermissions()
  expect(mockRequestPermissions).toHaveBeenLastCalledWith()
  expect(mockUsePermissions).toHaveBeenLastCalledWith()
})

test('web emits the same denial object and shares its raw identity across calls', async () => {
  const first = await Web.requestPermissionsAsync()
  const second = await Web.requestPermissionsAsync(true, ['photo'])
  expect(first).toBe(second)
  expect(first).toEqual({
    status: PermissionStatus.UNDETERMINED,
    canAskAgain: true,
    granted: false,
    expires: 'never',
  })
  expect(Object.keys(first)).toEqual([
    'status',
    'canAskAgain',
    'granted',
    'expires',
  ])
  expect(Object.hasOwn(first, 'accessPrivileges')).toBe(false)
})

test('web permission tuples contain null and preserve per-call callback identities', async () => {
  const first = Web.usePermissions({
    get: false,
    writeOnly: true,
    granularPermissions: ['photo'],
  })
  const second = Web.usePermissions({
    get get(): boolean {
      throw Error('unread')
    },
  })
  expect(first[0]).toBeNull()
  expect(first[1]).toBe(first[2])
  expect(first[1]).not.toBe(second[1])
  expect(await first[1]()).toBe(await Web.requestPermissionsAsync())
  expect(await second[2]()).toBe(await Web.requestPermissionsAsync())
})

test('web unsupported media methods preserve callable shape, arity, asynchronous rejection and fresh native Errors', async () => {
  expect(Object.keys(Web.Album)).toEqual(['create', 'get'])
  expect(Object.keys(Web.Asset)).toEqual(['create'])
  expect(Web.Album.create.name).toBe('create')
  expect(Web.Album.get.name).toBe('get')
  expect(Web.Asset.create.name).toBe('create')
  expect(Web.Album.create.length).toBe(2)
  expect(Web.Album.get.length).toBe(1)
  expect(Web.Asset.create.length).toBe(2)
  const first = Web.Album.create('Album', [])
  const second = Web.Album.get('Album')
  const third = Web.Asset.create('file:///image')
  const results = await Promise.allSettled([first, second, third])
  expect(results.map(x => x.status)).toEqual([
    'rejected',
    'rejected',
    'rejected',
  ])
  const errors = results.flatMap(x =>
    x.status === 'rejected' ? [x.reason as unknown] : [],
  )
  for (const error of errors) {
    expect(error).toBeInstanceOf(Error)
    expect(error).toHaveProperty(
      'message',
      'Media library is unavailable on web',
    )
  }
  expect(new Set(errors).size).toBe(3)
})
