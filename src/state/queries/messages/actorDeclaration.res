type allowIncoming = [#all | #none | #following]
type update = {allowIncoming?: allowIncoming, allowGroupInvites?: allowIncoming}
type options = {onSuccess?: unit => unit, onError?: JsPromise.reason => unit}
@get external onSuccess: options => Nullable.t<unit => unit> = "onSuccess"
@get external onError: options => Nullable.t<JsPromise.reason => unit> = "onError"
@get external incomingUpdate: update => Nullable.t<allowIncoming> = "allowIncoming"
@get external groupUpdate: update => Nullable.t<allowIncoming> = "allowGroupInvites"

type putDeclaration = {
  @as("$type") kind: [#"chat.bsky.actor.declaration"],
  allowIncoming: string,
  allowGroupInvites: string,
}

type putParams = {
  repo: string,
  collection: [#"chat.bsky.actor.declaration"],
  rkey: [#self],
  record: putDeclaration,
}

type deleteParams = {repo: string, collection: [#"chat.bsky.actor.declaration"], rkey: [#self]}

type declaration = {
  @as("$type") kind: [#"chat.bsky.actor.declaration"],
  allowIncoming: string,
  allowGroupInvites?: string,
}

type putResponse
type deleteResponse
type mutation = ReactQuery.variableMutationResult<update, putResponse>
type deleteMutation = ReactQuery.bareActionMutationResult<JsPromise.reason>

@module("#/lexicons") @scope(("com", "atproto", "repo"))
external putRecord: RescriptAtproto.Client.method<putParams, putResponse> = "putRecord"

@module("#/lexicons") @scope(("com", "atproto", "repo"))
external deleteRecord: RescriptAtproto.Client.method<deleteParams, deleteResponse> = "deleteRecord"

@module("#/lexicons") @scope(("chat", "bsky", "actor"))
external declarationSchema: RescriptAtproto.Client.recordSchema<declaration> = "declaration"

@module("#/logger") @scope("logger") external logError: JsPromise.reason => unit = "error"
@module("#/env") external isNative: bool = "IS_NATIVE"
external profileFromFields: dict<unknown> => ProfileModeration.view = "%identity"

type resolved = {allowIncoming: string, allowGroupInvites: string}

let profileChat = profile => profile->Nullable.toOption->Option.flatMap(Util.chatPrefs)

let currentIncoming = profile =>
  profileChat(profile)->Option.flatMap(chat => chat.allowIncoming->Nullable.toOption)

let currentGroup = profile =>
  profileChat(profile)->Option.flatMap(chat => chat.allowGroupInvites->Nullable.toOption)

let resolve = (update, profile) => {
  let allowIncoming = switch incomingUpdate(update) {
  | Nullable.Value(value) => (value :> string)
  | _ => currentIncoming(profile)->Option.getOr("following")
  }
  let allowGroupInvites = switch groupUpdate(update) {
  | Nullable.Value(value) => Nullable.make(value :> string)
  | _ => currentGroup(profile)->Nullable.fromOption
  }
  let allowGroupInvites = Util.resolveAllowGroupInvites(
    Nullable.make({
      ProfileModeration.allowIncoming: Nullable.make(allowIncoming),
      allowGroupInvites,
    }),
  )
  {allowIncoming, allowGroupInvites}
}

let associatedChat = profile =>
  switch ProfileModeration.rawAssociated(profile) {
  | Nullable.Value(associated) => ProfileModeration.associatedChat(associated)
  | _ => Nullable.undefined
  }

let merge = (old, resolved) =>
  if isNative {
    let associated = ProfileModeration.rawAssociated(old)
    let chat = associatedChat(old)
    let chatCopy = JsObject.assignTwo(dict{}, chat, resolved)
    let associatedCopy = JsObject.assignTwo(
      dict{},
      associated,
      dict{"chat": JsValue.toUnknown(chatCopy)},
    )
    JsObject.assignTwo(
      dict{},
      old,
      dict{"associated": JsValue.toUnknown(associatedCopy)},
    )->profileFromFields
  } else {
    let copy = dict{}
    JsObject.copyOwnEnumerableTo(copy, old)
    let associatedCopy = dict{}
    JsObject.copyOwnEnumerableTo(associatedCopy, ProfileModeration.rawAssociated(old))
    let chatCopy = dict{}
    JsObject.copyOwnEnumerableTo(chatCopy, associatedChat(old))
    JsObject.copyOwnEnumerableTo(chatCopy, resolved)
    JsObject.defineProperty(
      associatedCopy,
      JsObject.String("chat"),
      {
        value: JsValue.toUnknown(chatCopy),
        enumerable: true,
        configurable: true,
        writable: true,
      },
    )->ignore
    JsObject.defineProperty(
      copy,
      JsObject.String("associated"),
      {
        value: JsValue.toUnknown(associatedCopy),
        enumerable: true,
        configurable: true,
        writable: true,
      },
    )->ignore
    profileFromFields(copy)
  }

let requireAccount = account =>
  switch account {
  | Nullable.Value(account) if JsValue.isTruthy(account) => account
  | _ => JsError.throwWithMessage("Not signed in")
  }

let useUpdateActorDeclaration = options => {
  let onSuccess = onSuccess(options)
  let onError = onError(options)
  let queryClient = ReactQuery.useQueryClient()
  let currentAccount = ListQueryContext.useSession().currentAccount
  let pdsClient = ListQueryContext.usePdsClient()
  ReactQuery.useSyncOptionalSuccessMutation({
    mutationFn: async update => {
      let account = requireAccount(currentAccount)
      let current = ReactQuery.getQueryData(queryClient, ListQueryContext.profileKey(account.did))
      let resolved = resolve(update, current)
      let result = await RescriptAtproto.Client.call(
        pdsClient,
        putRecord,
        {
          repo: account.did,
          collection: #"chat.bsky.actor.declaration",
          rkey: #self,
          record: {
            kind: #"chat.bsky.actor.declaration",
            allowIncoming: resolved.allowIncoming,
            allowGroupInvites: resolved.allowGroupInvites,
          },
        },
      )
      result
    },
    onMutate: update => {
      switch currentAccount {
      | Nullable.Value(account) if JsValue.isTruthy(account) =>
        ReactQuery.updateQueryData(queryClient, ListQueryContext.profileKey(account.did), old =>
          switch old {
          | Nullable.Value(profile) if JsValue.isTruthy(profile) =>
            Nullable.make(merge(profile, resolve(update, old)))
          | _ => old
          }
        )->ignore
      | _ => ()
      }
    },
    optionalSuccess: onSuccess,
    onError: error => {
      logError(error)
      switch currentAccount {
      | Nullable.Value(account) if JsValue.isTruthy(account) =>
        ReactQuery.invalidateQueries(
          queryClient,
          {queryKey: ListQueryContext.profileKey(account.did)},
        )->ignore
      | _ => ()
      }
      switch onError {
      | Nullable.Value(onError) => onError(error)->ignore
      | _ => ()
      }
    },
  })
}

let useDeleteActorDeclaration = () => {
  let currentAccount = ListQueryContext.useSession().currentAccount
  let pdsClient = ListQueryContext.usePdsClient()
  ReactQuery.useBareActionMutation({
    mutationFn: async () => {
      let account = requireAccount(currentAccount)
      let result = await RescriptAtproto.Client.call(
        pdsClient,
        deleteRecord,
        {
          repo: account.did,
          collection: #"chat.bsky.actor.declaration",
          rkey: #self,
        },
      )
      result
    },
  })
}

type fetchInput = {client: RescriptAtproto.Client.t, did?: string}
@get external did: fetchInput => option<string> = "did"

@get
external readValue: RescriptAtproto.Client.readResult<declaration> => option<declaration> = "value"

let fetchActorDeclarationRecord = async input => {
  let client = input.client
  let did = did(input)
  switch did {
  | Some(did) if JsValue.isTruthy(did) =>
    let res = await JsPromise.catchToOption(
      RescriptAtproto.Client.get(client, declarationSchema, {repo: did, rkey: "self"}),
      _ => (),
    )
    switch res {
    | Some(res) if !Nullable.isNullable(Nullable.make(res)) => readValue(res)
    | _ => None
    }
  | _ => None
  }
}
