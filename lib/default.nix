# lib/default.nix
{ ... }@params:
{
  # Exposed as the flake output `lib` (inputs.self.lib).
  hypr = import ./hypr.nix params;
}
