import {type ComponentType} from 'react'

import {type DialogControlProps} from '#/components/Dialog'
type Props = {control: DialogControlProps; passwords: string[]}
export const AddAppPasswordDialog: ComponentType<Props>
export const make: typeof AddAppPasswordDialog
