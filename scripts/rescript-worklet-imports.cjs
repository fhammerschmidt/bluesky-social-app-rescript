// Worklets forwards named runtime imports into the UI-runtime factory, but
// treats a namespace import as a captured JS value. ReScript emits namespace
// imports. Forward only direct scheduleOnRN calls in explicit worklets, so the
// native runtime sees the same named import as the original TypeScript.
module.exports = function rescriptWorkletImports({types: t}) {
  const source = 'react-native-worklets'
  const enclosingWorklet = reference =>
    reference.findParent(
      path =>
        path.isFunction() &&
        path.node.body.directives?.some(
          directive => directive.value.value === 'worklet',
        ),
    )
  return {
    name: 'rescript-worklet-imports',
    visitor: {
      Program: {
        enter(program, state) {
          if (!state.filename?.endsWith('.res.js')) return
          let changed = false
          for (const declaration of program.get('body')) {
            if (
              !declaration.isImportDeclaration() ||
              declaration.node.source.value !== source
            )
              continue
            const namespace = declaration.node.specifiers.find(specifier =>
              t.isImportNamespaceSpecifier(specifier),
            )
            if (!namespace) continue
            const binding = program.scope.getBinding(namespace.local.name)
            let local
            let keptReferences = 0
            for (const reference of [...binding.referencePaths]) {
              const worklet = enclosingWorklet(reference)
              const member = reference.parentPath
              const call = member.parentPath
              if (!worklet) {
                // An ordinary JS-thread alias is fine, but a direct namespace
                // or scheduleOnRN alias must not be captured in a worklet.
                const aliasDeclaration =
                  member.isVariableDeclarator() &&
                  member.node.init === reference.node
                    ? member
                    : member.isMemberExpression() &&
                        member.node.object === reference.node &&
                        ((!member.node.computed &&
                          t.isIdentifier(member.node.property, {
                            name: 'scheduleOnRN',
                          })) ||
                          (member.node.computed &&
                            t.isStringLiteral(member.node.property, {
                              value: 'scheduleOnRN',
                            }))) &&
                        call.isVariableDeclarator() &&
                        call.node.init === member.node
                      ? call
                      : null
                if (
                  aliasDeclaration &&
                  t.isIdentifier(aliasDeclaration.node.id)
                ) {
                  const alias = aliasDeclaration.scope.getBinding(
                    aliasDeclaration.node.id.name,
                  )
                  if (alias?.referencePaths.some(enclosingWorklet)) {
                    throw aliasDeclaration.buildCodeFrameError(
                      'Use a direct scheduleOnRN call in an explicit ReScript worklet; do not capture its runtime alias.',
                    )
                  }
                }
                keptReferences++
                continue
              }
              if (
                !member.isMemberExpression() ||
                member.node.object !== reference.node ||
                member.node.computed ||
                !t.isIdentifier(member.node.property, {name: 'scheduleOnRN'}) ||
                !call.isCallExpression() ||
                call.node.callee !== member.node
              ) {
                throw reference.buildCodeFrameError(
                  'Use a direct scheduleOnRN call in an explicit ReScript worklet; do not capture its runtime namespace.',
                )
              }
              local ??= program.scope.generateUidIdentifier('scheduleOnRN')
              const identifier = t.cloneNode(local)
              identifier.loc = member.node.loc
              member.replaceWith(identifier)
            }
            if (!local) continue
            changed = true
            const named = t.importSpecifier(local, t.identifier('scheduleOnRN'))
            if (keptReferences === 0) {
              declaration.node.specifiers = declaration.node.specifiers
                .filter(specifier => specifier !== namespace)
                .concat(named)
            } else {
              // ECMAScript does not permit named and namespace specifiers in
              // the same declaration. Preserve non-worklet namespace uses.
              declaration.insertAfter(
                t.importDeclaration(
                  [named],
                  t.cloneNode(declaration.node.source),
                ),
              )
            }
          }
          if (changed) program.scope.crawl()
        },
      },
    },
  }
}
