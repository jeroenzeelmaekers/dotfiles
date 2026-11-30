{ ... }:
{
  services.colima = {
    enable = true;

    profiles.default = {
      isActive = true;
      isService = true;
      setDockerHost = true;
      # colima writes back to colima.yaml on start, so it can't be a read-only store symlink
      mutableSettings = true;

      settings = {
        # Native arm64 VM via Apple's Virtualization.framework
        arch = "aarch64";
        vmType = "vz";
        # Run amd64-only images through Rosetta 2 instead of QEMU
        rosetta = true;
        mountType = "virtiofs";

        cpu = 4;
        memory = 8;
        disk = 60;
        runtime = "docker";
      };
    };
  };
}
