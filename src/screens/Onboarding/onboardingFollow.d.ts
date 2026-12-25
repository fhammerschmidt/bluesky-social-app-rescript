import {type Client} from '@atproto/lex'

import {type com} from '#/lexicons'

export function bulkWriteFollows(
  pdsClient: Client,
  appviewClient: Client,
  dids: string[],
  via?: com.atproto.repo.strongRef.Main,
): Promise<Map<string, string>>
