import {
  createElement as mockCreateElement,
  type PropsWithChildren,
  useRef as mockUseRef,
} from 'react'
import {
  Keyboard,
  Pressable as MockPressable,
  StyleSheet,
  Text as MockText,
  View as MockView,
} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, fireEvent, renderAsync} from '@testing-library/react-native'

import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {type ComposerImage} from '#/state/ComposerImageState'
import {type DialogControlProps} from '#/components/Dialog'
import {type PostAction} from '../state/composer'
import {type EditImageDialogProps} from './EditImageDialog.shared'
import {EditImageDialog as WebEditImageDialog} from './EditImageDialog.web'
import {Gallery} from './Gallery'
const first: ComposerImage = {
  alt: '',
  source: {
    id: '1',
    path: 'file:///one',
    width: 200,
    height: 100,
    mime: 'image/jpeg',
  },
}
const second: ComposerImage = {
  alt: 'existing',
  source: {
    id: '2',
    path: 'file:///two',
    width: 300,
    height: 200,
    mime: 'image/jpeg',
  },
  transformed: {
    path: 'file:///transformed',
    width: 100,
    height: 100,
    mime: 'image/jpeg',
  },
  manips: {crop: {originX: 30, originY: 20, width: 90, height: 70}},
}
const changed: ComposerImage = {...first, alt: 'changed'}
let mockNative = false,
  mockIos = false,
  mockMobile = false
