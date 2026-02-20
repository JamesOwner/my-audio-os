{ config, pkgs, lib, ... }:

{
  imports = [
    # Grafický instalátor a prostředí XFCE
    <nixpkgs/nixos/modules/installer/cd-dvd/installation-cd-graphical-calamares-xfce.nix>
  ];

  # --- BOOTLOADER A MULTI-BOOT (Windows, Linux, FydeOS) ---
  boot.loader = {
    efi.canTouchEfiVariables = true;
    grub = {
      enable = true;
      device = "nodev";
      efiSupport = true;
      useOSProber = true; # Najde ostatní systémy
      configurationLimit = 10;
    };
  };

  # --- JÁDRO A OPTIMALIZACE PRO AUDIO (Musnix) ---
  # Použijeme Real-time kernel pro nejnižší možnou latenci
  boot.kernelPackages = pkgs.linuxPackages-rt_latest;
  boot.kernelParams = [ "threadirqs" "cpufreq.default_governor=performance" ];
  powerManagement.cpuFreqGovernor = "performance";

  # --- GRAFIKA (Nvidia) ---
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.opengl = {
    enable = true;
    driSupport32Bit = true;
  };
  hardware.nvidia = {
    modesetting.enable = true;
    open = false; # Použijeme stabilní uzavřené ovladače
  };

  # --- ZVUKOVÝ SYSTÉM (PipeWire Pro-Audio) ---
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
    wireplumber.enable = true;
  };

  # --- KOMPLETNÍ SOFTWAROVÁ VÝBAVA ---
  environment.systemPackages = with pkgs; [
    # --- Hudební Produkce (DAW & Editory) ---
    reaper
    ardour
    lmms
    audacity
    mixxx
    hydrogen    # Bicí automat
    guitarix    # Simulace aparátů
    
    # --- Pluginy a Bridge ---
    carla       # Plugin host
    lsp-plugins
    calf
    zam-plugins
    yabridge    # Spouštění Windows VST pluginů
    wineWowPackages.stable
    
    # --- AI HUDABNÍ ASISTENTI ---
    python311Packages.demucs    # AI separace stop (vokály/nástroje)
    ollama                      # Lokální AI (lze spustit Llama 3)
    
    # --- Grafika a Média ---
    gimp
    inkscape
    vlc
    obs-studio
    
    # --- Systém a Internet ---
    firefox
    git
    wget
    htop
    pavucontrol
    unzip
    p7zip
    gnome.gnome-disk-utility
  ];

  # --- NASTAVENÍ SYSTÉMU ---
  networking.hostName = "MasterNote-Audio-AI";
  time.timeZone = "Europe/Prague";
  i18n.defaultLocale = "cs_CZ.UTF-8";
  
  # Povolení nesvobodného softwaru
  nixpkgs.config.allowUnfree = true;

  # ZSH Terminál (přizpůsobený)
  programs.zsh = {
    enable = true;
    ohMyZsh = {
      enable = true;
      theme = "agnoster";
      plugins = [ "git" "sudo" ];
    };
  };
  users.defaultUserShell = pkgs.zsh;

  # Experimentální funkce
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  system.stateVersion = "23.11";
}
