import {type CountryCode} from '#/lib/internationalTelephoneCodes'
export function InternationalPhoneCodeSelect(props: {
  value?: CountryCode
  onChange: (value: CountryCode) => void
}): React.ReactNode
