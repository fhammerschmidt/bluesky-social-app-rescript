/** QR payload, sharing, clipboard and display all derive from the same URL. */
let stripLeadingAt = handle =>
  if handle->String.startsWith("@") {
    handle->String.slice(~start=1)
  } else {
    handle
  }

let getInviteShareUrl = handle => {
  let bare = stripLeadingAt(handle)
  if bare == "" {
    ""
  } else {
    `https://bsky.app/profile/${bare}`
  }
}

let getInviteDisplayUrl = handle =>
  getInviteShareUrl(handle)->String.replaceRegExp(/^https:\/\//, "")
