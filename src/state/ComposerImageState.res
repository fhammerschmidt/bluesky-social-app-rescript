module Image = MediaImageTypes
module Files = ExpoFileSystem

type initialImage = Image.initialImage
let compressImage = Compress.compressImage

let normalizeFileUri = uri => uri->String.startsWith("/") ? `file://${uri}` : uri

let blobToDataUri = blob =>
  JsPromise.makeRaw((resolve, reject) => {
    let reader = BrowserMedia.fileReader()
    BrowserMedia.setReaderLoadEnd(reader, () => {
      if typeof(BrowserMedia.readerResult(reader)) == #string {
        resolve(BrowserMedia.readerStringResult(reader))
      } else {
        reject(JsPromise.Error(JsError.make("Failed to convert blob to data URI")))
      }
    })
    BrowserMedia.setReaderError(reader, _ => reject(BrowserMedia.readerError(reader)))
    BrowserMedia.readAsDataUrl(reader, blob)
  })

// Cache picker media before OS cleanup or browser blob-URL revocation.
let copyToCache = async from => {
  if from->String.startsWith("data:") {
    from
  } else if AppEnv.isWeb {
    if from->String.startsWith("blob:") {
      try {
        let response = await Fetch.fetchUrl(from)
        let blob = await Fetch.blob(response)
        await blobToDataUri(blob)
      } catch {
      | _ => from // A revoked URL is handled downstream.
      }
    } else {
      from
    }
  } else {
    switch Cache.getImageCacheDirectory() {
    | Null.Value(directory) if !(from->String.startsWith(Files.directoryUri(directory))) =>
      let destination = Files.makeChildFile(directory, Nanoid.nonSecureWithSize(36))
      Files.createDirectory(directory, {idempotent: true, intermediates: true})
      await Files.copy(Files.make(normalizeFileUri(from)), destination)
      Files.uri(destination)
    | _ => from
    }
  }
}

let createComposerImage = async (raw: Image.imageInput): Image.composerImage => {
  let id = Nanoid.nonSecure()
  let path = await copyToCache(raw.path)
  {
    alt: "",
    source: {id, path, width: raw.width, height: raw.height, mime: raw.mime},
  }
}

let createInitialImages = uris =>
  uris
  ->Option.getOr([])
  ->Array.map(({uri, width, height, ?altText}: initialImage): Image.composerImage => {
    alt: altText->Option.getOr(""),
    source: {id: Nanoid.nonSecure(), path: uri, width, height, mime: Nullable.make("image/jpeg")},
  })

let pasteImage = async uri => {
  let {width, height} = await Manip.getImageDim(uri)
  let mime = switch /^data:(.+?);/->RegExp.exec(uri) {
  | Some(match_) =>
    switch match_->RegExp.Result.matches {
    | [Some(mime)] => mime
    | _ => "image/jpeg"
    }
  | None => "image/jpeg"
  }

  (
    {
      alt: "",
      source: {id: Nanoid.nonSecure(), path: uri, width, height, mime: Nullable.make(mime)},
    }: Image.composerImage
  )
}

type cropResult = {cropped: Image.pickerImage, alt: string}

type cropContext = {
  image: Image.composerImage,
  source: Image.imageSource,
  result: ref<option<cropResult>>,
}

let cropImage = (image: Image.composerImage) =>
  if !AppEnv.isNative {
    Promise.resolve(image)
  } else {
    NativeControl.createPreparedAwaitRecoveryWithOptions(
      (image): cropContext => {image, source: image.source, result: ref(None)},
      context => Some(
        () => Picker.openCropper(dict{"imageUri": JsValue.toUnknown(context.source.path)}),
      ),
      (context, cropped) => context.result.contents = Some({cropped, alt: context.image.alt}),
      context => Cache.moveIfNecessary((context.result.contents->Option.getUnsafe).cropped.path),
      (context, path) => {
        let {cropped, alt} = context.result.contents->Option.getUnsafe

        (
          {
            alt,
            source: context.source,
            transformed: {path, width: cropped.width, height: cropped.height, mime: cropped.mime},
          }: Image.composerImage
        )
      },
      (context, reason) => {
        if ManipNativeSave.isCancelledError(reason) {
          JsExn.throw(reason)
        } else {
          Logger.logger.error(
            LoggerTypes.Text("Failed to crop image"),
            Some({"safeMessage": reason}),
          )
          context.image
        }
      },
      {guardPreparation: true},
    )(image)
  }

let resetImageManipulation = (image: Image.composerImage) =>
  if image.transformed->Option.isSome {
    ({alt: image.alt, source: image.source}: Image.composerImage)
  } else {
    image
  }

let manipulateImage = async (image: Image.composerImage, transform: Image.transformation) =>
  switch transform.crop->Option.filter(JsValue.isTruthy) {
  | None => resetImageManipulation(image)
  | Some(crop) =>
    let source = image.source
    let result = await ImageManipulator.renderImage(
      source.path,
      Nullable.make(context => JsValue.toUnknown(ExpoImageManipulator.crop(context, crop))),
      Nullable.make({ExpoImageManipulator.format: ExpoImageManipulator.png}),
    )
    let alt = image.alt
    let path = await Cache.moveIfNecessary(result.uri)

    (
      {
        alt,
        source,
        transformed: {path, width: result.width, height: result.height, mime: "image/png"},
        manips: transform,
      }: Image.composerImage
    )
  }

// Only the app's cache and known image-picker/manipulator cache subdirectories.
let systemMediaCacheDirs = ["ImagePicker", "ImageManipulator"]

let purgeTemporaryImageFiles = () =>
  if AppEnv.isNative {
    switch Cache.getImageCacheDirectory() {
    | Null.Value(directory) =>
      NativeControl.tryCatchSync(
        () => {
          if Files.directoryExists(directory) {
            Files.deleteDirectory(directory)
          }
          Files.createEmptyDirectory(directory)
        },
        reason =>
          Logger.logger.warn("Failed to purge composer image cache", Some({"safeMessage": reason})),
      )
    | _ => ()
    }
    for directory of systemMediaCacheDirs->Array.asIterable {
      NativeControl.tryCatchSync(
        () => {
          let cached = Files.makeDirectory(Files.cache, directory)
          if Files.directoryExists(cached) {
            Files.deleteDirectory(cached)
          }
        },
        reason =>
          Logger.logger.warn(
            "Failed to purge system image cache",
            Some({"safeMessage": reason, "directory": directory}),
          ),
      )
    }
  }
