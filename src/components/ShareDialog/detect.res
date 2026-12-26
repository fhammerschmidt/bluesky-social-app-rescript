type options = {associated: Nullable.t<ShareCatalogUi.associated>}
@get external associated: options => Nullable.t<ShareCatalogUi.associated> = "associated"

let isSchemeHandled = async scheme => {
  if !JsValue.isTruthy(scheme) {
    false
  } else {
    try {
      await NativeApi.Linking.canOpenURL(`${Nullable.getUnsafe(scheme)}://`)
    } catch {
    | _ => false
    }
  }
}

let isInstalled = async (platform: ShareCatalogUi.platform, installedPackages, associated) => {
  let ios = read =>
    switch platform.ios {
    | Nullable.Value(config) => read(config)
    | _ => Nullable.undefined
    }
  let android = read =>
    switch platform.android {
    | Nullable.Value(config) => read(config)
    | _ => Nullable.undefined
    }
  if ShareCatalogUi.isIos && JsValue.isTruthy(ios(config => config.associated)) {
    switch associated {
    | Nullable.Value(record) =>
      JsValue.isTruthy(
        ShareCatalogUi.associatedValue(
          record,
          Nullable.getUnsafe(Nullable.getUnsafe(platform.ios).associated),
        ),
      )
    | _ => false
    }
  } else if ShareCatalogUi.isIos {
    await isSchemeHandled(ios(config => config.scheme))
  } else if JsValue.isTruthy(android(config => config.packages)) {
    JsArray.some(Nullable.getUnsafe(Nullable.getUnsafe(platform.android).packages), pkg =>
      Set.has(installedPackages, pkg)
    )
  } else {
    await isSchemeHandled(android(config => config.scheme))
  }
}

let getInstalledSharePlatforms = async options => {
  let associated = if options === Nullable.undefined {
    Nullable.undefined
  } else {
    associated(Nullable.getUnsafe(options))
  }
  if !ShareCatalogUi.isIos && !ShareCatalogUi.isAndroid {
    []
  } else {
    let installedPackages = JsSet.fromNullableArray(
      if ShareCatalogUi.isAndroid {
        await NativeShare.Bluesky.getInstalledPackages(
          ShareCatalogUi.platforms->Array.flatMap(platform =>
            switch platform.ShareCatalogUi.android {
            | Nullable.Value(config) => config.packages->Nullable.toOption->Option.getOr([])
            | _ => []
            }
          ),
        )
      } else {
        Nullable.null
      },
    )
    let installed = await Promise.all(
      ShareCatalogUi.platforms->Array.map(platform =>
        isInstalled(platform, installedPackages, associated)
      ),
    )
    ShareCatalogUi.platforms
    ->Array.filterWithIndex((_, index) => JsArray.getNullable(installed, index)->JsValue.isTruthy)
    ->Array.map(platform => platform.id)
  }
}
