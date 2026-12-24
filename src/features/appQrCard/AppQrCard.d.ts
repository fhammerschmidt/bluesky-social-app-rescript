import {type ReactElement} from 'react'

export const APP_QR_CARD_WIDTH: number
export const APP_QR_CARD_MARGIN: number
export function AppQrCard(props: {
  routeName: string
  routeParams?: object
  avoidTop?: number
  aboveBottomBar?: boolean
}): ReactElement | null
