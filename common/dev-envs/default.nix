{ pkgs }:

{
  cpp-clean = import ./cpp/cpp-clean { inherit pkgs; };
  cpp-oi = import ./cpp/cpp-oi { inherit pkgs; };

  go-pure = import ./go/pure { inherit pkgs; };

  rust = import ./rust { inherit pkgs; };
}
