import {type ComponentType} from 'react'

import {type EmbedPlayerParams} from '#/lib/strings/embedPlayer'
export const GifEmbed: ComponentType<{
  params: EmbedPlayerParams
  thumb: string | undefined
  altText: string
  isPreferredAltText: boolean
  hideAlt?: boolean
  minMobileAspectRatio?: number
}>

export const make: typeof GifEmbed
