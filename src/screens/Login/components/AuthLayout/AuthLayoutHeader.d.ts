import {type ReactNode} from 'react'

import {type ButtonProps} from '#/components/Button'
export function Outer(props: {children: ReactNode}): ReactNode
export function Content(props: {children?: ReactNode}): ReactNode
export function Logo(): ReactNode
export function Slot(props: {children?: ReactNode}): ReactNode
export function BackButton(props: Partial<ButtonProps>): ReactNode
