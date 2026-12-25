import {type ComponentType} from 'react'

import {type VideoEmbedInnerWebProps} from './VideoEmbedInnerWeb.shared'

export {
  HLSFatalError,
  HLSUnsupportedError,
  VideoNotFoundError,
} from './VideoEmbedInnerWeb.shared'
export const VideoEmbedInnerWeb: ComponentType<VideoEmbedInnerWebProps>
export const make: typeof VideoEmbedInnerWeb
