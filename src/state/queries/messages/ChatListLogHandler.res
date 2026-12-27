module Types = GroupChatQueryTypes
module Log = ChatListLogTypes
module Updates = ChatListLogUpdates
module Core = ConversationListCore
module Cache = ConversationListCache
module Requests = ListConversationRequests

type context = {
  queryClient: ReactQuery.client,
  refetch: Throttle.t,
  invalidateUnread: Throttle.t,
  currentConvoId: option<string>,
  currentDid: option<string>,
}

let invalidateConvo = (ctx, id) =>
  ReactQuery.invalidateQueries(
    ctx.queryClient,
    {queryKey: ConversationQueries.\"RQKEY"(id)},
  )->ignore

let updateConvoInAllLists = (ctx, id, f) => {
  ReactQuery.setQueriesData(ctx.queryClient, {queryKey: [Core.rootKey]}, old =>
    Core.update(id, old, f)
  )->ignore
  ReactQuery.setQueriesData(ctx.queryClient, {queryKey: [Requests.\"RQKEY_ROOT"]}, old =>
    Requests.optimisticUpdate(id, old, f)
  )->ignore
}

let mutateConvoView = (ctx, id, f) => {
  ReactQuery.updateQueryData(ctx.queryClient, ConversationQueries.\"RQKEY"(id), old =>
    switch old {
    | Nullable.Value(convo) => f(convo)->Nullable.make
    | _ => old
    }
  )->ignore
  updateConvoInAllLists(ctx, id, f)
}

let deleteConvoFromAllLists = (ctx, id) => {
  ReactQuery.setQueriesData(ctx.queryClient, {queryKey: [Core.rootKey]}, old =>
    Core.optimisticDelete(id, old)
  )->ignore
  ReactQuery.setQueriesData(ctx.queryClient, {queryKey: [Requests.\"RQKEY_ROOT"]}, old =>
    Requests.optimisticDelete(id, old)
  )->ignore
}

let handleMemberAdded = (ctx, id, did, relatedProfiles, rev) =>
  switch JsArray.findRaw(relatedProfiles, profile => ProfileModeration.did(profile) == did) {
  | Nullable.Value(newMember) =>
    // An optimistic add may have already bumped the group member count.
    let alreadyKnown = switch ReactQuery.getQueryData(
      ctx.queryClient,
      ListConvoMembers.listConvoMembersQueryKey(id),
    ) {
    | Nullable.Value(members) => members->Array.some(member => ProfileModeration.did(member) == did)
    | _ => false
    }
    GroupMemberCache.updateMembers(ctx.queryClient, id, list =>
      list->Array.some(member => ProfileModeration.did(member) == did)
        ? list
        : JsArray.concatValue(list, newMember)
    )
    mutateConvoView(
      ctx,
      id,
      Updates.withRevGuard(rev, Updates.addMemberToConvoView(newMember, rev, alreadyKnown, _), _),
    )
  | _ => ()
  }

let handleMemberRemoved = (ctx, id, did, rev) => {
  // A missing full member list is not evidence that the optimistic remove ran.
  let alreadyRemoved = switch ReactQuery.getQueryData(
    ctx.queryClient,
    ListConvoMembers.listConvoMembersQueryKey(id),
  ) {
  | Nullable.Value(members) =>
    !(members->Array.some(member => ProfileModeration.did(member) == did))
  | _ => false
  }
  GroupMemberCache.updateMembers(ctx.queryClient, id, list =>
    list->Array.filter(member => ProfileModeration.did(member) != did)
  )
  mutateConvoView(
    ctx,
    id,
    Updates.withRevGuard(rev, Updates.removeMemberFromConvoView(did, rev, alreadyRemoved, _), _),
  )
}

let findAcross = (id, entries: Cache.snapshot<Types.listData>) => {
  let found = ref(Nullable.null)
  for entry of Array.asIterable(entries) {
    let (_, data) = entry
    switch data {
    | Nullable.Value(data) =>
      found := Core.findConvo(id, data)
      if JsValue.isTruthy(found.contents) {
        break
      }
    | _ => ()
    }
  }
  found.contents
}

let moveToTop = (updatedConvo: Types.convo, old) =>
  Cache.mapRowsWithIndex(old, (rows, index) => {
    let filtered = rows->Array.filter(row => row.id != updatedConvo.id)
    if index == 0 {
      let first = [updatedConvo]
      JsArray.pushSpread(first, filtered)->ignore
      first
    } else {
      filtered
    }
  })

