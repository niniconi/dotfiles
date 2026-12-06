# gtk - opt GTK applications into DMS' generated colour scheme

{ lib, ... }:

{
  # DMS only refreshes GTK when gtk-3.0/gtk.css itself contains
  # dank-colors.css, so write real files rather than store symlinks.
  home.activation.writeDmsGtkCss = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    mkdir -p "$HOME/.config/gtk-3.0" "$HOME/.config/gtk-4.0"
    printf '@import url("dank-colors.css");\n' > "$HOME/.config/gtk-3.0/gtk.css"
    printf '@import url("dank-colors.css");\n' > "$HOME/.config/gtk-4.0/gtk.css"
  '';
}
