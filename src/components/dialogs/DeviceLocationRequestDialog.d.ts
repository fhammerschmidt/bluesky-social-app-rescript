import type {ReactElement} from 'react'

import type {DialogOuterProps} from '#/components/Dialog'
import type {Geolocation} from '#/geolocation/types'
export type Props = {
  onLocationAcquired?: (props: {
    geolocation: Geolocation
    setDialogError: (error: string) => void
    disableDialogAction: () => void
    closeDialog: (callback?: () => void) => void
  }) => void
}

export function DeviceLocationRequestDialog(
  props: Props & {control: DialogOuterProps['control']},
): ReactElement
export const make: typeof DeviceLocationRequestDialog
