import {StyleSheet as MockStyleSheet, Text, View} from 'react-native'
import {renderAsync} from '@testing-library/react-native'

import * as Skeleton from './Skeleton'

const mockFonts = {scaleMultiplier: 1.5, family: 'theme'}
const mockFlags = {opaque: Symbol('flags')}
const mockTheme = {atoms: {bg_contrast_50: {backgroundColor: 'grey'}}}

jest.mock('#/alf', () => ({
  atoms: {
    text_sm: {fontSize: 12},
    text_md: {fontSize: 14},
    leading_snug: {lineHeight: 1.25},
    flex_grow: {flexGrow: 1},
    flex_row: {flexDirection: 'row'},
    rounded_md: {borderRadius: 8},
    rounded_full: {borderRadius: 999},
    justify_center: {justifyContent: 'center'},
    align_center: {alignItems: 'center'},
  },
  flatten: (style: Parameters<typeof MockStyleSheet.flatten>[0]) =>
    MockStyleSheet.flatten(style) ?? {},
  useAlf: () => ({fonts: mockFonts, flags: mockFlags, theme: mockTheme}),
  useTheme: () => mockTheme,
  applyFonts:
    jest.requireActual<typeof import('#/alf/fonts')>('#/alf/fonts').applyFonts,
}))

test('text skeleton uses actual ALF normalization and retains width separately from font styles', async () => {
  const rendered = await renderAsync(
    <Skeleton.Text
      blend
      style={[
        {fontSize: 20, width: '50%'},
        {fontWeight: '600', lineHeight: 1.25},
      ]}
    />,
  )
  const [outer, inner] = rendered.UNSAFE_getAllByType(View)
  expect(outer?.props.style).toEqual([
    {flexGrow: 1},
    {maxWidth: '50%', paddingVertical: 38 * 0.15},
  ])
  expect(inner?.props.style).toEqual([
    {borderRadius: 8},
    {backgroundColor: 'grey'},
    {height: 38 * 0.7, opacity: 0.6},
    {
      fontSize: 30,
      fontWeight: '600',
      fontFamily: 'InterVariable',
      fontVariant: ['no-contextual'],
    },
  ])
  await rendered.unmountAsync()
})

test('absolute and explicit zero line heights are not relative or defaulted', async () => {
  const rendered = await renderAsync(
    <Skeleton.Text style={{fontSize: 20, lineHeight: 40}} />,
  )
  let [outer, inner] = rendered.UNSAFE_getAllByType(View)
  expect(outer?.props.style).toEqual([
    {flexGrow: 1},
    {maxWidth: undefined, paddingVertical: 6},
  ])
  expect((inner?.props.style as unknown[] | undefined)?.[2]).toEqual({
    height: 28,
    opacity: 1,
  })
  await rendered.rerenderAsync(
    <Skeleton.Text style={{fontSize: 20, lineHeight: 0}} />,
  )
  ;[outer, inner] = rendered.UNSAFE_getAllByType(View)
  expect(outer?.props.style).toEqual([
    {flexGrow: 1},
    {maxWidth: undefined, paddingVertical: 0},
  ])
  expect((inner?.props.style as unknown[] | undefined)?.[2]).toEqual({
    height: 0,
    opacity: 1,
  })
  await rendered.unmountAsync()
})

test('circle, pill, block and layout retain dimensions, blend and child behavior', async () => {
  const style = {margin: 2}
  const rendered = await renderAsync(
    <Skeleton.Col style={style}>
      <Skeleton.Row>
        <Skeleton.Circle size={22} blend style={style}>
          <Text>inside</Text>
        </Skeleton.Circle>
        <Skeleton.Pill size={10} />
        <Skeleton.Block blend style={style} />
      </Skeleton.Row>
    </Skeleton.Col>,
  )
  const [col, row, circle, pill, block] = rendered.UNSAFE_getAllByType(View)
  expect(col?.props.style).toEqual([{flexGrow: 1}, style])
  expect(row?.props.style).toEqual([{flexDirection: 'row'}, undefined])
  expect(circle?.props.style).toEqual([
    {justifyContent: 'center'},
    {alignItems: 'center'},
    {borderRadius: 999},
    {backgroundColor: 'grey'},
    {width: 22, height: 22, opacity: 0.6},
    style,
  ])
  expect(pill?.props.style).toEqual([
    {borderRadius: 999},
    {backgroundColor: 'grey'},
    {width: 10 * 1.618, height: 10, opacity: 1},
    undefined,
  ])
  expect(block?.props.style).toEqual([
    {borderRadius: 8},
    {backgroundColor: 'grey'},
    {opacity: 0.6},
    style,
  ])
  expect(rendered.getByText('inside')).toBeTruthy()
  await rendered.unmountAsync()
})
