import {type ReactElement} from 'react'

import {type Screen} from '#/components/dialogs/EmailDialog/EmailDialogTypes'
import {type StatefulControl} from '#/components/dialogs/GlobalDialogControls'

export type {Screen} from '#/components/dialogs/EmailDialog/EmailDialogTypes'
export {ScreenID as EmailDialogScreenID} from '#/components/dialogs/EmailDialog/EmailDialogTypes'
export function useEmailDialogControl(): StatefulControl<Screen>
export function EmailDialog(): ReactElement
