module Client = RescriptAtproto.Client

type input = {profile: ProfileModeration.view}
type safeLog = {safeMessage: JsPromise.reason}
type warnLog = {profile: ProfileModeration.view}
@module("#/logger") @scope("logger") external logError: (string, safeLog) => unit = "error"
@module("#/logger") @scope("logger") external logWarn: (string, warnLog) => unit = "warn"
let failure = reason => logError("useUpdateProfileVerificationCache failed", {safeMessage: reason})

let useUpdateProfileVerificationCache = () => {
  let queryClient = ReactQuery.useQueryClient()
  let client = SessionContexts.useAppviewClient()
  React.useCallback2(({profile}: input) => {
    let did = ProfileModeration.did(profile)
    if !JsValue.isTruthy(did) {
      JsPromise.makeRaw((resolve, _reject) => {
        NativeControl.tryCatchSync(
          () => logWarn("useUpdateProfileVerificationCache: no did", {profile: profile}),
          failure,
        )
        resolve()
      })
    } else {
      NativeControl.createAwaitBranchGuard((_, _) => NativeControl.Handled({
        run: () => client->Client.call(ProfileQueries.getProfile, {actor: did}),
        onSuccess: updated =>
          ProfileShadow.updateProfileShadow(
            queryClient,
            did,
            ProfileShadow.verificationPatch(~verification=ProfileModeration.verification(updated)),
          ),
        onFailure: failure,
      }))((), ())
    }
  }, (client, queryClient))
}
