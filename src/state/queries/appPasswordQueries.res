module Q = Bindings.ReactQuery
module Client = RescriptAtproto.Client
module Passwords = RescriptAtproto.AppPasswords
let \"RQKEY" = () => ["app-passwords"]
type listResult = {passwords: array<Passwords.t>}

@module("#/lexicons") @scope(("com", "atproto", "server"))
external listPasswords: Client.method<unit, listResult> = "listAppPasswords"

@module("#/lexicons") @scope(("com", "atproto", "server"))
external createPassword: Client.method<Passwords.create, Passwords.created> = "createAppPassword"

@module("#/lexicons") @scope(("com", "atproto", "server"))
external revokePassword: Client.method<Passwords.revoke, unit> = "revokeAppPassword"

@module("#/state/session") external usePdsClient: unit => Client.t = "usePdsClient"
@module("#/state/queries") @scope(("STALE", "MINUTES")) external fiveMinutes: float = "FIVE"

let useAppPasswordsQuery = () => {
  let client = usePdsClient()
  Q.useStaleQuery({
    staleTime: fiveMinutes,
    queryKey: \"RQKEY"(),
    queryFn: async () => {
      let data = await Client.callWithoutParams(client, listPasswords)
      data.passwords
    },
  })
}

let useAppPasswordCreateMutation = () => {
  let queryClient = Q.useQueryClient()
  let client = usePdsClient()
  Q.useSuccessMutation({
    mutationFn: async ({name, privileged}: Passwords.create) =>
      await Client.call(client, createPassword, {name, privileged}),
    onSuccess: (_, _) => Q.invalidateQueries(queryClient, {queryKey: \"RQKEY"()})->ignore,
  })
}

let useAppPasswordDeleteMutation = () => {
  let queryClient = Q.useQueryClient()
  let client = usePdsClient()
  Q.useSuccessMutation({
    mutationFn: async ({name}: Passwords.revoke) => {
      await Client.call(client, revokePassword, {name: name})
      ()
    },
    onSuccess: (_, _) => Q.invalidateQueries(queryClient, {queryKey: \"RQKEY"()})->ignore,
  })
}
