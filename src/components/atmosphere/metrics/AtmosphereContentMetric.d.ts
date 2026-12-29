import {type AtmosphereContent} from '#/components/atmosphere/atmosphereContent'
import {type AtmosphereContentMetricContext} from './types'
type Rest = Omit<
  AtmosphereContentMetricContext,
  'tab' | 'surface' | 'uri' | 'collection' | 'authorDid'
>
type Item = Omit<AtmosphereContentMetricContext, 'tab' | 'surface'>
export function getContentMetricContextProps(
  contentType: AtmosphereContent['type'],
  view: {associatedRefs?: {uri: string}[]},
  rest: Rest,
): Item | undefined
