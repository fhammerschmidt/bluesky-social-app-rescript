import {type ComponentType, type PropsWithChildren} from 'react'

import {type ViewStyleProp} from '#/alf'
import {type LinkProps} from '#/components/Link'
import {type app} from '#/lexicons'
type LabelingServiceProps = {labeler: app.bsky.labeler.defs.LabelerViewDetailed}
export const Outer: ComponentType<PropsWithChildren<ViewStyleProp>>
export const Avatar: ComponentType<{avatar?: string}>
export const Title: ComponentType<{value: string}>
export const Description: ComponentType<{value?: string; handle: string}>
export const RegionalNotice: ComponentType<{}>
export const LikeCount: ComponentType<{likeCount: number}>
export const Content: ComponentType<PropsWithChildren<{}>>
export const Default: ComponentType<LabelingServiceProps & ViewStyleProp>
export const Link: ComponentType<
  LabelingServiceProps & Pick<LinkProps, 'children'>
>
export const DefaultSkeleton: ComponentType<{}>
export const Loader: ComponentType<{
  did: string
  loading?: ComponentType<{}>
  error?: ComponentType<{error: string}>
  component: ComponentType<LabelingServiceProps>
}>
