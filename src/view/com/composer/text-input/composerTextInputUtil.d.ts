import {type RichText} from '@bsky/sdk/richtext'

import {type app} from '#/lexicons'

export type LinkFacetMatch = {
  rt: RichText
  facet: app.bsky.richtext.facet.Main
}

export function suggestLinkCardUri(
  suggestLinkImmediately: boolean,
  nextDetectedUris: Map<string, LinkFacetMatch>,
  prevDetectedUris: Map<string, LinkFacetMatch>,
  pastSuggestedUris: Set<string>,
): string | undefined
