{ pkgs, ... }:

{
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
