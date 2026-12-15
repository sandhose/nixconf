{ pkgs, lib, ... }:

{
  home.sessionVariables = {
    EDITOR = "nvim";
    PAGER = "less";
    LESS = "-I -M -R --shift 5";
    PATH = "$HOME/.local/bin:$HOME/.cargo/bin:$PATH";
    LIBRARY_PATH = ''${lib.makeLibraryPath [ pkgs.libiconv ]}''${LIBRARY_PATH:+:$LIBRARY_PATH}'';
  };
}
