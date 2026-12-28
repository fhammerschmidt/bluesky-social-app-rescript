import {type ReactNode} from 'react'

import {type AtmosphereMenu} from '#/components/atmosphere/metrics/types'

export function AtmosphereShareMenu(props: {item: {uri: string}}): ReactNode
export function useAtmosphereShareMenu(
  item: {uri: string},
  menu: AtmosphereMenu,
): {
  items: ReactNode
  dialog: ReactNode
}
