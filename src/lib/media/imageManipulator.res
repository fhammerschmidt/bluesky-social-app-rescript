module Image = Bindings.ExpoImageManipulator

let renderImage = async (source, manipulate, saveOptions) => {
  let context = Image.manipulate(source)
  try {
    switch manipulate {
    | Nullable.Value(manipulate) => manipulate(context)->ignore
    | _ => ()
    }
    let image = await context->Image.renderAsync
    try {
      await image->Image.saveAsync(saveOptions)
    } finally {
      image->Image.releaseImage->ignore
    }
  } finally {
    context->Image.releaseContext->ignore
  }
}
