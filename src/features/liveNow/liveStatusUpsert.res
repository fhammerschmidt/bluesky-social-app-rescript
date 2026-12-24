module Types = LiveStatusUpsertTypes
module Client = RescriptAtproto.Client
module Value = Bindings.JsValue
module Lingui = Bindings.Lingui

let useUpsertLiveStatusMutation = (duration, linkMeta: Nullable.t<Types.meta>, createdAt) => {
  let ax = PostUi.useAnalytics()
  let {?currentAccount} = BadgeUi.useSession()
  let pdsClient = Types.usePdsClient()
  let queryClient = Bindings.ReactQuery.useQueryClient()
  let control = LiveViewerUi.useDialogContext()
  let l = Lingui.useLingui().translate
  let image = () =>
    switch linkMeta {
    | Nullable.Value(meta) => meta.image
    | _ => Nullable.undefined
    }
  let url = () =>
    switch linkMeta {
    | Nullable.Value(meta) => Nullable.make(meta.url)
    | _ => Nullable.undefined
    }
  let logError = (message, error) =>
    ax->Types.logger->Types.log(message, {url: url(), image: image(), safeMessage: error})
  let mutationFn = Types.createMutation(
    () =>
      switch currentAccount {
      | Some(account) if Value.isTruthy(account) => account
      | _ => JsExn.throw(JsError.make("Not logged in"))
      },
    () => Value.isTruthy(linkMeta) && Value.isTruthy(image()),
    () =>
      switch linkMeta {
      | Nullable.Value(meta) => Types.imageToThumb(Types.image(meta))
      | _ => Promise.resolve(None)
      },
    image =>
      Types.upload(
        pdsClient,
        MediaImageTypes.source(image).path,
        MediaImageTypes.source(image).mime,
      ),
    error => logError("Failed to upload thumbnail for live status", error),
    (account, thumb) => {
      let embed: option<Types.embed> = switch linkMeta {
      | Nullable.Value(meta) if Value.isTruthy(meta) =>
        Some({
          Types.tag: #"app.bsky.embed.external",
          data: {
            tag: #"app.bsky.embed.external#external",
            title: meta.title->Nullable.toOption->Option.getOr(""),
            description: meta.description->Nullable.toOption->Option.getOr(""),
            uri: meta.url,
            thumb,
          },
        })
      | _ => None
      }
      let record: Types.record = {
        tag: #"app.bsky.actor.status",
        createdAt: RescriptAtproto.Syntax.toDatetimeString(
          switch createdAt {
          | Some(createdAt) if Value.isTruthy(createdAt) => Date.fromString(createdAt)
          | _ => Date.make()
          },
        ),
        status: #"app.bsky.actor.status#live",
        durationMinutes: duration,
        embed,
      }
      let upsert = async () => {
        let repo = account.did
        let collection = "app.bsky.actor.status"
        let existing = await Client.call(
          pdsClient,
          Types.getRecord,
          {repo, collection, rkey: "self"},
        )->Bindings.JsPromise.catchToOption(_ => ())
        let swapRecord = switch existing {
        | Some(existing) if Value.isTruthy(existing) =>
          switch existing.cid {
          | Nullable.Value(cid) if Value.isTruthy(cid) => Null.make(cid)
          | _ => Null.null
          }
        | _ => Null.null
        }
        let _ = await Client.call(
          pdsClient,
          Types.putRecord,
          {repo, collection, rkey: "self", record, swapRecord},
        )
      }
      {
        upsert: () =>
          RescriptAtproto.CommonWeb.retry(
            upsert,
            {
              maxRetries: 5,
              retryable: e => Types.matchError(e, Types.putRecord) === Some(#InvalidSwap),
            },
          ),
        result: () => {Types.record, image: image()},
      }
    },
  )
  Bindings.ReactQuery.useSuccessErrorMutation({
    mutationFn,
    onError: Some(error => logError("Failed to upsert live status", error)),
    onSuccess: ({Types.record: record, image}, _) => {
      ax->PostUi.metric(
        Value.isTruthy(createdAt) ? "live:edit" : "live:create",
        dict{"duration": Value.toUnknown(record.durationMinutes)},
      )
      DmMessageActionUi.toast(l(Lingui.msgTag`You are now live!`))
      control.close(() =>
        switch currentAccount {
        | Some(account) if Value.isTruthy(account) =>
          let expiresAt = Date.fromString(record.createdAt)
          Bindings.JsDate.setMinutesFloat(
            expiresAt,
            Bindings.JsDate.getMinutesFloat(expiresAt) + record.durationMinutes,
          )
          let expiresAt = RescriptAtproto.Syntax.toDatetimeString(expiresAt)
          let embed: option<Types.embedView> = switch (record.embed, image) {
          | (Some(embed), Nullable.Value(image))
            if Value.isTruthy(embed) && Value.isTruthy(image) =>
            Some({
              Types.tag: #"app.bsky.embed.external#view",
              data: dict{
                ...Types.externalDataFields(embed.data),
                "$type": Value.toUnknown("app.bsky.embed.external#viewExternal"),
                "thumb": Value.toUnknown(image),
              },
            })
          | _ => None
          }
          Types.updateProfileShadow(
            queryClient,
            account.did,
            {
              status: {
                tag: #"app.bsky.actor.defs#statusView",
                status: #"app.bsky.actor.status#live",
                isActive: true,
                expiresAt,
                embed,
                record,
              },
            },
          )
        | _ => ()
        }
      )
      ()
    },
  })
}
