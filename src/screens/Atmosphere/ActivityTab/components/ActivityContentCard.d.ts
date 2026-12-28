import {type AtmosphereContent} from '#/components/atmosphere/atmosphereContent'
import {type DocumentRecommenders} from '#/components/atmosphere/standardSite/Document'
export function ActivityContentCard(props: {
  content: AtmosphereContent
  variant?: 'default' | 'compact'
  recommenders?: DocumentRecommenders
  enableAuthorBylineFallback?: boolean
}): React.ReactElement | null