const mockDispatch = jest.fn((_a: PostAction) => {})
const mockMetric = jest.fn()
const mockCropImage = jest.fn((_image: ComposerImage) =>
  Promise.resolve(changed),
)
const mockManipulate = jest.fn(
  (_image: ComposerImage, _trans: unknown): Promise<ComposerImage> =>
    Promise.resolve(changed),
)
const mockOnChange = jest.fn((_image: ComposerImage) => {})
const mockOpen = jest.fn()
const mockClose = jest.fn((_cb?: () => void) => {})
const mockContext: DialogControlProps = {
  id: 'web',
  ref: {current: null},
  open: mockOpen,
  close: mockClose,
}
const mockAlt = jest.fn(
  (_props: {
    control: DialogControlProps
    image: ComposerImage
    onChange: (image: ComposerImage) => void
    sourceViewTag?: number
  }) => {},
)
const mockEdit = jest.fn(
  (_props: {
    control: DialogControlProps
    image: ComposerImage
    onChange: (image: ComposerImage) => void
  }) => {},
)
const mockImage = jest.fn(
  (_props: {
    source: {uri: string}
    style: unknown
    testID: string
    accessible: boolean
    cachePolicy: string
    contentFit: string
  }) => {},
)
const mockOuter = jest.fn(
  (_props: {control: DialogControlProps; webOptions?: object}) => {},
)
const mockButton = jest.fn(
  (_props: {
    testID?: string
    label: string
    disabled?: boolean
    onPress: () => void | Promise<void>
  }) => {},
)
const mockCrop = jest.fn(
  (_props: {
    crop?: {unit: '%'; x: number; y: number; width: number; height: number}
    aspect?: number
    circularCrop: boolean
    onChange: (
      _pixel: unknown,
      percent: {unit: '%'; x: number; y: number; width: number; height: number},
    ) => void
    onDragStart: () => void
    onDragEnd: () => void
    className: string
  }) => {},
)
const mockTheme = {
  palette: {white: 'white'},
  atoms: {border_contrast_low: {borderColor: 'gray'}},
}
jest.mock('#/env', () => ({
  get IS_IOS() {
    return mockIos
  },
  get IS_NATIVE() {
    return mockNative
  },
}))
jest.mock('#/alf', () => ({
  atoms: {
    fixed: {position: 'absolute'},
    inset_0: {top: 0, bottom: 0, left: 0, right: 0},
    rounded_full: {borderRadius: 999},
    text_md: {fontSize: 14},
  },
  tokens: {borderRadius: {md: 8}},
  useTheme: () => mockTheme,
}))
jest.mock('#/lib/hooks/useWebMediaQueries', () => ({
  useWebMediaQueries: () => ({isMobile: mockMobile}),
}))
jest.mock('#/state/ComposerImageState', () => ({
  cropImage: (image: ComposerImage) => mockCropImage(image),
  manipulateImage: (image: ComposerImage, trans: unknown) =>
    mockManipulate(image, trans),
}))
jest.mock('#/analytics', () => ({
  useAnalytics: () => ({metric: (...args: unknown[]) => mockMetric(...args)}),
}))
jest.mock('#/components/Dialog', () => ({
  useDialogControl: () => {
    const ref = mockUseRef<DialogControlProps | null>(null)
    if (!ref.current)
      ref.current = {
        id: 'control',
        ref: {current: null},
        open: jest.fn(),
        close: jest.fn(),
      }
    return ref.current
  },
  useDialogContext: () => mockContext,
  Outer: (
    props: PropsWithChildren<{
      control: DialogControlProps
      webOptions?: object
    }>,
  ) => {
    mockOuter(props)
    return props.children
  },
  Handle: () => null,
  Inner: ({header, children}: PropsWithChildren<{header: React.ReactNode}>) =>
    mockCreateElement(MockView, null, header, children),
  Header: ({
    renderLeft,
    renderRight,
    children,
  }: PropsWithChildren<{
    renderLeft: () => React.ReactNode
    renderRight: () => React.ReactNode
  }>) =>
    mockCreateElement(MockView, null, renderLeft(), children, renderRight()),
  HeaderText: ({children}: PropsWithChildren) =>
    mockCreateElement(MockText, null, children),
}))
jest.mock('#/components/Button', () => ({
  Button: (props: PropsWithChildren<Parameters<typeof mockButton>[0]>) => {
    mockButton(props)
    return mockCreateElement(
      MockPressable,
      {
        testID: props.testID,
        accessibilityLabel: props.label,
        disabled: props.disabled,
        onPress: props.onPress,
      },
      props.children,
    )
  },
  ButtonText: ({children}: PropsWithChildren) =>
    mockCreateElement(MockText, null, children),
  ButtonIcon: () => null,
}))
jest.mock('#/components/Loader', () => ({Loader: () => null}))
jest.mock('#/components/Typography', () => ({Text: MockText}))
jest.mock('#/components/Admonition', () => ({
  Admonition: ({children}: PropsWithChildren) =>
    mockCreateElement(MockText, null, children),
}))
jest.mock('#/components/MediaInsetBorder', () => ({
  MediaInsetBorder: () => null,
}))
jest.mock('expo-image', () => ({
  Image: (props: Parameters<typeof mockImage>[0]) => {
    mockImage(props)
    return mockCreateElement(MockView, {testID: props.testID})
  },
}))
// CSS loading is verified through Metro separately, not by the native Jest renderer.
jest.mock('react-image-crop/dist/ReactCrop.css', () => ({}))
jest.mock('react-image-crop', () => ({
  __esModule: true,
  default: (props: PropsWithChildren<Parameters<typeof mockCrop>[0]>) => {
    mockCrop(props)
    return mockCreateElement(MockView, null, props.children)
  },
}))
jest.mock('./ImageAltTextDialog', () => ({
  ImageAltTextDialog: (props: Parameters<typeof mockAlt>[0]) => {
    mockAlt(props)
    return null
  },
}))
jest.mock('./EditImageDialog', () => ({
  EditImageDialog: (props: Parameters<typeof mockEdit>[0]) => {
    mockEdit(props)
    return null
  },
}))
const i18n = setupI18n({locale: 'en', messages: {en, de}})
function wrap(children: React.ReactNode) {
  return <I18nProvider i18n={i18n}>{children}</I18nProvider>
}
beforeEach(() => {
  jest.clearAllMocks()
  mockNative = false
  mockIos = false
  mockMobile = false
  i18n.activate('en')
})
afterEach(() => {
  jest.restoreAllMocks()
})

