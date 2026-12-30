import {type ComponentType, type PropsWithChildren} from 'react'
import {Text as MockText, View as MockView} from 'react-native'
import {setupI18n} from '@lingui/core'
import {I18nProvider} from '@lingui/react'
import {act, renderAsync, renderHook} from '@testing-library/react-native'

import {
  type CountryCode,
  getDefaultCountry,
  INTERNATIONAL_TELEPHONE_CODES,
} from '#/lib/internationalTelephoneCodes'
import {regionName} from '#/locale/localeHelpers'
import {messages as de} from '#/locale/locales/de/messages'
import {messages as en} from '#/locale/locales/en/messages'
import {
  isFindContactsFeatureEnabled,
  useIsFindContactsFeatureEnabledBasedOnGeolocation,
} from './contacts/countryAllowlist'
import {InternationalPhoneCodeSelect} from './InternationalPhoneCodeSelect'

type Item = {
  value: CountryCode
  name: string
  code: string
  label: string
  unicodeFlag: string
  svgFlag: unknown
}
type RootProps = PropsWithChildren<{
  value?: CountryCode
  onValueChange: (value: CountryCode) => void
}>
type ContentProps = {
  items: Item[]
  label: string
  renderItem: (item: Item) => React.ReactNode
}
type ValueProps = {
  placeholder: string
  webOverrideValue?: Item
  children: (item: Item) => React.ReactNode
}
type ImageProps = {
  source: unknown
  style: unknown
  accessibilityIgnoresInvertColors: boolean
}
let mockLocation: {countryCode?: string}
let mockWeb = false
let mockDev = false
const mockRoot = jest.fn((_props: RootProps) => {})
const mockContent = jest.fn((_props: ContentProps) => {})
const mockValue = jest.fn((_props: ValueProps) => {})
const mockImage = jest.fn((_props: ImageProps) => {})
const mockAtoms = new Proxy({}, {get: (_target, key) => ({atom: String(key)})})
jest.mock('#/env', () => ({
  get IS_WEB() {
    return mockWeb
  },
  get IS_DEV() {
    return mockDev
  },
}))
jest.mock('#/geolocation/geolocationProvider', () => ({
  useGeolocation: () => mockLocation,
}))
jest.mock('#/alf', () => ({
  get atoms() {
    return mockAtoms
  },
  web: (style: unknown) => (mockWeb ? style : undefined),
}))
jest.mock('expo-image', () => ({
  Image: (props: ImageProps) => {
    mockImage(props)
    return null
  },
}))
jest.mock('#/components/Select', () => ({
  Root: (props: RootProps) => {
    mockRoot(props)
    return <MockView>{props.children}</MockView>
  },
  Trigger: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  Icon: () => null,
  ValueText: (props: ValueProps) => {
    mockValue(props)
    return (
      <MockView>
        {props.webOverrideValue ? (
          props.children(props.webOverrideValue)
        ) : (
          <MockText>{props.placeholder}</MockText>
        )}
      </MockView>
    )
  },
  Content: (props: ContentProps) => {
    mockContent(props)
    return (
      <MockView>
        {props.items.slice(0, 2).map(item => props.renderItem(item))}
      </MockView>
    )
  },
  Item: ({children}: PropsWithChildren) => <MockView>{children}</MockView>,
  ItemText: ({children}: PropsWithChildren) => <MockText>{children}</MockText>,
  ItemIndicator: () => null,
  Separator: () => <MockText>separator</MockText>,
}))

const i18n = setupI18n({locale: 'en', messages: {en, de}})
const wrapper = ({children}: PropsWithChildren) => (
  <I18nProvider i18n={i18n}>{children}</I18nProvider>
)
beforeEach(() => {
  jest.clearAllMocks()
  mockLocation = {countryCode: 'de'}
  mockWeb = false
  mockDev = false
  i18n.activate('en')
})

