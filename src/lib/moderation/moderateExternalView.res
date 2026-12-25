module Profile = Bindings.ProfileModeration
module Lex = LexiconBindings

type view = Bindings.SdkModeration.externalView
type prefs = {mutedWords: array<unknown>}
type options = {texts: array<string>}
@get external prefs: Profile.options => prefs = "prefs"
@get external items: view => array<unknown> = "items"
@val @scope("Reflect") external has: (view, string) => bool = "has"

@module("@bsky/sdk/moderation")
external moderate: (view, Profile.options, options) => Profile.decision = "moderateExternalView"

/** The title and description, and any gallery image alt text. */
let getRenderedTexts = (view: view) => {
  let texts = [`${view.title} ${view.description}`]
  if view->has("items") {
    let iterator = view->items->Array.values
    let rec visit = () =>
      switch iterator->IteratorObject.next {
      | Iterator.Return(_) => ()
      | Iterator.Yield({value: item}) =>
        if Lex.isType(Lex.externalGalleryViewImage, item) {
          switch Lex.asMatch(Lex.externalGalleryViewImage, item) {
          | Nullable.Value(image) =>
            switch image.alt {
            | Nullable.Value(alt) if Bindings.JsValue.isTruthy(alt) =>
              texts->Array.push(alt)->ignore
            | _ => ()
            }
          | _ => ()
          }
        }
        visit()
      }
    visit()
  }
  texts
}

/** SDK moderation with muted words checked against precisely the rendered text. */
let moderateExternalView = (view, opts) =>
  moderate(
    view,
    opts,
    {texts: (opts->prefs).mutedWords->Array.length > 0 ? getRenderedTexts(view) : []},
  )