it('keeps gallery measurement, max-four column layout, source image selection and raw dispatch identity', async () => {
  const images = [
    first,
    second,
    ...[3, 4, 5].map(i => ({
      ...first,
      source: {...first.source, id: String(i)},
    })),
  ]
  const r = await renderAsync(
    wrap(<Gallery images={images} dispatch={mockDispatch} />),
  )
  expect(r.queryByTestId('selectedPhotosView')).toBeNull()
  const layout = r
    .UNSAFE_getAllByType(MockView)
    .find(el => typeof el.props.onLayout === 'function')
  if (!layout) throw new Error('test layout missing')
  fireEvent(layout, 'layout', {
    nativeEvent: {layout: {width: 400, height: 200}},
  })
  expect(r.getAllByTestId('selectedPhotoImage')).toHaveLength(5)
  expect(mockImage.mock.calls[0][0].source.uri).toBe(first.source.path)
  expect(mockImage.mock.calls[1][0].source.uri).toBe(second.transformed?.path)
  expect(
    StyleSheet.flatten(mockImage.mock.calls[0][0].style as object),
  ).toMatchObject({width: 94, height: 94, borderRadius: 8})
  expect(r.getByTestId('selectedPhotosView').props.style).toMatchObject({
    flexWrap: 'wrap',
    gap: 8,
  })
  expect(
    r.getByText(
      'Alt text describes images for blind and low-vision users, and helps give context to everyone.',
    ),
  ).toBeTruthy()
  fireEvent.press(r.getAllByTestId('removePhotoButton')[1])
  const action = mockDispatch.mock.lastCall?.[0]
  expect(action).toEqual({type: 'embed_remove_image', image: second})
  if (action?.type === 'embed_remove_image') expect(action.image).toBe(second)
  const alt = mockAlt.mock.calls[0][0]
  act(() => alt.onChange(changed))
  const updated = mockDispatch.mock.lastCall?.[0]
  expect(updated).toEqual({type: 'embed_update_image', image: changed})
  if (updated?.type === 'embed_update_image')
    expect(updated.image).toBe(changed)
  await r.rerenderAsync(
    wrap(<Gallery images={[second]} dispatch={mockDispatch} />),
  )
  expect(
    StyleSheet.flatten(mockImage.mock.lastCall?.[0].style as object),
  ).toMatchObject({width: 250, height: 250})
  expect(
    r.queryByText(
      'Alt text describes images for blind and low-vision users, and helps give context to everyone.',
    ),
  ).toBeNull()
})

it('preserves native crop order, web editor opening and ALT dialog control', async () => {
  const dismiss = jest.spyOn(Keyboard, 'dismiss').mockImplementation(() => {})
  mockNative = true
  const r = await renderAsync(
    wrap(<Gallery images={[first]} dispatch={mockDispatch} />),
  )
  const layout = r
    .UNSAFE_getAllByType(MockView)
    .find(el => typeof el.props.onLayout === 'function')
  if (!layout) throw new Error('test layout')
  fireEvent(layout, 'layout', {
    nativeEvent: {layout: {width: 320, height: 200}},
  })
  const alt = mockAlt.mock.lastCall?.[0],
    edit = mockEdit.mock.lastCall?.[0]
  if (!alt || !edit) throw new Error('test controls')
  fireEvent.press(r.getByTestId('altTextButton'))
  expect(dismiss).toHaveBeenCalled()
  expect(alt.control.open).toHaveBeenCalled()
  await act(async () => {
    fireEvent.press(r.getByTestId('editPhotoButton'))
    await Promise.resolve()
  })
  expect(mockMetric).toHaveBeenLastCalledWith('composer:image:edit', {
    platform: 'ios',
  })
  expect(mockCropImage.mock.lastCall?.[0]).toBe(first)
  expect(mockDispatch).toHaveBeenLastCalledWith({
    type: 'embed_update_image',
    image: changed,
  })
  expect(edit.control.open).not.toHaveBeenCalled()
  mockNative = false
  // Remount for the platform branch so native React Compiler's memoized callbacks are independent.
  await r.unmountAsync()
  const web = await renderAsync(
    wrap(<Gallery images={[first]} dispatch={mockDispatch} />),
  )
  const webLayout = web
    .UNSAFE_getAllByType(MockView)
    .find(el => typeof el.props.onLayout === 'function')
  if (!webLayout) throw new Error('test web layout')
  fireEvent(webLayout, 'layout', {
    nativeEvent: {layout: {width: 320, height: 200}},
  })
  const webEdit = mockEdit.mock.lastCall?.[0]
  if (!webEdit) throw new Error('test web editor')
  fireEvent.press(web.getByTestId('editPhotoButton'))
  expect(webEdit.control.open).toHaveBeenCalled()
  expect(mockCropImage).toHaveBeenCalledTimes(1)
})

