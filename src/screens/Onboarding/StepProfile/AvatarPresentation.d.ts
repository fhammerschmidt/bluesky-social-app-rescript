import {type useTheme} from '#/alf'
import {type useDialogControl} from '#/components/Dialog'
import {type AvatarContextValue} from './onboardingAvatarUi'
import {type PlaceholderCanvasRef} from './PlaceholderCanvas'

export function AvatarPresentation(props: {
  value: AvatarContextValue
  theme: ReturnType<typeof useTheme>
  gtMobile: boolean
  error: string
  onContinue: () => Promise<void>
  openLibrary: () => Promise<void>
  creatorControl: ReturnType<typeof useDialogControl>
  onSecondaryPress: () => void
  onDoneCreating: () => void
  canvasRef: React.RefObject<PlaceholderCanvasRef | null>
}): React.ReactNode
