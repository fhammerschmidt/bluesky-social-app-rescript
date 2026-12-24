import {type ImageSource} from 'expo-image'
import {type CountryCode as LibPhoneNumberJsCountryCode} from 'libphonenumber-js'
export type CountryCode = Exclude<LibPhoneNumberJsCountryCode, 'AC' | 'TA'>
export const INTERNATIONAL_TELEPHONE_CODES: Record<
  CountryCode,
  {code: string; unicodeFlag: string; svgFlag: ImageSource | number | string}
>
export function getDefaultCountry(location?: {
  countryCode?: string
}): CountryCode