it('preserves all 243 exact table entries, insertion order, codes and flags from the original', () => {
  const data = Object.entries(INTERNATIONAL_TELEPHONE_CODES).map(
    ([key, value]) => [key, value.code, value.unicodeFlag],
  )
  // Ordered original table data fingerprint (FNV-1a over UTF-16 code units).
  const serialized = JSON.stringify(data)
  let hash = 0xcbf29ce484222325n
  for (let i = 0; i < serialized.length; i++) {
    hash = BigInt.asUintN(
      64,
      (hash ^ BigInt(serialized.charCodeAt(i))) * 0x100000001b3n,
    )
  }
  expect(serialized.length).toBe(5067)
  expect(hash.toString(16)).toBe('4d12999108fd51ae')
  expect(Object.keys(INTERNATIONAL_TELEPHONE_CODES)).toHaveLength(243)
  expect(INTERNATIONAL_TELEPHONE_CODES.AD).toMatchObject({
    code: '+376',
    unicodeFlag: '🇦🇩',
  })
  expect(INTERNATIONAL_TELEPHONE_CODES.TC).toMatchObject({
    code: '+1 649',
    unicodeFlag: '🇹🇨',
  })
  expect(INTERNATIONAL_TELEPHONE_CODES.XK).toMatchObject({
    code: '+383',
    unicodeFlag: '🇽🇰',
  })
  const allowlisted = new Set([
    'US',
    'GB',
    'JP',
    'CA',
    'DE',
    'FR',
    'ES',
    'BR',
    'KR',
    'NL',
    'AU',
    'SE',
    'IT',
  ])
  for (const key of Object.keys(INTERNATIONAL_TELEPHONE_CODES)) {
    for (const input of [
      key,
      key.toLowerCase(),
      key[0] + key[1].toLowerCase(),
    ]) {
      expect(getDefaultCountry({countryCode: input})).toBe(key)
      expect(isFindContactsFeatureEnabled(input)).toBe(allowlisted.has(key))
    }
  }
  for (const input of [
    undefined,
    '',
    'ZZ',
    'AC',
    'TA',
    'unknown',
    '__proto__',
    'toString',
  ]) {
    expect(getDefaultCountry({countryCode: input})).toBe('US')
    expect(isFindContactsFeatureEnabled(input)).toBe(!input)
  }
  mockDev = true
  expect(isFindContactsFeatureEnabled('ZZ')).toBe(true)
})
function validatePicker(
  Picker: ComponentType<{
    value?: CountryCode
    onChange: (value: CountryCode) => void
  }>,
) {
  return describe.each([false, true])('web = %s', web => {
    it('sorts all localized countries, prioritizes geolocation, retains controlled callback and selected flag', async () => {
      mockWeb = web
      i18n.activate('de')
      const onChange = jest.fn()
      const view = await renderAsync(
        <Picker value="DE" onChange={onChange} />,
        {wrapper},
      )
      const {items} = mockContent.mock.lastCall![0]
      expect(items).toHaveLength(243)
      expect(items[0]).toMatchObject({
        value: 'DE',
        name: regionName('DE', 'de'),
        code: INTERNATIONAL_TELEPHONE_CODES.DE.code,
        unicodeFlag: '🇩🇪',
      })
      expect(items.map(x => x.value)).toEqual([
        'DE',
        ...Object.keys(INTERNATIONAL_TELEPHONE_CODES)
          .filter(key => key !== 'DE')
          .sort((a, b) =>
            regionName(a, 'de').localeCompare(regionName(b, 'de')),
          ),
      ])
      expect(
        items.every(item => item.label === item.name + ' ' + item.code),
      ).toBe(true)
      expect(mockRoot.mock.lastCall![0].value).toBe('DE')
      expect(mockRoot.mock.lastCall![0].onValueChange).toBe(onChange)
      act(() => mockRoot.mock.lastCall![0].onValueChange('US'))
      expect(onChange).toHaveBeenLastCalledWith('US')
      expect(mockValue.mock.lastCall![0].webOverrideValue).toBe(items[0])
      expect(view.getAllByText('separator')).toHaveLength(1)
      if (web) {
        expect(mockImage.mock.lastCall![0]).toMatchObject({
          style: [
            {atom: 'rounded_2xs'},
            {height: 13, aspectRatio: 4 / 3, marginRight: 6},
            {verticalAlign: 'bottom'},
          ],
          accessibilityIgnoresInvertColors: true,
        })
        expect(mockImage.mock.calls[0][0].source).toBe(
          INTERNATIONAL_TELEPHONE_CODES.DE.svgFlag,
        )
      } else {
        expect(mockImage).not.toHaveBeenCalled()
        expect(view.getAllByText('🇩🇪 ').length).toBeGreaterThan(0)
      }
      await view.rerenderAsync(<Picker value="US" onChange={onChange} />)
      expect(mockContent.mock.lastCall![0].items).toBe(items)
      expect(mockValue.mock.lastCall![0].webOverrideValue).toBe(
        items.find(item => item.value === 'US'),
      )
      await view.rerenderAsync(<Picker onChange={onChange} />)
      expect(mockValue.mock.lastCall![0].webOverrideValue).toBeUndefined()
      expect(view.getByText('+...')).toBeTruthy()
    })
  })
}

describe('port picker', () => validatePicker(InternationalPhoneCodeSelect))
it('preserves country allowlist hook lookup and fail-open missing or development policy', () => {
  mockLocation = {countryCode: 'DE'}
  expect(
    renderHook(useIsFindContactsFeatureEnabledBasedOnGeolocation).result
      .current,
  ).toBe(true)

  mockLocation = {countryCode: 'ZZ'}
  expect(
    renderHook(useIsFindContactsFeatureEnabledBasedOnGeolocation).result
      .current,
  ).toBe(false)

  mockLocation = {}
  expect(
    renderHook(useIsFindContactsFeatureEnabledBasedOnGeolocation).result
      .current,
  ).toBe(true)
})
