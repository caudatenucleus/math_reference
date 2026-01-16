#ifndef CURSOR_WARP_PLUGIN_H_
#define CURSOR_WARP_PLUGIN_H_

#include <flutter_linux/flutter_linux.h>

G_BEGIN_DECLS

// Registers the cursor warp plugin with the Flutter registrar.
void cursor_warp_plugin_register_with_registrar(FlPluginRegistrar *registrar);

G_END_DECLS

#endif // CURSOR_WARP_PLUGIN_H_
