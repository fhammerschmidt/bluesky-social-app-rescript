import {type ComponentType, type PropsWithChildren} from 'react'
import {type InterpretedLabelValueDefinition} from '@bsky/sdk/moderation'

import {type GroupProps} from '#/components/forms/ToggleButton'
export const Outer: ComponentType<PropsWithChildren<{}>>
export const Content: ComponentType<
  PropsWithChildren<{name: string; description: string}>
>
export const Buttons: ComponentType<{
  name: string
  values: GroupProps['values']
  onChange: GroupProps['onChange']
  ignoreLabel?: string
  warnLabel?: string
  hideLabel?: string
  disabled?: boolean
}>
export const GlobalLabelPreference: ComponentType<{
  labelDefinition: InterpretedLabelValueDefinition
  disabled?: boolean
}>
export const LabelerLabelPreference: ComponentType<{
  labelDefinition: InterpretedLabelValueDefinition
  disabled?: boolean
  labelerDid?: string
}>
