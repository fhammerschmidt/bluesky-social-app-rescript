import {
  type ComponentType,
  createElement as mockCreateElement,
  type ReactNode,
} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {type ImagePickerAsset, type ImagePickerResult} from 'expo-image-picker'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type SelectMediaButtonProps} from './SelectMediaButton'

export const mockPhotoAccess = jest.fn(() => Promise.resolve(true))
export const mockVideoAccess = jest.fn(() => Promise.resolve(true))
export const mockOpenPicker = jest.fn(
  (_options: {
    selectionCountRemaining: number
    videoMaxDurationMs: number
  }): Promise<ImagePickerResult> =>
    Promise.resolve({canceled: true, assets: null}),
)
export const mockSheet = jest.fn(
  (promise: Promise<ImagePickerResult>) => promise,
)
export const mockToast = jest.fn(
  (_message: string, _options: {type: string}) => {},
)
export const mockBlob = jest.fn((_blob: Blob) =>
  Promise.resolve('data:image/png;base64,converted'),
)
export const mockHasCodecs = jest.fn(() => true)
export const mockFileData = new Map<string, ArrayBuffer>()
export const mockFileReads = jest.fn((uri: string) =>
  Promise.resolve(mockFileData.get(uri)!),
)
export const mockButton = jest.fn(
  (_props: {
    testID: string
    label: string
    accessibilityHint: string
    onPress: () => Promise<void>
    disabled?: boolean
    children: ReactNode
  }) => {},
)
export const mockIcon = jest.fn((_props: Record<string, unknown>) => {})

jest.mock('#/view/com/composer/state/composer', () => ({
  MAX_GALLERY_IMAGES: 10,
}))
jest.mock('#/lib/hooks/usePermissions', () => ({
  usePhotoLibraryPermission: () => ({
    requestPhotoAccessIfNeeded: mockPhotoAccess,
  }),
  useVideoLibraryPermission: () => ({
    requestVideoAccessIfNeeded: mockVideoAccess,
  }),
}))
jest.mock('#/lib/media/picker', () => ({
  openUnifiedPicker: (options: {
    selectionCountRemaining: number
    videoMaxDurationMs: number
  }) => mockOpenPicker(options),
}))
jest.mock('#/components/Dialog/DialogSheetWrapper', () => ({
  useSheetWrapper: () => mockSheet,
}))
jest.mock('#/components/Toast', () => ({
  show: (message: string, options: {type: string}) =>
    mockToast(message, options),
}))
jest.mock('#/lib/media/mediaUtil', () => ({
  ...jest.requireActual('#/lib/media/mediaUtil'),
  blobToDataUri: (blob: Blob) => mockBlob(blob),
}))
jest.mock('./videos/ComposerVideoMetadata', () => ({
  hasWebCodecs: () => mockHasCodecs(),
}))
jest.mock('expo-file-system', () => ({
  File: class {
    private readonly uri: string
    constructor(uri: string) {
      this.uri = uri
    }
    get exists() {
      return mockFileData.has(this.uri)
    }
    arrayBuffer() {
      return mockFileReads(this.uri)
    }
  },
}))
jest.mock('#/alf', () => ({
  atoms: {p_sm: {padding: 8}},
  useTheme: () => ({atoms: {text_contrast_low: {color: 'gray'}}}),
}))
jest.mock('#/components/Button', () => ({
  Button: (props: Parameters<typeof mockButton>[0]) => {
    mockButton(props)
    return mockCreateElement(
      MockView,
      {testID: props.testID},
      mockCreateElement(MockText, null, props.label),
      props.children,
    )
  },
}))
jest.mock('#/components/icons/SvgIconImage', () => ({
  Image_Stroke2_Corner2_Rounded: (props: Record<string, unknown>) => {
    mockIcon(props)
    return mockCreateElement(MockView)
  },
}))

export function resetMediaMocks() {
  jest.clearAllMocks()
  mockPhotoAccess.mockResolvedValue(true)
  mockVideoAccess.mockResolvedValue(true)
  mockOpenPicker.mockResolvedValue({canceled: true, assets: null})
  mockBlob.mockResolvedValue('data:image/png;base64,converted')
  mockHasCodecs.mockReturnValue(true)
  mockFileData.clear()
}
export function asset(
  uri: string,
  mimeType?: string,
  extra?: Partial<ImagePickerAsset>,
): ImagePickerAsset {
  return {
    uri,
    width: 10,
    height: 10,
    ...(mimeType === undefined ? {} : {mimeType}),
    ...extra,
  }
}
export function selectAssets(assets: ImagePickerAsset[]) {
  mockOpenPicker.mockResolvedValue({canceled: false, assets})
}
export async function renderMedia(
  Component: ComponentType<SelectMediaButtonProps>,
  overrides?: Partial<SelectMediaButtonProps>,
  locale = 'en',
) {
  const i18n = setupI18n({locale, messages: {en, de}})
  const onSelect = jest.fn<
    ReturnType<SelectMediaButtonProps['onSelectAssets']>,
    Parameters<SelectMediaButtonProps['onSelectAssets']>
  >()
  const props: SelectMediaButtonProps = {
    allowedAssetTypes: undefined,
    selectedAssetsCount: 0,
    onSelectAssets: onSelect,
    ...overrides,
  }
  const render = (p: SelectMediaButtonProps) => (
    <I18nProvider i18n={i18n}>
      <Component {...p} />
    </I18nProvider>
  )
  const r = await renderAsync(render(props))
  const press = () => mockButton.mock.lastCall![0].onPress()
  const translated = i18n._.bind(i18n)
  return {...r, render, props, press, onSelect, translated}
}
export function gifBytes(animated: boolean): ArrayBuffer {
  const header = [71, 73, 70, 56, 57, 97, 0, 0, 0, 0, 0, 0, 0]
  const frame = [44, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 1, 1, 0]
  return Uint8Array.from(header.concat(frame, animated ? frame : [], [59]))
    .buffer
}
export function rawBrowserFile(bytes?: ArrayBuffer) {
  const arrayBuffer = jest.fn(() =>
    Promise.resolve(bytes ?? new ArrayBuffer(0)),
  )
  return {arrayBuffer, file: {arrayBuffer} as unknown as File}
}
