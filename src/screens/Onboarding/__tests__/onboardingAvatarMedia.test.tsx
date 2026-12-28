import {createElement} from 'react'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, render} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {StepProfile} from '../StepProfile'
import {type AvatarPresentation} from '../StepProfile/AvatarPresentation'
import {avatarColors, emojiItems} from '../StepProfile/OnboardingAvatarTypes'
type Props = Parameters<typeof AvatarPresentation>[0]
const mockTrace: unknown[] = []
const mockReason = Symbol('native rejection')
const mockMarker = Symbol('avatar field')
const mockImage = {
  mime: 'image/jpeg',
  height: 120,
  width: 240,
  path: 'synthetic://image',
  size: 10,
}
const mockCreator = {emoji: emojiItems.arc, backgroundColor: avatarColors[0]}
let mockState = {
  profileStepResults: {
    image: undefined as typeof mockImage | undefined,
    creatorState: mockCreator,
    isCreatedAvatar: false,
  },
}
let mockNative = true
let mockFailure = ''
let mockProps: Props
const mockPermission = () => {
  mockTrace.push('permission')
  return mockOutcome('permission', mockFailure !== 'denied')
}
const mockNotify = () => {
  mockTrace.push('notify')
  return Promise.resolve()
}
const mockDispatch = (a: unknown) => mockTrace.push(['dispatch', a])
const mockAnalytics = {
  metric: (name: string, props: unknown) =>
    mockTrace.push(['metric', name, props]),
}
const mockControl = {
  id: 'synthetic',
  ref: {current: null},
  open: () => mockTrace.push('open'),
  close: () => mockTrace.push('close'),
}
function mockOutcome<T>(phase: string, value: T): Promise<T> {
  if (mockFailure === phase) {
    // oxlint-disable-next-line typescript/prefer-promise-reject-errors -- raw native rejection oracle
    return Promise.reject(mockReason)
  }
  return Promise.resolve(value)
}
const mockSheet = async <T,>(p: Promise<T>) => {
  mockTrace.push('sheet:start')
  const v = await p
  mockTrace.push('sheet:end')
  return v
}
jest.mock('#/analytics', () => ({useAnalytics: () => mockAnalytics}))
jest.mock('#/alf', () => ({
  useTheme: () => ({}),
  useBreakpoints: () => ({gtMobile: false}),
  atoms: new Proxy({}, {get: () => ({})}),
}))
jest.mock('#/env', () => ({
  get IS_WEB() {
    return !mockNative
  },
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/screens/Onboarding/state', () => ({
  useOnboardingInternalState: () => ({
    state: mockState,
    dispatch: mockDispatch,
  }),
}))
jest.mock('#/lib/hooks/usePermissions', () => ({
  usePhotoLibraryPermission: () => ({
    requestPhotoAccessIfNeeded: mockPermission,
  }),
}))
jest.mock('#/lib/notifications/notifications', () => ({
  useRequestNotificationsPermission: () => mockNotify,
}))
jest.mock('#/components/Dialog', () => ({useDialogControl: () => mockControl}))
jest.mock('#/components/Dialog/DialogSheetWrapper', () => ({
  useSheetWrapper: () => mockSheet,
}))
jest.mock('#/lib/constants', () => ({
  IMAGE_SIZE_CONFIG_2K_1MB: {maxDimension: 2048, maxSize: 1000000},
}))
jest.mock('#/lib/media/uriSize', () => ({
  getUriSize: (uri: string) => {
    mockTrace.push(['size', uri])
    return mockOutcome('size', 10)
  },
}))
jest.mock('#/lib/media/picker', () => ({
  openCropper: (opts: unknown) => {
    mockTrace.push(['crop', opts])
    return mockOutcome('crop', {...mockImage, path: 'synthetic://cropped'})
  },
}))
jest.mock('#/lib/media/manip', () => ({
  compressIfNeeded: (image: unknown, config: unknown) => {
    mockTrace.push(['compress', image, config])
    return mockOutcome('compress', image)
  },
}))
jest.mock('#/lib/strings/errors', () => ({
  isCancelledError: (reason: unknown) => {
    mockTrace.push(['cancelled', reason])
    return false
  },
}))
jest.mock('#/logger', () => ({
  logger: {error: (...a: unknown[]) => mockTrace.push(['log', ...a])},
}))
jest.mock('expo-image', () => ({
  Image: {
    prefetch: (p: string) => {
      mockTrace.push(['prefetch', p])
      return mockOutcome('prefetch', true)
    },
  },
}))
jest.mock('expo-image-picker', () => ({
  UIImagePickerPreferredAssetRepresentationMode: {Automatic: 'automatic'},
  launchImageLibraryAsync: (opts: unknown) => {
    mockTrace.push(['launch', opts])
    return mockOutcome('picker', {
      assets: mockFailure === 'empty' ? null : [{uri: 'synthetic://asset'}],
    })
  },
}))
jest.mock('expo-image-manipulator', () => ({
  SaveFormat: {JPEG: 'jpeg'},
  ImageManipulator: {
    manipulate: (p: string) => {
      mockTrace.push(['manipulate', p])
      return {
        renderAsync: () => {
          mockTrace.push('render')
          return mockOutcome('render', {
            get height() {
              mockTrace.push('height')
              return 120
            },
            get width() {
              mockTrace.push('width')
              return 240
            },
            saveAsync: (opts: unknown) => {
              mockTrace.push(['save', opts])
              return mockOutcome('save', {
                get uri() {
                  mockTrace.push('uri')
                  return 'synthetic://image'
                },
              })
            },
          })
        },
      }
    },
  },
}))
jest.mock('../StepProfile/AvatarPresentation', () => {
  const make = (p: Props) => {
    mockProps = p
    return null
  }
  return {make, AvatarPresentation: make}
})
async function run(
  Component: typeof StepProfile,
  phase: string,
  native: boolean,
  action: 'library' | 'continue' | 'done' = 'library',
) {
  mockTrace.length = 0
  mockFailure = phase
  mockNative = native
  mockState = {
    profileStepResults: {
      image:
        action === 'continue' && phase === 'uploaded' ? mockImage : undefined,
      creatorState: mockCreator,
      isCreatedAvatar: action !== 'library',
    },
  }
  const i18n = setupI18n({locale: 'de', messages: {de}})
  const screen = render(
    createElement(I18nProvider, {i18n}, createElement(Component)),
  )
  const initialKeys = Reflect.ownKeys(mockProps.value.avatar)
  act(() => {
    mockProps.value.setAvatar(prev => ({
      ...prev,
      [mockMarker]: 7,
      other: 'preserved',
    }))
  })
  if (action === 'continue' && phase !== 'missing' && phase !== 'uploaded')
    mockProps.canvasRef.current = {
      capture: () => {
        mockTrace.push('capture')
        return mockOutcome('capture', 'synthetic://canvas')
      },
    }
  if (phase === 'uploaded')
    act(() => {
      mockProps.value.setAvatar(prev => ({...prev, useCreatedAvatar: false}))
    })
  let reason: unknown
  let settled = false
  await act(async () => {
    const callback =
      action === 'library'
        ? mockProps.openLibrary
        : action === 'continue'
          ? mockProps.onContinue
          : mockProps.onDoneCreating
    const pending = Promise.resolve(callback()).then(
      () => {
        settled = true
      },
      e => {
        settled = true
        reason = e
      },
    )
    for (let i = 0; i < 20; i++) {
      await Promise.resolve()
      mockTrace.push(['turn', i, settled])
    }
    await pending
  })
  const {avatar} = mockProps.value
  const out = {
    initialKeys,
    trace: [...mockTrace],
    avatar,
    keys: Reflect.ownKeys(avatar),
    imageKeys: avatar.image && Object.keys(avatar.image),
    error: mockProps.error,
    reason,
  }
  screen.unmount()
  return out
}
test('native upload order and exact open-state spread', async () => {
  const result = await run(StepProfile, 'success', true)
  const trace = result.trace.filter(x => !Array.isArray(x) || x[0] !== 'turn')
  expect(trace).toEqual([
    'notify',
    'permission',
    [
      'launch',
      {
        exif: false,
        shouldDownloadFromNetwork: true,
        mediaTypes: ['images'],
        quality: 1,
        aspect: [1, 1],
        legacy: true,
        preferredAssetRepresentationMode: 'automatic',
      },
    ],
    'sheet:start',
    'sheet:start',
    'sheet:end',
    ['manipulate', 'synthetic://asset'],
    'render',
    ['save', {format: 'jpeg', compress: 1}],
    'height',
    'width',
    'uri',
    'uri',
    ['size', 'synthetic://image'],
    'sheet:end',
    ['crop', {imageUri: 'synthetic://image', shape: 'circle', aspectRatio: 1}],
    [
      'compress',
      {...mockImage, path: 'synthetic://cropped'},
      {maxDimension: 2048, maxSize: 1000000},
    ],
    ['prefetch', 'synthetic://cropped'],
  ])
  expect(result.avatar.image).toEqual({
    ...mockImage,
    path: 'synthetic://cropped',
  })
  expect(result.initialKeys).toEqual([
    'image',
    'placeholder',
    'backgroundColor',
    'useCreatedAvatar',
  ])
  expect(result.avatar.useCreatedAvatar).toBe(false)
  expect(
    Object.getOwnPropertyDescriptor(result.avatar, mockMarker)?.value,
  ).toBe(7)
  expect(result.error).toBe('')
})
test.each(['permission', 'picker', 'compress', 'prefetch'])(
  'raw rejection identity %s',
  async phase => {
    expect((await run(StepProfile, phase, true)).reason).toBe(mockReason)
  },
)
test.each(['denied', 'empty', 'render', 'save', 'size'])(
  'no avatar for %s',
  async phase => {
    const result = await run(StepProfile, phase, true)
    expect(result.reason).toBeUndefined()
    expect(result.avatar.image).toBeUndefined()
    expect(result.trace).not.toContainEqual(['prefetch', 'synthetic://cropped'])
    if (['render', 'save', 'size'].includes(phase))
      expect(result.error).not.toBe('')
  },
)
test('raw crop failure retains image and logs native cause', async () => {
  const result = await run(StepProfile, 'crop', true)
  expect(result.trace).toContainEqual([
    'log',
    'Failed to crop avatar in onboarding',
    {error: mockReason},
  ])
  expect(result.avatar.image).toEqual(mockImage)
  expect(result.imageKeys).toEqual(['mime', 'height', 'width', 'path', 'size'])
})
test('web skips native crop and prefetch', async () => {
  const result = await run(StepProfile, 'success', false)
  expect(result.avatar.image).toEqual(mockImage)
  expect(
    result.trace.some(
      x => Array.isArray(x) && ['crop', 'prefetch'].includes(x[0]),
    ),
  ).toBe(false)
})
test.each(['uploaded', 'missing', 'canvas'])(
  'continue dispatch %s',
  async phase => {
    const result = await run(StepProfile, phase, true, 'continue')
    const actions = result.trace.filter(
      x => Array.isArray(x) && x[0] === 'dispatch',
    )
    expect(actions.at(-1)).toEqual(['dispatch', {type: 'next'}])
    expect(actions).toHaveLength(phase === 'missing' ? 1 : 2)
    if (phase !== 'missing')
      expect(actions[0]).toEqual([
        'dispatch',
        {
          type: 'setProfileStepResults',
          image: phase === 'uploaded' ? mockImage : undefined,
          imageUri:
            phase === 'uploaded' ? mockImage.path : 'synthetic://canvas',
          imageMime: 'image/jpeg',
          isCreatedAvatar: phase !== 'uploaded',
          creatorState: mockCreator,
        },
      ])
    expect(result.trace).toContainEqual([
      'metric',
      'onboarding:profile:nextPressed',
      {},
    ])
  },
)
test('capture failure rejects raw without advancing', async () => {
  const result = await run(StepProfile, 'capture', true, 'continue')
  expect(result.reason).toBe(mockReason)
  expect(result.trace.some(x => Array.isArray(x) && x[0] === 'dispatch')).toBe(
    false,
  )
})
test('created avatar preserves open record', async () => {
  const result = await run(StepProfile, 'success', true, 'done')
  expect(result.avatar.useCreatedAvatar).toBe(true)
  expect(result.avatar.image).toBeUndefined()
  expect(
    Object.getOwnPropertyDescriptor(result.avatar, mockMarker)?.value,
  ).toBe(7)
  expect(result.trace).toContain('close')
})
