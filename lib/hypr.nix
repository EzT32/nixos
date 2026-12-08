# lib/hypr.nix

# Exposed as inputs.self.lib.hypr.
{ lib, ... }:
let
  inline = lib.generators.mkLuaInline;
  toLua = lib.generators.toLua { multiline = false; };
in
rec {
  # Lua for a dispatcher call. `args` is plain Nix, rendered (and escaped) by toLua.
  #   dsp "window.close" { }                      -> hl.dsp.window.close()
  #   dsp "window.float" { action = "toggle"; }   -> hl.dsp.window.float({ ["action"] = "toggle" })
  #   dsp "exec_cmd" "kitty"                      -> hl.dsp.exec_cmd("kitty")
  dsp =
    name: args: "hl.dsp.${name}(${lib.optionalString (args != null && args != { }) (toLua args)})";

  exec = dsp "exec_cmd";

  bindWith = flags: keys: action: {
    _args = [
      keys
      (inline action)
    ]
    ++ lib.optional (flags != { }) flags;
  };

  bind = bindWith { };
}
