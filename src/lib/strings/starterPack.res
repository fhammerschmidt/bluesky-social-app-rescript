type parsed = {name: string, rkey: string}
type creator = {did: string}
type starterPackView = {uri: string, creator: creator}

@unboxed
type didOrStarterPack = Did(string) | StarterPack(starterPackView)

type uriArgs = {did: string, rkey: string}

let createStarterPackLinkFromAndroidReferrer = referrerQueryString =>
  try {
    let url = UrlBindings.make("http://throwaway.com/?" ++ referrerQueryString)
    let params = url->UrlBindings.searchParams
    switch (params->UrlBindings.get("utm_content"), params->UrlBindings.get("utm_source")) {
    | (Value(content), Value("bluesky")) if content != "" =>
      switch content->String.split("_") {
      | ["starterpack", name, rkey] => Null.make(`at://${name}/app.bsky.graph.starterpack/${rkey}`)
      | _ => Null.null
      }
    | _ => Null.null
    }
  } catch {
  | _ => Null.null
  }

let parseStarterPackUri = uri =>
  switch uri {
  | Nullable.Value(uri) if uri != "" =>
    try {
      if uri->String.startsWith("at://") {
        let atUri = UrlBindings.atUri(uri)
        if atUri->UrlBindings.collection != "app.bsky.graph.starterpack" {
          Null.null
        } else {
          let rkey = atUri->UrlBindings.rkey
          if rkey != "" {
            Null.make({name: atUri->UrlBindings.hostname, rkey})
          } else {
            Null.null
          }
        }
      } else {
        let url = UrlBindings.make(uri)
        switch url->UrlBindings.pathname->String.split("/") {
        | [_, "starter-pack" | "start", name, rkey] if name != "" && rkey != "" =>
          Null.make({name, rkey})
        | _ => Null.null
        }
      }
    } catch {
    | _ => Null.null
    }
  | _ => Null.null
  }

let createStarterPackGooglePlayUri = (name, rkey) =>
  switch (name, rkey) {
  | (Nullable.Value(name), Nullable.Value(rkey)) if name != "" && rkey != "" =>
    Null.make(
      `https://play.google.com/store/apps/details?id=xyz.blueskyweb.app&referrer=utm_source%3Dbluesky%26utm_medium%3Dstarterpack%26utm_content%3Dstarterpack_${name}_${rkey}`,
    )
  | _ => Null.null
  }

let httpStarterPackUriToAtUri = uri =>
  switch uri {
  | Nullable.Value(httpUri) if httpUri != "" =>
    switch parseStarterPackUri(uri) {
    | Null.Value(parsed) =>
      if httpUri->String.startsWith("at://") {
        Null.make(httpUri)
      } else {
        Null.make(`at://${parsed.name}/app.bsky.graph.starterpack/${parsed.rkey}`)
      }
    | Null.Null => Null.null
    }
  | _ => Null.null
  }

let getStarterPackOgCard = (didOrStarterPack, rkey: option<string>) =>
  switch didOrStarterPack {
  | Did(did) => `https://ogcard.cdn.bsky.app/start/${did}/${String.make(rkey)}`
  | StarterPack(starterPack) =>
    let rkey = UrlBindings.atUri(starterPack.uri)->UrlBindings.rkey
    `https://ogcard.cdn.bsky.app/start/${starterPack.creator.did}/${rkey}`
  }

let createStarterPackUri = ({did, rkey}) =>
  UrlBindings.atUri(`at://${did}/app.bsky.graph.starterpack/${rkey}`)->UrlBindings.atUriToString

let startUriToStarterPackUri = uri => uri->String.replace("/start/", "/starter-pack/")
