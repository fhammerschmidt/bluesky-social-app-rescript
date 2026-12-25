import {type ComponentType, type ReactNode} from 'react'

import {type app} from '#/lexicons'
export const StandardSiteThemeProvider: ComponentType<{
  view: app.bsky.embed.external.ViewExternal
  children: ReactNode
}>
export const make: typeof StandardSiteThemeProvider
