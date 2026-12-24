import {type CountryCode} from '#/lib/internationalTelephoneCodes'
export function processPhoneNumber(
  number: string,
  country: CountryCode,
):
  | {valid: true; formatted: string; countryCode: CountryCode}
  | {valid: false; reason?: string}
export function constructFullPhoneNumber(
  countryCode: CountryCode,
  phoneNumber: string,
): string
export function prettyPhoneNumber(phoneNumber: string): string
export function getCountryCodeFromPastedNumber(
  text: string,
): {countryCode: CountryCode; rest: string} | undefined
export function normalizePhoneNumber(
  rawNumber: string,
  countryCode: string | undefined,
  fallbackCountryCode: CountryCode,
): string | null
