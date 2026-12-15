{ pkgs }:

{
  cpp-clean = import ./cpp/cpp-clean { inherit pkgs; };
  cpp-oi = import ./cpp/cpp-oi { inherit pkgs; };

  go-pure = import ./go/pure { inherit pkgs; };

  godot-cpp = import ./godot/godot-cpp { inherit pkgs; };

  rust = import ./rust { inherit pkgs; };
}
