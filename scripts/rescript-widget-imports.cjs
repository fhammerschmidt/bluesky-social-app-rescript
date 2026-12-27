// Expo serializes the function body, without its module scope. ReScript emits
// namespace imports for JSX and FFI. Only direct static references to the
// precise runtime globals made available by Expo may survive extraction.
/**
 * @param {{types: typeof import('@babel/types')}} api
 * @returns {import('@babel/core').PluginObj}
 */
module.exports = function rescriptWidgetImports({types: t}) {
  const runtime = new Map([
    ['react/jsx-runtime', new Set(['jsx', 'jsxs', 'Fragment'])],
    [
      '@expo/ui/swift-ui',
      new Set([
        'Divider',
        'HStack',
        'Image',
        'Link',
        'Spacer',
        'Text',
        'VStack',
      ]),
    ],
    [
      '@expo/ui/swift-ui/modifiers',
      new Set([
        'background',
        'clipShape',
        'containerBackground',
        'font',
        'foregroundStyle',
        'frame',
        'layoutPriority',
        'lineLimit',
        'minimumScaleFactor',
        'padding',
        'resizable',
        'widgetURL',
      ]),
    ],
    [
      '@expo/ui/jetpack-compose',
      new Set([
        'Box',
        'Button',
        'Column',
        'Image',
        'LazyColumn',
        'Row',
        'Spacer',
        'Text',
      ]),
    ],
    [
      '@expo/ui/jetpack-compose/modifiers',
      new Set([
        'background',
        'cornerRadius',
        'fillMaxSize',
        'fillMaxWidth',
        'height',
        'padding',
        'paddingAll',
        'size',
        'width',
      ]),
    ],
  ])
  const builtins = new Set([
    'undefined',
    'Array',
    'Math',
    'String',
    'Number',
    'Boolean',
    'Object',
    'JSON',
    'Date',
  ])
  return {
    name: 'rescript-widget-imports',
    visitor: {
      Program: {
        enter(program, state) {
          if (
            !state.filename?.endsWith('.res.js') ||
            state.filename.endsWith('.registry.res.js')
          )
            return
          const widgetFunctions = new Set()
          program.traverse({
            Function(widget) {
              if (
                !t.isBlockStatement(widget.node.body) ||
                !widget.node.body.directives?.some(
                  d => d.value.value === 'widget',
                )
              )
                return
              widgetFunctions.add(widget.node)
              if (widget.scope.getBinding('globalThis'))
                throw widget.buildCodeFrameError(
                  'A ReScript widget layout cannot shadow globalThis.',
                )
              widget.traverse({
                ReferencedIdentifier(reference) {
                  const binding = reference.scope.getBinding(
                    reference.node.name,
                  )
                  if (!binding) {
                    if (!builtins.has(reference.node.name))
                      throw reference.buildCodeFrameError(
                        'Widget layout has an unsupported free global: ' +
                          reference.node.name,
                      )
                    return
                  }
                  if (
                    binding.path === widget ||
                    binding.path.findParent(p => p === widget)
                  )
                    return
                  if (
                    binding.path.isImportNamespaceSpecifier() &&
                    binding.path.parentPath?.isImportDeclaration()
                  ) {
                    const source = binding.path.parentPath.node.source.value
                    const member = reference.parentPath
                    if (
                      runtime.has(source) &&
                      member.isMemberExpression() &&
                      member.node.object === reference.node &&
                      !member.node.computed &&
                      t.isIdentifier(member.node.property) &&
                      runtime.get(source).has(member.node.property.name)
                    ) {
                      if (reference.scope.getBinding('globalThis'))
                        throw reference.buildCodeFrameError(
                          'A ReScript widget layout cannot shadow globalThis.',
                        )
                      const replacement = t.memberExpression(
                        t.identifier('globalThis'),
                        t.identifier(member.node.property.name),
                      )
                      t.inherits(replacement, member.node)
                      member.replaceWith(replacement)
                      member.skip()
                      return
                    }
                  }
                  throw reference.buildCodeFrameError(
                    'Widget layout cannot capture module-scope binding ' +
                      reference.node.name +
                      '; use a supported Expo runtime export or keep the helper inside the layout.',
                  )
                },
              })
              widget.skip()
            },
          })
          if (!widgetFunctions.size) return
          // The layout-registry resolver stubs even Babel's interop helper.
          // Unused namespaces would otherwise require that missing helper at
          // module initialization. Keep module side effects as bare imports;
          // use Expo's normal named createWidget import for registering a
          // function that will be serialized by the widget plugin.
          program.scope.crawl()
          for (const declaration of program.get('body')) {
            if (!declaration.isImportDeclaration()) continue
            const source = declaration.node.source.value
            if (!runtime.has(source) && source !== 'expo-widgets') {
              throw declaration.buildCodeFrameError(
                'Widget layout module has an unsupported registry import: ' +
                  source,
              )
            }
            const namespace = declaration
              .get('specifiers')
              .find(specifier => specifier.isImportNamespaceSpecifier())
            if (!namespace?.isImportNamespaceSpecifier()) continue
            const name = namespace.node.local.name
            const binding = program.scope.getBinding(name)
            if (!binding) continue
            if (source !== 'expo-widgets') {
              if (binding.referencePaths.length)
                throw namespace.buildCodeFrameError(
                  'Widget layout module cannot retain a namespace import after extraction: ' +
                    source,
                )
              namespace.remove()
              continue
            }
            let named
            let keptReferences = 0
            for (const reference of binding.referencePaths) {
              const member = reference.parentPath
              const call = member.parentPath
              if (
                !member.isMemberExpression() ||
                member.node.object !== reference.node ||
                member.node.computed ||
                !t.isIdentifier(member.node.property, {name: 'createWidget'}) ||
                !call.isCallExpression() ||
                call.node.callee !== member.node
              ) {
                keptReferences++
                continue
              }
              const layout = call.get('arguments')[1]
              const layoutBinding = layout?.isIdentifier()
                ? layout.scope.getBinding(layout.node.name)
                : undefined
              const layoutNode = layoutBinding?.path.isVariableDeclarator()
                ? layoutBinding.path.node.init
                : layoutBinding?.path.node
              if (!widgetFunctions.has(layoutNode ?? layout?.node)) {
                keptReferences++
                continue
              }
              named ??= program.scope.generateUidIdentifier('createWidget')
              member.replaceWith(t.inherits(t.cloneNode(named), member.node))
            }
            if (!named || keptReferences)
              throw namespace.buildCodeFrameError(
                'Widget layout module may only register marked layouts through the expo-widgets createWidget export.',
              )
            const specifier = t.importSpecifier(
              named,
              t.identifier('createWidget'),
            )
            namespace.replaceWith(specifier)
          }
        },
      },
    },
  }
}
