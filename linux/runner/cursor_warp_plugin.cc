#include "cursor_warp_plugin.h"

#include <cstring>
#include <flutter_linux/flutter_linux.h>
#include <gtk/gtk.h>

#ifdef GDK_WINDOWING_X11
#include <X11/Xlib.h>
#include <gdk/gdkx.h>
#endif

#define CURSOR_WARP_CHANNEL "com.example.cursor_warp"

static void method_call_handler(FlMethodChannel *channel,
                                FlMethodCall *method_call, gpointer user_data) {
  const gchar *method = fl_method_call_get_name(method_call);

  if (strcmp(method, "warpCursor") == 0) {
    FlValue *args = fl_method_call_get_args(method_call);

    if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
      fl_method_call_respond_error(method_call, "INVALID_ARGS",
                                   "Expected map with x and y", nullptr,
                                   nullptr);
      return;
    }

    FlValue *x_val = fl_value_lookup_string(args, "x");
    FlValue *y_val = fl_value_lookup_string(args, "y");

    if (x_val == nullptr || y_val == nullptr) {
      fl_method_call_respond_error(method_call, "INVALID_ARGS",
                                   "x and y are required", nullptr, nullptr);
      return;
    }

    int x = fl_value_get_int(x_val);
    int y = fl_value_get_int(y_val);

    gboolean success = FALSE;

#ifdef GDK_WINDOWING_X11
    GdkDisplay *display = gdk_display_get_default();
    if (GDK_IS_X11_DISPLAY(display)) {
      Display *xdisplay = gdk_x11_display_get_xdisplay(display);
      Window root = DefaultRootWindow(xdisplay);

      // Warp cursor to absolute screen coordinates
      XWarpPointer(xdisplay, None, root, 0, 0, 0, 0, x, y);
      XFlush(xdisplay);
      success = TRUE;
    }
#endif

    g_autoptr(FlValue) result = fl_value_new_bool(success);
    fl_method_call_respond_success(method_call, result, nullptr);
  } else {
    fl_method_call_respond_not_implemented(method_call, nullptr);
  }
}

void cursor_warp_plugin_register_with_registrar(FlPluginRegistrar *registrar) {
  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();

  FlBinaryMessenger *messenger = fl_plugin_registrar_get_messenger(registrar);

  g_autoptr(FlMethodChannel) channel = fl_method_channel_new(
      messenger, CURSOR_WARP_CHANNEL, FL_METHOD_CODEC(codec));

  fl_method_channel_set_method_call_handler(channel, method_call_handler,
                                            nullptr, nullptr);
}
