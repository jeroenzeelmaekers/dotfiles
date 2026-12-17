{ config, ... }:
{
  targets.darwin.defaults = {
    "pl.maketheweb.cleanshotx" = {
      exportPath = "${config.home.homeDirectory}/Pictures/Screenshots";
      showMenubarIcon = false;
      captureWithoutDesktopIcons = true;
      freezeScreen = true;
      popupOnLeftEdge = true;
      popupSize = 2;
      popupAskForDestinationWhenSaving = false;
      deletePopupAfterDragging = true;
    };

    "io.tailscale.ipn.macsys" = {
      HideDockIcon = true;
      TailscaleStartOnLogin = true;
    };
  };
}
