{ pkgs }:

{
  cpp-clean = import ./cpp/cpp-clean { inherit pkgs; };

  rust = import ./rust { inherit pkgs; };
}
