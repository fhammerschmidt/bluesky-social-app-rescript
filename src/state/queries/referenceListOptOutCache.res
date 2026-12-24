type listView = RescriptAtproto.Graph.listView

type optOutRecord = {subject: string, createdAt: string}

@module("#/lexicons") @scope(("app", "bsky", "graph"))
external recordSchema: RescriptAtproto.Client.recordSchema<optOutRecord> = "referencelistoptout"

// Keep the existing open native object-spread semantics; no SDK fields discarded.
external listFields: listView => dict<unknown> = "%identity"
external viewerFields: RescriptAtproto.Graph.listViewer => dict<unknown> = "%identity"
external listFromFields: dict<unknown> => listView = "%identity"

let updateWith = (current, next) => {
  switch current {
  | Nullable.Value(list) =>
    let viewer = switch RescriptAtproto.Graph.listViewer(list) {
    | Nullable.Value(viewer) => viewerFields(viewer)
    | _ => dict{}
    }
    Nullable.make(
      listFromFields(
        dict{
          ...listFields(list),
          "viewer": Bindings.JsValue.toUnknown(
            dict{
              ...viewer,
              "referenceListOptOut": Bindings.JsValue.toUnknown(next()),
            },
          ),
        },
      ),
    )
  | _ => current
  }
}

let update = (current, next) => updateWith(current, () => next)
