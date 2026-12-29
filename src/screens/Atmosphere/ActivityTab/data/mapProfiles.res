module Profile = ProfileModeration
type mapper = Profile.view => Profile.view

type viewer = {
  knownLikers: Nullable.t<array<Profile.view>>,
  knownSubscribers: Nullable.t<array<Profile.view>>,
}

type rec ownedView = {
  associatedProfiles: Nullable.t<array<Profile.view>>,
  subscribers: Nullable.t<array<Profile.view>>,
  viewer: Nullable.t<viewer>,
  publisher: Nullable.t<ownedView>,
}

// The SDK views are open objects. Map the profile-bearing portions without
// losing unknown fields, Symbol properties or untouched raw references.
let addMapped = (override, key, values, map) =>
  values
  ->Nullable.toOption
  ->Option.forEach(values => Dict.set(override, key, JsValue.toUnknown(Array.map(values, map))))

let rec mapOwnedView = (view: ownedView, map) => {
  let viewer = view.viewer
  ObjectSpread.copyUpdate(view, () => {
    let override = dict{}
    addMapped(override, "associatedProfiles", view.associatedProfiles, map)
    addMapped(override, "subscribers", view.subscribers, map)
    viewer
    ->Nullable.toOption
    ->Option.forEach(viewer => {
      let mapped = ObjectSpread.copyUpdate(
        viewer,
        () => {
          let override = dict{}
          addMapped(override, "knownLikers", viewer.knownLikers, map)
          addMapped(override, "knownSubscribers", viewer.knownSubscribers, map)
          override
        },
      )
      Dict.set(override, "viewer", JsValue.toUnknown(mapped))
    })
    view.publisher
    ->Nullable.toOption
    ->Option.forEach(publisher =>
      Dict.set(override, "publisher", JsValue.toUnknown(mapOwnedView(publisher, map)))
    )
    override
  })
}

// Only the optional profile-bearing fields are interpreted; the complete
// lexicon view (including a future unknown $type) passes through the native copy.
external profileBearingView: unknown => ownedView = "%identity"

let mapViewProfiles = (view: unknown, map: mapper) =>
  if JsValue.isTruthy(view) {
    JsValue.toUnknown(mapOwnedView(profileBearingView(view), map))
  } else {
    view
  }

let mapSubjectProfiles = (subject: Rows.subject, map) =>
  ObjectSpread.copyUpdate(subject, () => {"view": mapViewProfiles(subject.view, map)})

let mapEntryProfiles = (entry, map) =>
  switch Rows.parseEntry(entry) {
  | Rows.Single(item) =>
    JsValue.toUnknown(
      ObjectSpread.copyUpdate(item, () => {"subject": mapSubjectProfiles(item.subject, map)}),
    )
  | ActorGroup(group) =>
    JsValue.toUnknown(
      ObjectSpread.copyUpdate(group, () =>
        {"subjects": Array.map(group.subjects, subject => mapSubjectProfiles(subject, map))}
      ),
    )
  | SubjectGroup(group) =>
    JsValue.toUnknown(
      ObjectSpread.copyUpdate(group, () => {"subject": mapSubjectProfiles(group.subject, map)}),
    )
  | Unsupported => entry
  }

let mapTimelinePageProfiles = (page: Rows.timelinePage, map: mapper) =>
  ObjectSpread.copyUpdate(page, () =>
    {
      "feed": Array.map(page.feed, entry => mapEntryProfiles(entry, map)),
      "relatedViews": Array.map(page.relatedViews, view =>
        switch LexiconBindings.asType(AtmosphereContent.profileSchema, view) {
        | Nullable.Value(profile) => JsValue.toUnknown(map(profile))
        | _ => view
        }
      ),
    }
  )

// The same traversal supplies both selected views and cache-finder references.
let findProfiles = (did, walk) => {
  let found = []
  walk(profile => {
    if Profile.did(profile) === did {
      Array.push(found, profile)->ignore
    }
    profile
  })->ignore
  found
}
