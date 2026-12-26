import {Share} from 'react-native'
import {afterEach, beforeEach, describe, expect, it, jest} from '@jest/globals'

jest.mock('#/components/Toast', () => ({show: jest.fn()}))

beforeEach(() => {
  jest.resetModules()
})

afterEach(() => {
  jest.restoreAllMocks()
})

function loadShareUrl({
  platform,
  nativeModule,
}: {
  platform: 'ios' | 'android'
  nativeModule?: {
    isAvailable: boolean
    shareText: jest.Mock<(text: string) => Promise<unknown>>
  }
}) {
  jest.doMock('#/env', () => ({
    IS_IOS: platform === 'ios',
    IS_ANDROID: platform === 'android',
  }))
  jest.doMock('@bsky.app/expo-bluesky-swiss-army', () => ({
    Share: nativeModule ?? {isAvailable: false, shareText: jest.fn()},
  }))
  const sharing: typeof import('./sharing') = require('./sharing')
  return sharing.shareUrl
}

describe('shareUrl', () => {
  it('reports the chosen app on iOS', async () => {
    jest.spyOn(Share, 'share').mockResolvedValueOnce({
      action: Share.sharedAction,
      activityType: 'net.whatsapp.WhatsApp.ShareExtension',
    })
    const shareUrl = loadShareUrl({platform: 'ios'})

    await expect(shareUrl('https://bsky.app/x')).resolves.toEqual({
      status: 'shared',
      target: 'net.whatsapp.WhatsApp.ShareExtension',
    })
  })

  it('reports a dismissed share sheet on iOS', async () => {
    jest.spyOn(Share, 'share').mockResolvedValueOnce({
      action: Share.dismissedAction,
      activityType: undefined,
    })
    const shareUrl = loadShareUrl({platform: 'ios'})

    await expect(shareUrl('https://bsky.app/x')).resolves.toEqual({
      status: 'dismissed',
    })
  })

  it('uses the native module on Android when available', async () => {
    const shareText = jest
      .fn<(text: string) => Promise<unknown>>()
      .mockResolvedValue({action: 'sharedAction', target: 'com.whatsapp'})
    const rnShare = jest.spyOn(Share, 'share')
    const shareUrl = loadShareUrl({
      platform: 'android',
      nativeModule: {isAvailable: true, shareText},
    })

    await expect(shareUrl('https://bsky.app/x')).resolves.toEqual({
      status: 'shared',
      target: 'com.whatsapp',
    })
    expect(shareText).toHaveBeenCalledWith('https://bsky.app/x')
    expect(rnShare).not.toHaveBeenCalled()
  })

  it('falls back to React Native Share on Android without the native module', async () => {
    const rnShare = jest.spyOn(Share, 'share').mockResolvedValueOnce({
      action: Share.sharedAction,
      activityType: undefined,
    })
    const shareUrl = loadShareUrl({platform: 'android'})

    await expect(shareUrl('https://bsky.app/x')).resolves.toBeUndefined()
    expect(rnShare).toHaveBeenCalledWith({message: 'https://bsky.app/x'})
  })
})

it('web URL share settles before clipboard, while simple text waits for it', async () => {
  jest.doMock('#/env', () => ({IS_IOS: false, IS_ANDROID: false}))
  jest.doMock('@bsky.app/expo-bluesky-swiss-army', () => ({
    Share: {isAvailable: false},
  }))
  const complete: Array<() => void> = []
  const clipboard = jest.fn(
    (_text: string) => new Promise<void>(resolve => complete.push(resolve)),
  )
  jest.doMock('expo-clipboard', () => ({setStringAsync: clipboard}))
  const {i18n}: typeof import('@lingui/core') = require('@lingui/core')
  i18n.loadAndActivate({locale: 'en', messages: {}})
  const sharing: typeof import('./sharing') = require('./sharing')
  const toast = require('#/components/Toast') as {show: jest.Mock}
  await expect(sharing.shareUrl('https://bsky.app/x')).resolves.toBeUndefined()
  expect(clipboard).toHaveBeenCalledWith('https://bsky.app/x')
  expect(toast.show).toHaveBeenCalledTimes(1)
  let settled = false
  const pending = sharing.simpleShareText('text').then(() => {
    settled = true
  })
  await Promise.resolve()
  expect(settled).toBe(false)
  expect(toast.show).toHaveBeenCalledTimes(1)
  complete[0]?.()
  complete[1]?.()
  await pending
  expect(toast.show).toHaveBeenCalledTimes(2)
})

it('native sharing rejects with the raw reason without inspecting its exception tag', async () => {
  const raw = {
    get RE_EXN_ID() {
      throw new Error('must not inspect native reason')
    },
  }
  jest.spyOn(Share, 'share').mockRejectedValueOnce(raw)
  const shareUrl = loadShareUrl({platform: 'ios'})
  await expect(shareUrl('https://bsky.app/x')).rejects.toBe(raw)
})
