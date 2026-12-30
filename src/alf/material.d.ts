import {type Theme} from '@bsky.app/alf'
import {type MaterialColors} from '@expo/ui/jetpack-compose'
export function getMaterialColors(theme: Theme): Partial<MaterialColors>
export function useMaterialTheme(): {
  colorScheme: Theme['scheme']
  colorOverrides: Partial<MaterialColors>
}
