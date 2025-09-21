name = "Auto Unequip"
author = "K"
version = "3.1.1"
description = "version: "..version
api_version = 10

icon_atlas = "modicon.xml"
icon = "modicon.tex"

dst_compatible = true
client_only_mod = true

local function AddOption(des, data)
     return { description = des or "", data = data or "" }
end

local function AddNumOptions(min, max)
     local options = {}
     local diff = min
     while min <= max do
          options[min-diff+1] = AddOption(min, min)
          min = min + 1
     end
     return options
end

configuration_options = {
     {
          name = "thres",
          label = "Durability Threshold/耐久度 (%)",
          options = AddNumOptions(5, 50),
          default = 10,
     },
     {
          name = "unequip",
          label = "Unequip/卸下",
          options = { AddOption("On", true), AddOption("Off", false) },
          default = true,
          hover = "Unequip repairable items.\n卸下可修复装备"
     },
     {
          name = "notify",
          label = "Notification/提示",
          options = { AddOption("On", true), AddOption("Off", false) },
          default = true,
          hover = "Character speaks reminder lines.\n人物说提示语",
     },
     {
          name = "lan",
          label = "Language/语言设置",
          hover = "",
          options = { AddOption("English", "en"), AddOption("中文", "zh") },
          default = "en",
     },
}