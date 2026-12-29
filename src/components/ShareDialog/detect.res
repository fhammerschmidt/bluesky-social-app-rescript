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
  if ShareCatalogUi.isIos {
    switch platform.ios {
    | Some(config) =>
      switch config.associated {
      | Some(field) =>
        switch associated {
        | Nullable.Value(record) => JsValue.isTruthy(ShareCatalogUi.associatedValue(record, field))
        | _ => false
        }
      | None => await isSchemeHandled(Nullable.fromOption(config.scheme))
      }
    | None => false
    }
  } else {
    switch platform.android {
    | Some(config) =>
      switch config.packages {
      | Some(packages) => packages->Array.some(pkg => Set.has(installedPackages, pkg))
      | None => await isSchemeHandled(Nullable.fromOption(config.scheme))
      }
    | None => false
    }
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
            switch platform.Catalog.android {
            | Some(config) => config.packages->Option.getOr([])
            | None => []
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
