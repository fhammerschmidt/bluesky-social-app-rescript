let parseLinkingUrl = url => {
  // Add a third slash so URL.host is empty and pathname contains the full path.
  let url = if url->String.startsWith("bluesky://") && !(url->String.startsWith("bluesky:///")) {
    url->String.replace("bluesky://", "bluesky:///")
  } else {
    url
  }
  Bindings.Url.make(url)
}