it('preserves iOS fluid-transition source tags and mobile ALT placement', async () => {
  mockIos = true
  mockMobile = true
  mockNative = true

  const images = [first, second, {...first, source: {...first.source, id: '3'}}]
  const r = await renderAsync(
    wrap(<Gallery images={images} dispatch={mockDispatch} />),
    {createNodeMock: () => ({canonical: {nativeTag: 42}})},
  )
  const layout = r
    .UNSAFE_getAllByType(MockView)
    .find(el => typeof el.props.onLayout === 'function')
  if (!layout) throw new Error('test layout')
  fireEvent(layout, 'layout', {
    nativeEvent: {layout: {width: 320, height: 200}},
  })
  const item = r
    .UNSAFE_getAllByType(MockView)
    .find(el => el.props.renderToHardwareTextureAndroid === true)
  if (!item) throw new Error('test native item')
  const ref = item.props.ref as ((node: unknown) => void) | undefined
  if (mockAlt.mock.lastCall?.[0].sourceViewTag !== 42 && ref)
    act(() => ref({canonical: {nativeTag: 42}}))
  expect(mockAlt.mock.lastCall?.[0].sourceViewTag).toBe(42)
  expect(
    StyleSheet.flatten(
      r.getAllByTestId('altTextButton')[0].props.style as object,
    ),
  ).toMatchObject({left: 4, bottom: 4})
  expect(r.getAllByTestId('selectedPhotoImage')).toHaveLength(3)
})

it('keeps web crop initialization, drag behavior, pending state and deferred raw result', async () => {
  const r = await renderAsync(
    wrap(
      <WebEditImageDialog
        control={mockContext}
        image={second}
        onChange={mockOnChange}
        circularCrop
        aspectRatio={1}
      />,
    ),
  )
  expect(mockOuter.mock.lastCall?.[0]).toMatchObject({
    control: mockContext,
    webOptions: {alignCenter: true},
  })
  expect(mockCrop.mock.lastCall?.[0]).toMatchObject({
    crop: {unit: '%', x: 10, y: 10, width: 30, height: 35},
    aspect: 1,
    circularCrop: true,
    className: 'ReactCrop--no-animate',
  })
  const crop = mockCrop.mock.lastCall?.[0]
  if (!crop) throw new Error('test crop')
  act(() => crop.onDragStart())
  expect(
    r
      .UNSAFE_getAllByType(MockView)
      .some(x =>
        JSON.stringify(x.props.style ?? {}).includes('"position":"absolute"'),
      ),
  ).toBe(true)
  act(() => crop.onDragEnd())
  expect(
    r
      .UNSAFE_getAllByType(MockView)
      .some(x =>
        JSON.stringify(x.props.style ?? {}).includes('"position":"absolute"'),
      ),
  ).toBe(false)
  act(() =>
    crop.onChange(null, {unit: '%', x: 10, y: 20, width: 30, height: 40}),
  )
  let resolve: (value: ComposerImage) => void = () => {}
  mockManipulate.mockReturnValueOnce(
    new Promise(r => {
      resolve = r
    }),
  )
  const save = mockButton.mock.calls.findLast(
    ([p]) => p.testID === 'cropImageSaveBtn',
  )?.[0]
  if (!save) throw new Error('test save')
  let pending: Promise<void> | void
  act(() => {
    pending = save.onPress()
  })
  expect(mockManipulate.mock.lastCall?.[0]).toBe(second)
  expect(mockManipulate.mock.lastCall?.[1]).toEqual({
    crop: {originX: 30, originY: 40, width: 90, height: 80},
  })
  expect(
    mockButton.mock.calls.findLast(
      ([p]) => p.testID === 'cropImageSaveBtn',
    )?.[0].disabled,
  ).toBe(true)
  expect(mockOnChange).not.toHaveBeenCalled()
  expect(mockClose).not.toHaveBeenCalled()
  await act(async () => {
    resolve(changed)
    await pending
  })
  expect(
    mockButton.mock.calls.findLast(
      ([p]) => p.testID === 'cropImageSaveBtn',
    )?.[0].disabled,
  ).toBe(false)
  expect(mockOnChange).not.toHaveBeenCalled()
  const afterClose = mockClose.mock.lastCall?.[0]
  if (!afterClose) throw new Error('test close callback')
  afterClose()
  expect(mockOnChange.mock.lastCall?.[0]).toBe(changed)
})

