module Types = GroupChatQueryTypes
module Client = RescriptAtproto.Client

let updateGroupLink = (convo: Types.convo, transform) =>
  switch LexiconBindings.asType(Types.groupSchema, convo.kind) {
  | Nullable.Value(group) =>
    switch transform(group) {
    | Some(buildLink) =>
      Some(
        Types.copyUpdate(convo, () => {
          Types.updatedKind: Types.copyUpdate(group, (): Types.group => {
            Types.joinLink: Some(buildLink()),
          }),
        }),
      )
    | None => None
    }
  | _ => None
  }

let updateCachedLink = (queryClient, convoId, transform) =>
  ConvoCache.updateConvoOptimistic(queryClient, convoId, convo => updateGroupLink(convo, transform))

let useMutation = (
  convoId: option<string>,
  options: Types.mutationCallbacks<Types.linkResponse>,
  run,
  transform,
  invalidatePreview,
) => {
  let queryClient = ReactQuery.useQueryClient()
  let onSuccess = options.onSuccess
  let onError = options.onError
  let client = ListQueryContext.useChatClient()
  ReactQuery.useSyncOptimisticMutation({
    runOptimistic: async variables => {
      switch convoId {
      | Some(id) if JsValue.isTruthy(id) => await run(client, id, variables)
      | _ => JsError.throwWithMessage("No convoId provided")
      }
    },
    prepareOptimistic: variables =>
      switch convoId {
      | Some(id) if JsValue.isTruthy(id) =>
        Some(updateCachedLink(queryClient, id, transform(variables, _)))
      | _ => None
      },
    commitOptimistic: (data: Types.linkResponse) => {
      switch convoId {
      | Some(id) if JsValue.isTruthy(id) =>
        updateCachedLink(queryClient, id, _ => Some(() => data.joinLink))->ignore
      | _ => ()
      }
      if invalidatePreview {
        JoinLinks.invalidateJoinLinkPreviewsForCode(queryClient, data.joinLink.code)->ignore
      }
      onSuccess->Option.forEach(callback => callback(data)->ignore)
    },
    failOptimistic: (reason, _, snapshot) => {
      Types.logRawError(reason)
      switch (convoId, snapshot) {
      | (Some(id), Some(snapshot)) if JsValue.isTruthy(id) =>
        ConvoCache.rollbackConvoOptimistic(queryClient, id, snapshot)
      | _ => ()
      }
      onError->Option.forEach(callback => callback(reason)->ignore)
    },
  })
}
