module Client = RescriptAtproto.Client
module Lex = LexiconBindings
module V = Bindings.JsValue
module Lingui = Bindings.Lingui

type threadItem = {value: unknown}
type response = {thread: array<threadItem>}

type threadParams = {
  anchor: string,
  above: bool,
  below: float,
  branchingFactor: int,
}

@module("#/lexicons") @scope(("app", "bsky", "unspecced"))
external getPostThreadV2: Client.method<threadParams, response> = "getPostThreadV2"

type quotePost = {quoteCount: Nullable.t<float>}
type threadPost = {post: quotePost}

@module("#/lexicons") @scope(("app", "bsky", "unspecced", "defs"))
external threadItemPost: Lex.schema<threadPost> = "threadItemPost"

@module("#/lib/async/retry")
external retry: (
  int,
  unknown => bool,
  unit => promise<array<threadItem>>,
  float,
) => promise<array<threadItem>> = "retry"

@module("#/lib/async/until")
external until: (
  int,
  float,
  (Nullable.t<response>, unknown) => bool,
  unit => promise<response>,
) => promise<bool> = "until"

let waitForPublishedThread = (client, postUri, expectedCount: float) =>
  retry(
    5,
    _ => true,
    async () => {
      let res = await client->Client.call(
        getPostThreadV2,
        {
          anchor: postUri,
          above: false,
          below: expectedCount -. 1.,
          branchingFactor: 1,
        },
      )
      if res.thread->Array.length->Int.toFloat != expectedCount {
        JsError.throwWithMessage("composer: app view is not ready")
      }
      if !(res.thread->Array.every(item => Lex.isType(threadItemPost, item.value))) {
        JsError.throwWithMessage("composer: app view returned non-post items")
      }
      res.thread
    },
    1000.,
  )

let whenAppViewReady = async (client, uri, fn) => {
  let _ = await until(5, 1000., fn, () =>
    client->Client.call(
      getPostThreadV2,
      {
        anchor: uri,
        above: false,
        below: 0.,
        branchingFactor: 0,
      },
    )
  )
}

type successData = {replyToUri: option<string>, posts: array<threadItem>}
type quote = {uri: string, quoteCount: Nullable.t<float>}
type account = {handle: Nullable.t<string>}

let quoteCountChanged = (a: Nullable.t<float>, b: Nullable.t<float>) =>
  switch (a, b) {
  | (Nullable.Value(a), Nullable.Value(b)) => a != b
  | (Null, Null) | (Undefined, Undefined) => false
  | _ => true
  }

let notifyPost = (postUri, postSuccessData, onPost, onPostSuccess) => {
  switch onPost {
  | Nullable.Value(fn) => fn(postUri)->ignore
  | _ => ()
  }
  switch onPostSuccess {
  | Nullable.Value(fn) => fn(postSuccessData)->ignore
  | _ => ()
  }
}

type navigation
type routeParams = {name: string, rkey: string}
@send external navigate: (navigation, @as("PostThread") _, routeParams) => unit = "navigate"

module Toast = {
  type children = {children: React.element}

  module Outer = {
    @module("#/components/Toast") external make: React.component<children> = "Outer"
  }

  module Icon = {
    type props = {children?: React.element}
    @module("#/components/Toast") external make: React.component<props> = "Icon"
  }

  module Text = {
    @module("#/components/Toast") external make: React.component<children> = "Text"
  }

  module Action = {
    type props = {label: string, onPress: unit => unit, children: React.element}
    @module("#/components/Toast") external make: React.component<props> = "Action"
  }

  type options = {@as("type") kind: [#success]}
  @module("#/components/Toast") external show: (React.element, options) => unit = "show"
}

let showConfirmation = (postCount, replyTo, postUri, currentAccount, navigation, i18n) =>
  Toast.show(
    <Toast.Outer>
      <Toast.Icon />
      <Toast.Text>
        {React.string(
          if postCount > 1 {
            i18n->Lingui.translate(Lingui.msg({message: "Your posts were sent"}))
          } else if V.isTruthy(replyTo) {
            i18n->Lingui.translate(Lingui.msg({message: "Your reply was sent"}))
          } else {
            i18n->Lingui.translate(Lingui.msg({message: "Your post was sent"}))
          },
        )}
      </Toast.Text>
      {switch postUri {
      | Some(uri) if V.isTruthy(uri) =>
        <Toast.Action
          label={i18n->Lingui.translate(Lingui.msg({message: "View post"}))}
          onPress={() => {
            let atUri = RescriptAtproto.AtUri.make(uri)
            let did = atUri->RescriptAtproto.AtUri.host
            let rkey = atUri->RescriptAtproto.AtUri.rkey
            let name = switch currentAccount {
            | Nullable.Value(account) =>
              switch account.handle {
              | Nullable.Value(handle)
                if V.isTruthy(handle) && !Handles.isInvalidHandle(handle) => handle
              | _ => did
              }
            | _ => did
            }
            navigation->navigate({name, rkey})
          }}
        >
          {Lingui.trans(
            Lingui.msg({
              context: "Action to view the post the user just created",
              message: "View",
            }),
          )}
        </Toast.Action>
      | _ => React.null
      }}
    </Toast.Outer>,
    {kind: #success},
  )

let complete = (
  client,
  initQuote,
  replyTo,
  postUri,
  postSuccessData,
  onPost,
  onPostSuccess,
  onClose,
  posts: array<ComposerDraftTypes.post>,
  currentAccount,
  navigation,
  i18n,
) => {
  switch initQuote {
  | Nullable.Value(quote) if V.isTruthy(quote) =>
    whenAppViewReady(client, quote.uri, (res, _err) =>
      switch res {
      | Nullable.Value(res) =>
        switch res.thread->Array.get(0) {
        | Some(item) =>
          switch Lex.asType(threadItemPost, item.value) {
          | Nullable.Value(post) if quoteCountChanged(post.post.quoteCount, quote.quoteCount) =>
            notifyPost(postUri, postSuccessData, onPost, onPostSuccess)
            true
          | _ => false
          }
        | None => false
        }
      | _ => false
      }
    )->ignore
  | _ => notifyPost(postUri, postSuccessData, onPost, onPostSuccess)
  }
  onClose()->ignore
  Bindings.Timer.setTimeout(
    () => showConfirmation(posts->Array.length, replyTo, postUri, currentAccount, navigation, i18n),
    500.,
  )->ignore
}
