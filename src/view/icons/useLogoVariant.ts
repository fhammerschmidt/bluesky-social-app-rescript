import {useKawaiiMode} from '#/state/preferences/Kawaii'

export type LogoVariant = 'default' | 'kawaii'

export function useLogoVariant(allowVariants = true): LogoVariant {
  const kawaii = useKawaiiMode()

  if (!allowVariants) return 'default'
  if (kawaii) return 'kawaii'
  return 'default'
}
