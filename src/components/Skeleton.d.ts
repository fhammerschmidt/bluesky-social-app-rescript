import {type JSX, type ReactNode} from 'react'

import {type TextStyleProp, type ViewStyleProp} from '#/alf'
type SkeletonProps = {blend?: boolean}
export function Text(props: TextStyleProp & SkeletonProps): JSX.Element
export function Circle(
  props: ViewStyleProp & {children?: ReactNode; size: number} & SkeletonProps,
): JSX.Element
export function Pill(
  props: ViewStyleProp & {size: number} & SkeletonProps,
): JSX.Element
export function Block(props: ViewStyleProp & SkeletonProps): JSX.Element
export function Col(props: ViewStyleProp & {children?: ReactNode}): JSX.Element
export function Row(props: ViewStyleProp & {children?: ReactNode}): JSX.Element
