-- See https://wiki.hypr.land/Configuring/Basics/Monitors/

--{%- if device == "desktop" %}
hl.monitor({
  output = "DP-1",
  mode = "1920x1080@164.955",
  position = "0x0",
  scale = "1",
})
hl.monitor({
  output = "HDMI-A-1",
  mode = "1920x1080@60",
  position = "-1920x0",
  scale = "1",
})

for i = 1, 10 do
  hl.workspace_rule({ workspace = tostring(i), monitor = "DP-1" })
  hl.workspace_rule({ workspace = tostring(i + 10), monitor = "HDMI-A-1" })
end
--{% elif device == "laptop" %}
hl.monitor({
  output = "eDP-1",
  mode = "1920x1080@60",
  position = "0x0",
  scale = "1",
})
--{% endif -%}
