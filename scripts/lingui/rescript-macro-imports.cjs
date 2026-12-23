// ReScript's JS backend emits namespace imports. Lingui macros require
// named imports, and otherwise remove the namespace without expanding calls.
// Keep this adapter limited to direct calls/tags in emitted ReScript files.
module.exports = function rescriptLinguiMacroImports({types: t}) {
  const source = '@lingui/core/macro'
  const supported = new Set(['t', 'msg'])
  return {
    name: 'rescript-lingui-macro-imports',
    visitor: {
      Program: {
        enter(program, state) {
          if (!state.filename?.endsWith('.res.js')) return
          let changed = false
          for (const declaration of program.get('body')) {
            if (
              !declaration.isImportDeclaration() ||
              declaration.node.source.value !== source
            ) {
              continue
            }
            const namespace = declaration.node.specifiers.find(specifier =>
              t.isImportNamespaceSpecifier(specifier),
            )
            if (!namespace) continue
            changed = true
            const binding = program.scope.getBinding(namespace.local.name)
            const imports = new Map()
            for (const reference of [...binding.referencePaths]) {
              const member = reference.parentPath
              const use = member.parentPath
              if (
                !member.isMemberExpression() ||
                member.node.object !== reference.node ||
                member.node.computed ||
                !t.isIdentifier(member.node.property) ||
                !supported.has(member.node.property.name) ||
                !(
                  (use.isCallExpression() && use.node.callee === member.node) ||
                  (use.isTaggedTemplateExpression() &&
                    use.node.tag === member.node)
                )
              ) {
                throw reference.buildCodeFrameError(
                  'Use direct supported Lingui macro calls or tags in ReScript.',
                )
              }
              const name = member.node.property.name
              if (!imports.has(name)) {
                imports.set(name, program.scope.generateUidIdentifier(name))
              }
              const identifier = t.cloneNode(imports.get(name))
              identifier.loc = member.node.loc
              member.replaceWith(identifier)
            }
            declaration.node.specifiers = declaration.node.specifiers
              .filter(specifier => specifier !== namespace)
              .concat(
                [...imports].map(([name, local]) =>
                  t.importSpecifier(local, t.identifier(name)),
                ),
              )
          }
          if (changed) program.scope.crawl()
        },
      },
    },
  }
}
