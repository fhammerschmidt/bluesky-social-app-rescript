/**
 * Preserve native raw throw/rejection identity and the precise await order.
 * All SDK calls, record preparation, metrics and UI policy stay in ReScript.
 */
type Operations<PackResponse, Pack, List, Member, Setup> = {
  begin: () => void
  hasActivePack: () => boolean
  readPack: () => Promise<PackResponse>
  unpack: (response: PackResponse) => Pack
  onPackError: (reason: unknown) => void
  selectList: (pack: Pack | undefined) => List | undefined
  readMembers: (list: List) => Promise<Member[]>
  onMembersError: (reason: unknown) => void
  prepare: (pack: Pack | undefined, members: Member[] | undefined) => Setup
  save: (setup: Setup) => Promise<unknown>
  onSaveError: (reason: unknown) => void
  invalidate: () => Promise<unknown>
  onInvalidateError: (reason: unknown) => void
  complete: (pack: Pack | undefined, members: Member[] | undefined) => void
}

export async function finishOnboarding<
  PackResponse,
  Pack,
  List,
  Member,
  Setup,
>({
  begin,
  hasActivePack,
  readPack,
  unpack,
  onPackError,
  selectList,
  readMembers,
  onMembersError,
  prepare,
  save,
  onSaveError,
  invalidate,
  onInvalidateError,
  complete,
}: Operations<PackResponse, Pack, List, Member, Setup>): Promise<void> {
  begin()
  let pack: Pack | undefined
  let members: Member[] | undefined
  if (hasActivePack()) {
    try {
      const response = await readPack()
      pack = unpack(response)
    } catch (reason) {
      onPackError(reason)
    }
    const list = selectList(pack)
    try {
      if (list) {
        members = await readMembers(list)
      }
    } catch (reason) {
      onMembersError(reason)
    }
  }

  const setup = prepare(pack, members)
  try {
    await save(setup)
  } catch (reason) {
    onSaveError(reason)
  }

  await invalidate().catch(reason => {
    onInvalidateError(reason)
  })
  complete(pack, members)
}
