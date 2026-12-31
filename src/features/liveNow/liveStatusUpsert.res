module Types = LiveStatusUpsertTypes
module Client = RescriptAtproto.Client
module Value = JsValue
module Lingui = Bindings.Lingui

let useUpsertLiveStatusMutation = (
  duration,
  linkMeta: Nullable.t<LinkMetaTypes.meta>,
  createdAt,
) => {
  let ax = PostUi.useAnalytics()
  let {?currentAccount} = BadgeUi.useSession()
  let pdsClient = Types.usePdsClient()
  let queryClient = ReactQuery.useQueryClient()
  let control = LiveViewerUi.useDialogContext()
  let l = Lingui.useLingui().translate
  let image = () =>
    switch linkMeta {
    | Nullable.Value(meta) => LinkMetaTypes.rawImage(meta)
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
      | Nullable.Value(meta) => Types.imageToThumb(LinkMetaTypes.rawImage(meta)->Nullable.getUnsafe)
      | _ => Promise.resolve(None)
      },
    image =>
      UploadBlob.uploadBlob(
        pdsClient,
        Uri(MediaImageTypes.source(image).path),
        MediaImageTypes.source(image).mime->Nullable.toOption,
      ),
    error => logError("Failed to upload thumbnail for live status", error),
    (account, thumb) => {
      let embed: option<Types.embed> = switch linkMeta {
      | Nullable.Value(meta) if Value.isTruthy(meta) =>
        Some({
          Types.tag: #"app.bsky.embed.external",
          data: {
            tag: #"app.bsky.embed.external#external",
            title: LinkMetaTypes.rawTitle(meta)->Nullable.toOption->Option.getOr(""),
            description: LinkMetaTypes.rawDescription(meta)->Nullable.toOption->Option.getOr(""),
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
        )->JsPromise.catchToOption(_ => ())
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
  ReactQuery.useSuccessErrorMutation({
    mutationFn,
    onError: Some(error => logError("Failed to upsert live status", error)),
    onSuccess: ({Types.record: record, image}, _) => {
      ax->PostUi.metricEvent(
        Value.isTruthy(createdAt) ? MetricEvent.liveEdit : MetricEvent.liveCreate,
        {duration: record.durationMinutes},
      )
      DmMessageActionUi.toast(l(Lingui.msgTag`You are now live!`))
      control.close(() =>
        switch currentAccount {
        | Some(account) if Value.isTruthy(account) =>
          let expiresAt = Date.fromString(record.createdAt)
          JsDate.setMinutesFloat(
            expiresAt,
            JsDate.getMinutesFloat(expiresAt) + record.durationMinutes,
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