type convoTagSeed = {@as("$type") requestTag: string}
type pageRequests = {@as("requests") nextRequests: array<Requests.requestItem>}
type requestPages = {@as("pages") nextPages: array<Requests.page>}

let moveInRequests = (updatedConvo: Types.convo, old: Nullable.t<Requests.data>) =>
  switch old {
  | Nullable.Value(data) =>
    // The tag is the first source, so any existing SDK tag is spread over it.
    let typedConvo =
      Types.copyUpdate({requestTag: "chat.bsky.convo.defs#convoView"}, () =>
        updatedConvo
      )->JsValue.toUnknown
    Types.copyUpdate(data, () => {
      nextPages: data.pages->JsArray.mapWithIndex((page, index) =>
        Types.copyUpdate(
          page,
          () => {
            nextRequests: {
              let filtered = page.requests->Array.filter(
                item =>
                  switch LexiconBindings.asType(Requests.convoSchema, item) {
                  | Nullable.Value(convo) => convo.id != updatedConvo.id
                  | _ => true
                  },
              )
              if index == 0 {
                let first = [typedConvo]
                JsArray.pushSpread(first, filtered)->ignore
                first
              } else {
                filtered
              }
            },
          },
        )
      ),
    })->Nullable.make
  | _ => old
  }

let createMessage = (ctx, log: Log.messageLog) => {
  let entries: Cache.snapshot<Types.listData> = Cache.snapshot(ctx.queryClient, [Core.rootKey])
  switch findAcross(log.convoId, entries) {
  | Nullable.Value(convo) if log.rev > Log.revision(convo) =>
    let updated = Updates.newMessageUpdate(log, convo, ctx.currentConvoId, ctx.currentDid)
    let predicate = Core.convoPredicate(updated)
    ReactQuery.updateMatchingKey(
      ctx.queryClient,
      {matchingKey: Core.partialReadKey(#all, #unread), keyPredicate: predicate},
      old =>
        switch old {
        | Nullable.Value(_) => moveToTop(updated, old)
        | _ =>
          Nullable.make(
            ({pageParams: [None], pages: [{convos: [updated], cursor: None}]}: Types.listData),
          )
        },
    )->ignore
    switch Core.rowStatus(updated) {
    | "accepted" =>
      ReactQuery.updateMatchingKey(
        ctx.queryClient,
        {matchingKey: Core.partialKey(#accepted), keyPredicate: predicate},
        old => moveToTop(updated, old),
      )->ignore
    | "request" =>
      ReactQuery.updateMatchingKey(
        ctx.queryClient,
        {matchingKey: Core.partialKey(#request), keyPredicate: predicate},
        old => moveToTop(updated, old),
      )->ignore
      ReactQuery.setQueriesData(ctx.queryClient, {queryKey: [Requests.\"RQKEY_ROOT"]}, old =>
        moveInRequests(updated, old)
      )->ignore
    | _ => ()
    }
  | Nullable.Value(_) => () // Already applied, or an older log than the fetched row.
  | _ => ctx.refetch() // No cached row; refetch but continue processing the batch.
  }
}

let acceptConvo = (ctx, log: Log.base) => {
  let entries: Cache.snapshot<Types.listData> = Cache.snapshot(
    ctx.queryClient,
    Core.partialKey(#request),
  )
  switch findAcross(log.convoId, entries) {
  | Nullable.Value(convo) if log.rev > Log.revision(convo) =>
    let accepted = Updates.accept(log.rev, convo)
    // Update every existing copy, including all-status caches, before removing
    // request rows, so later messages cannot resurrect a stale request.
    updateConvoInAllLists(
      ctx,
      log.convoId,
      Updates.withRevGuard(log.rev, Updates.accept(log.rev, _), _),
    )
    ReactQuery.setQueriesData(ctx.queryClient, {queryKey: Core.partialKey(#request)}, old =>
      Core.optimisticDelete(log.convoId, old)
    )->ignore
    ReactQuery.setQueriesData(ctx.queryClient, {queryKey: [Requests.\"RQKEY_ROOT"]}, old =>
      Requests.optimisticDelete(log.convoId, old)
    )->ignore
    ReactQuery.updateMatchingKey(
      ctx.queryClient,
      {matchingKey: Core.partialKey(#accepted), keyPredicate: Core.convoPredicate(accepted)},
      old =>
        switch old {
        | Nullable.Value(_) => moveToTop(accepted, old)
        | _ =>
          ctx.refetch()
          old
        },
    )->ignore
  | Nullable.Value(_) => ()
  | _ => ctx.refetch()
  }
}

let memberAdded = (ctx, schema, log: Log.memberAddedLog) => {
  Log.handle(schema, log.message.data, data =>
    handleMemberAdded(ctx, log.convoId, data.Log.member.did, log.relatedProfiles, log.rev)
  )
  invalidateConvo(ctx, log.convoId)
  ctx.refetch()
}

let memberRemoved = (ctx, schema, log: Log.memberLog) => {
  Log.handle(schema, log.message.data, data =>
    handleMemberRemoved(ctx, log.convoId, data.Log.member.did, log.rev)
  )
  invalidateConvo(ctx, log.convoId)
  ctx.refetch()
}

let handleLog = (ctx, raw) =>
  switch Log.tag(raw) {
  | Nullable.Value(
      "chat.bsky.convo.defs#logBeginConvo"
      | "chat.bsky.convo.defs#logCreateJoinLink"
      | "chat.bsky.convo.defs#logEditJoinLink"
      | "chat.bsky.convo.defs#logEnableJoinLink"
      | "chat.bsky.convo.defs#logDisableJoinLink"
      | "chat.bsky.convo.defs#logEditGroup"
      | "chat.bsky.convo.defs#logOutgoingJoinRequest",
    ) =>
    ctx.refetch()
  | Nullable.Value("chat.bsky.convo.defs#logLeaveConvo") =>
    Log.handle(Log.logLeaveConvo, raw, log => {
      deleteConvoFromAllLists(ctx, log.convoId)
      JoinLinks.invalidateJoinLinkPreviewsForConvo(ctx.queryClient, log.convoId)->ignore
    })
  | Nullable.Value("chat.bsky.convo.defs#logDeleteMessage") =>
    Log.handle(Log.logDeleteMessage, raw, log =>
      updateConvoInAllLists(
        ctx,
        log.convoId,
        Updates.withRevGuard(log.rev, Updates.deleteMessage(log, _), _),
      )
    )
  | Nullable.Value("chat.bsky.convo.defs#logCreateMessage") =>
    Log.handle(Log.logCreateMessage, raw, createMessage(ctx, _))
  | Nullable.Value("chat.bsky.convo.defs#logReadMessage") =>
    Log.handle(Log.logReadMessage, raw, log =>
      updateConvoInAllLists(
        ctx,
        log.convoId,
        Updates.withRevGuard(log.rev, Updates.markRead(log.rev, _), _),
      )
    )
  | Nullable.Value("chat.bsky.convo.defs#logReadConvo") =>
    Log.handle(Log.logReadConvo, raw, log =>
      updateConvoInAllLists(
        ctx,
        log.convoId,
        Updates.withRevGuard(log.rev, Updates.markRead(log.rev, _), _),
      )
    )
  | Nullable.Value("chat.bsky.convo.defs#logAcceptConvo") =>
    Log.handle(Log.logAcceptConvo, raw, acceptConvo(ctx, _))
  | Nullable.Value("chat.bsky.convo.defs#logMuteConvo") =>
    Log.handle(Log.logMuteConvo, raw, log =>
      mutateConvoView(
        ctx,
        log.convoId,
        Updates.withRevGuard(log.rev, Updates.setMuted(log.rev, true, _), _),
      )
    )
  | Nullable.Value("chat.bsky.convo.defs#logUnmuteConvo") =>
    Log.handle(Log.logUnmuteConvo, raw, log =>
      mutateConvoView(
        ctx,
        log.convoId,
        Updates.withRevGuard(log.rev, Updates.setMuted(log.rev, false, _), _),
      )
    )
  | Nullable.Value("chat.bsky.convo.defs#logLockConvo") =>
    Log.handle(Log.logLockConvo, raw, log => {
      mutateConvoView(
        ctx,
        log.convoId,
        Updates.withRevGuard(log.rev, Updates.setGroupLock(log.rev, "locked", _), _),
      )
      invalidateConvo(ctx, log.convoId)
    })
  | Nullable.Value("chat.bsky.convo.defs#logUnlockConvo") =>
    Log.handle(Log.logUnlockConvo, raw, log =>
      mutateConvoView(
        ctx,
        log.convoId,
        Updates.withRevGuard(log.rev, Updates.setGroupLock(log.rev, "unlocked", _), _),
      )
    )
  | Nullable.Value("chat.bsky.convo.defs#logLockConvoPermanently") =>
    Log.handle(Log.logLockConvoPermanently, raw, log =>
      mutateConvoView(
        ctx,
        log.convoId,
        Updates.withRevGuard(log.rev, Updates.setGroupLock(log.rev, "locked-permanently", _), _),
      )
    )
  | Nullable.Value("chat.bsky.convo.defs#logApproveJoinRequest") =>
    Log.handle(Log.logApproveJoinRequest, raw, log =>
      mutateConvoView(
        ctx,
        log.convoId,
        Updates.withRevGuard(log.rev, Updates.applyJoinRequestCountDelta(log.rev, -1.0, _), _),
      )
    )
  | Nullable.Value("chat.bsky.convo.defs#logRejectJoinRequest") =>
    Log.handle(Log.logRejectJoinRequest, raw, log =>
      mutateConvoView(
        ctx,
        log.convoId,
        Updates.withRevGuard(log.rev, Updates.applyJoinRequestCountDelta(log.rev, -1.0, _), _),
      )
    )
  | Nullable.Value("chat.bsky.convo.defs#logIncomingJoinRequest") =>
    Log.handle(Log.logIncomingJoinRequest, raw, log =>
      mutateConvoView(
        ctx,
        log.convoId,
        Updates.withRevGuard(log.rev, Updates.applyJoinRequestCountDelta(log.rev, 1.0, _), _),
      )
    )
  | Nullable.Value("chat.bsky.convo.defs#logReadJoinRequests") =>
    Log.handle(Log.logReadJoinRequests, raw, log =>
      mutateConvoView(
        ctx,
        log.convoId,
        Updates.withRevGuard(log.rev, Updates.markJoinRequestsRead(log.rev, _), _),
      )
    )
  | Nullable.Value("chat.bsky.convo.defs#logWithdrawIncomingJoinRequest") =>
    Log.handle(Log.logWithdrawIncomingJoinRequest, raw, log =>
      mutateConvoView(
        ctx,
        log.convoId,
        Updates.withRevGuard(log.rev, Updates.applyJoinRequestCountDelta(log.rev, -1.0, _), _),
      )
    )
  | Nullable.Value("chat.bsky.convo.defs#logWithdrawOutgoingJoinRequest") =>
    Log.handle(Log.logWithdrawOutgoingJoinRequest, raw, log =>
      ReactQuery.setQueriesData(ctx.queryClient, {queryKey: [Requests.\"RQKEY_ROOT"]}, old =>
        Requests.optimisticDeleteJoinRequest(log.convoId, old)
      )->ignore
    )
  | Nullable.Value("chat.bsky.convo.defs#logAddReaction") =>
    Log.handle(Log.logAddReaction, raw, log =>
      updateConvoInAllLists(
        ctx,
        log.convoId,
        Updates.withRevGuard(log.rev, Updates.addReaction(log, _), _),
      )
    )
  | Nullable.Value("chat.bsky.convo.defs#logRemoveReaction") =>
    Log.handle(Log.logRemoveReaction, raw, log =>
      ReactQuery.setQueriesData(ctx.queryClient, {queryKey: [Core.rootKey]}, old =>
        Core.update(
          log.convoId,
          old,
          Updates.withRevGuard(log.rev, Updates.removeReaction(log, _), _),
        )
      )->ignore
    )
  | Nullable.Value("chat.bsky.convo.defs#logAddMember") =>
    Log.handle(Log.logAddMember, raw, memberAdded(ctx, Log.systemMessageDataAddMember, _))
  | Nullable.Value("chat.bsky.convo.defs#logMemberJoin") =>
    Log.handle(Log.logMemberJoin, raw, memberAdded(ctx, Log.systemMessageDataMemberJoin, _))
  | Nullable.Value("chat.bsky.convo.defs#logRemoveMember") =>
    Log.handle(Log.logRemoveMember, raw, memberRemoved(ctx, Log.systemMessageDataRemoveMember, _))
  | Nullable.Value("chat.bsky.convo.defs#logMemberLeave") =>
    Log.handle(Log.logMemberLeave, raw, memberRemoved(ctx, Log.systemMessageDataMemberLeave, _))
  | _ => ()
  }

let onEvent = (ctx, event: ChatEventBus.event) =>
  switch event {
  | Gap(_) =>
    ctx.refetch()
    ctx.invalidateUnread()
    ReactQuery.invalidateQueries(
      ctx.queryClient,
      {queryKey: [ConversationQueries.\"RQKEY_ROOT"]},
    )->ignore
    ReactQuery.invalidateQueries(
      ctx.queryClient,
      {queryKey: [ListConvoMembers.\"RQKEY_ROOT"]},
    )->ignore
    JoinLinks.invalidateAllJoinLinkPreviews(ctx.queryClient)->ignore
  | Logs({logs}) =>
    ctx.invalidateUnread()
    for log of Array.asIterable(logs) {
      handleLog(ctx, log)
    }
  | _ => ()
  }
