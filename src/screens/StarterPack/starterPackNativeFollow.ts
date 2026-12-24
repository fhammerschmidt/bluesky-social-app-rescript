/**
 * Preserve native async try/catch: a JS throw or rejection may be any value.
 * The two awaited operations and synchronous continuation keep their original
 * settlement order. Application filtering, state changes and logging remain
 * typed in ReScript.
 */
export async function followStarterPackMembers<Member>(
  start: () => boolean,
  getMembers: () => Promise<Member[]>,
  getDids: (members: Member[]) => string[],
  writeFollows: (dids: string[]) => Promise<Map<string, string>>,
  onMembersError: (error: unknown) => void,
  onFollowError: (error: unknown) => void,
  onSuccess: (dids: string[], followUris: Map<string, string>) => void,
): Promise<void> {
  if (!start()) return

  let members: Member[]
  try {
    members = await getMembers()
  } catch (error) {
    onMembersError(error)
    return
  }

  const dids = getDids(members)
  let followUris: Map<string, string>
  try {
    followUris = await writeFollows(dids)
  } catch (error) {
    onFollowError(error)
    return
  }

  onSuccess(dids, followUris)
}
