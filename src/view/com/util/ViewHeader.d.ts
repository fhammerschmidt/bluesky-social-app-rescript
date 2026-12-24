import {type JSX} from 'react'

/** @deprecated Use Layout.Header from #/components/Layout. */
export function ViewHeader(props: {
  title: string
  subtitle?: string
  showOnDesktop?: boolean
  showBorder?: boolean
  renderButton?: () => JSX.Element
}): JSX.Element
