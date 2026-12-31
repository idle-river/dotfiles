{ pkgs, ... }:

{
  # colima -> krunkit -> gfxstream fails to compile with clang 23 on Darwin.
  # Remove once https://github.com/NixOS/nixpkgs/pull/607718 is in nixpkgs-unstable.
  nixpkgs.overlays = [
    (_final: prev: {
      gfxstream = prev.gfxstream.overrideAttrs (old: {
        postPatch = (old.postPatch or "") + ''
          substituteInPlace host/gl/glestranslator/EGL/MacNative.m \
            --replace-fail 'IOSurfaceRef* surface = (IOSurfaceRef*)iosurface;' 'IOSurfaceRef surface = (IOSurfaceRef)iosurface;'
        '';
      });
    })
  ];

  environment.systemPackages = with pkgs; [
    helmfile
    kubectl
    kubernetes-helm
    lima
    minikube
    colima
    docker
    docker-buildx
    docker-compose
    lazydocker
    qemu
    utm
    container
  ];
}
