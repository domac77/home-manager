{
  services.swayosd = {
    enable = true;
    settings = {
      server = {
        style = "/etc/xdg/swayosd/style.css";
        top_margin = 0.85;
        max_volume = 150;
        min_brightness = 5;
        show_percentage = true;
        playerctl_format = "{artist} - {title}";
        keyboard_backlight = true;
        duration = 1000;
      };
    };
  };

  nmt.script = ''
    assertFileContent home-files/.config/swayosd/config.toml \
      ${./settings-expected.toml}
  '';
}
