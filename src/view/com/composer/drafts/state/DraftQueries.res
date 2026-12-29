module Wire = RescriptAtproto.DraftWire
module Client = RescriptAtproto.Client
module Codec = RescriptAtproto.LexJson

type getParams = {cursor?: string, limit?: int}
type getResult = {cursor: option<string>, drafts: array<Wire.view>}
type createParams = {draft: Wire.t}
type createResult = {id: string}
type updatePayload = {id: string, draft: Wire.t}
type updateParams = {draft: updatePayload}
type deleteParams = {id: string}

@module("#/lexicons") @scope(("app", "bsky", "draft"))
external getDrafts: Client.method<getParams, getResult> = "getDrafts"

@module("#/lexicons") @scope(("app", "bsky", "draft"))
external createDraft: Client.method<createParams, createResult> = "createDraft"

@module("#/lexicons") @scope(("app", "bsky", "draft"))
external updateDraft: Client.method<updateParams, unknown> = "updateDraft"

@module("#/lexicons") @scope(("app", "bsky", "draft"))
external deleteDraft: Client.method<deleteParams, unknown> = "deleteDraft"

// Until keeps the original unnormalized callback error boundary.
@module("#/lib/async/until")
external until: (
  int,
  float,
  (Nullable.t<'result>, JsPromise.reason) => bool,
  unit => promise<'result>,
) => promise<bool> = "until"

let draftKey = ["drafts"]

let useDraftsQuery = () => {
  let client = ListQueryContext.useAppviewClient()
  let analytics = Analytics.useAnalytics()
  ReactQuery.useInfiniteQuery({
    queryKey: draftKey,
    queryFn: async ({pageParam}): DraftTypes.page => {
      await DraftMediaStorage.ensureMediaCachePopulated()
      let data = await client->Client.call(getDrafts, {cursor: ?pageParam})
      {
        cursor: data.cursor,
        drafts: data.drafts->Array.map(view =>
          DraftDisplay.draftViewToSummary({view, analytics: (analytics :> Analytics.baseContext)})
        ),
      }
    },
    initialPageParam: None,
    getNextPageParam: page => page.cursor->Option.filter(JsValue.isTruthy),
  })
}

type saveInput = {composerState: ComposerDraftTypes.state, existingDraftId?: string}

type saveResult = {
  draftId: string,
  draft: Wire.t,
  localRefPaths: Map.t<string, string>,
  originalLocalRefs: option<Set.t<string>>,
}

type saveLog = {existingDraftId: option<string>, localRefPathCount: int, originalLocalRefCount: int}
type draftLog = {draftId: string}
type localRefLog = {localRefPath: string}
type safeMessageLog = {safeMessage: unknown}
type cleanupLog = {draftId: string, mediaFileCount: int}

let useSaveDraftMutation = () => {
  let client = ListQueryContext.useAppviewClient()
  let chatClient = ListQueryContext.useChatClient()
  let queryClient = ReactQuery.useQueryClient()
  ReactQuery.useAsyncSuccessErrorMutation({
    mutationFn: async ({composerState, ?existingDraftId}: saveInput): saveResult => {
      let {draft, localRefPaths} = await DraftSerialize.composerStateToDraft(
        {appviewClient: client, chatClient},
        composerState,
      )
      DraftLogger.logger.debug(
        "saving draft",
        Some(
          (
            {
              existingDraftId,
              localRefPathCount: localRefPaths->Map.size,
              originalLocalRefCount: composerState.originalLocalRefs->Option.mapOr(0, Set.size),
            }: saveLog
          ),
        ),
      )
      // Network first. Do not lose local media if the write fails.
      let draftId = switch existingDraftId {
      | Some(id) if JsValue.isTruthy(id) =>
        DraftLogger.logger.debug(
          "updating existing draft on server",
          Some(({draftId: id}: draftLog)),
        )
        let _ = await client->Client.call(updateDraft, {draft: {id, draft}})
        id
      | _ =>
        DraftLogger.logger.debug("creating new draft on server", None)
        let data = await client->Client.call(createDraft, {draft: draft})
        DraftLogger.logger.debug("created new draft", Some(({draftId: data.id}: draftLog)))
        data.id
      }
      {draftId, draft, localRefPaths, originalLocalRefs: composerState.originalLocalRefs}
    },
    onSuccess: async ({draftId, draft, localRefPaths, originalLocalRefs}, _) => {
      DraftLogger.logger.debug(
        "network save succeeded, processing local storage",
        Some(({draftId: draftId}: draftLog)),
      )
      for entry of localRefPaths->Map.entries->IteratorObject.asIterable {
        let (localRefPath, sourcePath) = entry
        if !DraftMediaStorage.mediaExists(localRefPath) {
          DraftLogger.logger.debug(
            "saving new media file",
            Some(({localRefPath: localRefPath}: localRefLog)),
          )
          await DraftMediaStorage.saveMediaToLocal(localRefPath, sourcePath)
        } else {
          DraftLogger.logger.debug(
            "skipping existing media file",
            Some(({localRefPath: localRefPath}: localRefLog)),
          )
        }
      }
      switch originalLocalRefs {
      | Some(oldRefs) if JsValue.isTruthy(oldRefs) =>
        let newRefs = Set.fromIterable(localRefPaths->Map.keys->IteratorObject.asIterable)
        for oldRef of oldRefs->Set.asIterable {
          if !(newRefs->Set.has(oldRef)) {
            DraftLogger.logger.debug(
              "deleting orphaned media file",
              Some(({localRefPath: oldRef}: localRefLog)),
            )
            await DraftMediaStorage.deleteMediaFromLocal(oldRef)
          }
        }
      | _ => ()
      }
      // Check the acknowledged contents, not just the ID. An edited draft
      // index can still contain the previous contents until it catches up.
      let expected = Codec.lexToJson(draft)
      let observed = await until(
        5,
        1000.,
        (result, _) =>
          switch result {
          | Nullable.Value(data) =>
            data.drafts->Array.some(view =>
              view.id === draftId && Codec.lexEquals(Codec.lexToJson(view.draft), expected)
            )
          | _ => false
          },
        () => client->Client.call(getDrafts, {limit: 100}),
      )
      if !observed {
        // The network write succeeded. Don't invite a duplicate create.
        DraftLogger.logger.warn(
          "Saved draft not yet visible in drafts list",
          Some(({draftId: draftId}: draftLog)),
        )
      }
      await queryClient->ReactQuery.invalidateQueries({queryKey: draftKey})
    },
    onError: error => {
      if (
        JsValue.isTruthy(
          RescriptAtproto.XrpcError.matchMethodError(JsValue.toUnknown(error), createDraft),
        )
      ) {
        DraftLogger.logger.error(
          LoggerTypes.Text("Draft limit reached"),
          Some(({safeMessage: JsPromise.rawMessage(error)}: safeMessageLog)),
        )
      } else if !NetworkError.isNetworkError(JsValue.toUnknown(error)) {
        DraftLogger.logger.error(
          LoggerTypes.Text("Could not create draft (reason unknown)"),
          Some(({safeMessage: JsPromise.rawMessage(error)}: safeMessageLog)),
        )
      }
    },
  })
}

let useDeleteDraftMutation = () => {
  let client = ListQueryContext.useAppviewClient()
  let queryClient = ReactQuery.useQueryClient()
  ReactQuery.useAsyncSuccessMutation({
    mutationFn: async ({draftId, draft: _}: DraftTypes.deleteInput) => {
      let _ = await client->Client.call(deleteDraft, {id: draftId})
    },
    onSuccess: async (_, {draft}) => {
      for post of draft.posts->Array.asIterable {
        for image of post.embedImages
        ->Option.filter(JsValue.isTruthy)
        ->Option.getOr([])
        ->Array.asIterable {
          await DraftMediaStorage.deleteMediaFromLocal(image.localRef.path)
        }
        switch post.embedGallery {
        | Some(gallery) if JsValue.isTruthy(gallery) =>
          for item of gallery.items->Array.asIterable {
            switch item {
            | Nullable.Value(item) if Wire.isGalleryImage(item) =>
              await DraftMediaStorage.deleteMediaFromLocal(Wire.galleryLocalRef(item).path)
            | _ => ()
            }
          }
        | _ => ()
        }
        for video of post.embedVideos
        ->Option.filter(JsValue.isTruthy)
        ->Option.getOr([])
        ->Array.asIterable {
          await DraftMediaStorage.deleteMediaFromLocal(video.localRef.path)
        }
      }
      queryClient->ReactQuery.invalidateQueries({queryKey: draftKey})->ignore
    },
  })
}

type cleanupInput = {draftId: string, originalLocalRefs: Set.t<string>}

let useCleanupPublishedDraftMutation = () => {
  let client = ListQueryContext.useAppviewClient()
  let queryClient = ReactQuery.useQueryClient()
  ReactQuery.useAsyncSuccessErrorMutation({
    mutationFn: async ({draftId, originalLocalRefs}: cleanupInput) => {
      DraftLogger.logger.debug(
        "cleaning up published draft",
        Some(({draftId, mediaFileCount: originalLocalRefs->Set.size}: cleanupLog)),
      )
      let _ = await client->Client.call(deleteDraft, {id: draftId})
      DraftLogger.logger.debug("deleted draft from server", Some(({draftId: draftId}: draftLog)))
    },
    onSuccess: async (_, {originalLocalRefs}) => {
      for localRef of originalLocalRefs->Set.asIterable {
        DraftLogger.logger.debug(
          "deleting media file after publish",
          Some(({localRefPath: localRef}: localRefLog)),
        )
        await DraftMediaStorage.deleteMediaFromLocal(localRef)
      }
      queryClient->ReactQuery.invalidateQueries({queryKey: draftKey})->ignore
      DraftLogger.logger.debug("cleanup after publish complete", None)
    },
    onError: error =>
      DraftLogger.logger.warn(
        "Failed to clean up published draft",
        Some(({safeMessage: JsValue.toUnknown(JsPromise.errorMessage(error))}: safeMessageLog)),
      ),
  })
}