it('preserves zero crop, no-image save, cancel and original raw Promise rejection', async () => {
  const r = await renderAsync(
    wrap(
      <WebEditImageDialog
        control={mockContext}
        image={first}
        onChange={mockOnChange}
      />,
    ),
  )
  expect(mockCrop.mock.lastCall?.[0]).toMatchObject({
    crop: undefined,
    aspect: undefined,
    circularCrop: false,
  })
  const crop = mockCrop.mock.lastCall?.[0]
  if (!crop) throw new Error('test crop')
  act(() => crop.onChange(null, {unit: '%', x: 0, y: 0, width: 0, height: 0}))
  let save = mockButton.mock.calls.findLast(
    ([p]) => p.testID === 'cropImageSaveBtn',
  )?.[0]
  if (!save) throw new Error('test save')
  await act(async () => {
    await save?.onPress()
  })
  expect(mockManipulate).toHaveBeenLastCalledWith(first, {crop: undefined})
  const failure = new Error('crop failed')
  mockManipulate.mockRejectedValueOnce(failure)
  save = mockButton.mock.calls.findLast(
    ([p]) => p.testID === 'cropImageSaveBtn',
  )?.[0]
  if (!save) throw new Error('test save')
  await act(async () => {
    await expect(save?.onPress()).rejects.toBe(failure)
  })
  expect(
    mockButton.mock.calls.findLast(
      ([p]) => p.testID === 'cropImageSaveBtn',
    )?.[0].disabled,
  ).toBe(true)
  await r.unmountAsync()
  act(() => i18n.activate('de'))
  const empty = await renderAsync(
    wrap(<WebEditImageDialog control={mockContext} onChange={mockOnChange} />),
  )
  expect(empty.getByTestId('cropImageSaveBtn').props.accessibilityLabel).toBe(
    'Speichern',
  )
  const calls = mockManipulate.mock.calls.length
  save = mockButton.mock.calls.findLast(
    ([p]) => p.testID === 'cropImageSaveBtn',
  )?.[0]
  if (!save) throw new Error('test empty save')
  await act(async () => {
    await save?.onPress()
  })
  expect(mockManipulate).toHaveBeenCalledTimes(calls)
  fireEvent.press(empty.getByTestId('cropImageCancelBtn'))
  expect(mockClose).toHaveBeenCalled()
  // The native implementation has no crop UI; Gallery uses the separate native cropper.
  const original = jest.requireActual<{
    EditImageDialog: (props: EditImageDialogProps) => React.ReactNode
  }>('./EditImageDialog.res.js')
  expect(
    original.EditImageDialog({control: mockContext, onChange: mockOnChange}),
  ).toBeNull()
})
