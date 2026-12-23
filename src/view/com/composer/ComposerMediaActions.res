module T = ComposerDraftTypes
module Lingui = Bindings.Lingui

@module("./state/composer") external \"MAX_GALLERY_IMAGES": float = "MAX_GALLERY_IMAGES"

type accepted = {accepted: array<T.image>}

type toastOptions = {@as("type") kind: [#warning]}
@module("#/components/Toast") external toast: (string, toastOptions) => unit = "show"

let useAddImagesWithCap = (currentCount, dispatchPostAction) => {
  let l = Lingui.useLingui().translate
  React.useCallback3(next => {
    let remaining = \"MAX_GALLERY_IMAGES" -. currentCount
    if remaining <= 0. {
      toast(
        l(
          Lingui.msg({
            message: Lingui.macroTemplate`You can only add up to ${Lingui.Text(
              Lingui.pluralOtherText(\"MAX_GALLERY_IMAGES", {other: "# images"}),
            )} per post`,
            comment: "Toast shown when the user tries to add more images but the post gallery is already at the cap",
          }),
        ),
        {kind: #warning},
      )
    } else {
      let partial = next->Array.length->Int.toFloat > remaining
      let result = if partial {
        {accepted: next->Bindings.JsArray.slice(0., remaining)}
      } else {
        {accepted: next}
      }
      if partial {
        toast(
          l(
            Lingui.msg({
              message: Lingui.macroTemplate`Only ${Lingui.Number(
                result.accepted->Array.length->Int.toFloat,
              )} of ${Lingui.Number(next->Array.length->Int.toFloat)} ${Lingui.Text(
                Lingui.pluralText(next->Array.length->Int.toFloat, {one: "image", other: "images"}),
              )} added; limit is ${Lingui.Number(\"MAX_GALLERY_IMAGES")}`,
              comment: "Toast shown when adding images would exceed the post gallery cap; only the first N are kept",
            }),
          ),
          {kind: #warning},
        )
      }
      dispatchPostAction(T.EmbedAddImages({images: result.accepted}))
    }
  }, (currentCount, dispatchPostAction, l))
}
