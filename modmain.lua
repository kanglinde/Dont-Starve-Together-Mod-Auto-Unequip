local thres = GetModConfigData("thres")
local unequip = GetModConfigData("unequip")
local notify = GetModConfigData("notify")
local lan = GetModConfigData("lan")

local function IsRepairable(item)
     local REPAIRABLES = {
          "eyemaskhat",
          "shieldofterror",
          "dreadstonehat",
          "armordreadstone",
          "siving_mask",
     }

     for _,v in ipairs(REPAIRABLES) do
          if item.prefab == v then return true end
     end

     local REPAIRABLE_TAG = {
          "needssewing",
          "healthrepairable",
          "workrepairable",
          "finiteusesrepairable",
     }

     for _,v in pairs(GLOBAL.FUELTYPE) do
          table.insert(REPAIRABLE_TAG, v.."_fueled")
     end

     for _,v in pairs(GLOBAL.MATERIALS) do
          table.insert(REPAIRABLE_TAG, "repairable_"..v)
     end

     for _,v in pairs(GLOBAL.FORGEMATERIALS) do
          table.insert(REPAIRABLE_TAG, "forgerepairable_"..v)
     end

     for _,v in ipairs(REPAIRABLE_TAG) do
          if item:HasTag(v) then return true end
     end

     return false
end

local function DoTalkSound(inst)
     local TALKER_PATH_OVERRIDE = {   -- inst.talker_path_override
          wonkey = "monkeyisland/characters/",
          webber = "dontstarve_DLC001/characters/",
          wanda = "wanda2/characters/",
          wathgrithr = "dontstarve_DLC001/characters/",
     }

     local talker_path = "dontstarve/characters/"
     for k,v in pairs(TALKER_PATH_OVERRIDE) do
          if inst.prefab == k then talker_path = v end
     end

     inst.SoundEmitter:PlaySound(talker_path..inst.prefab.."/talk_LP", "talk")
     inst:DoTaskInTime(2, function() inst.SoundEmitter:KillSound("talk") end)
end

local function AutoUnequip(inst)
     local ThePlayer = GLOBAL.ThePlayer
     local item = inst._parent

     if not (item.replica.equippable and item.replica.equippable:IsEquipped() and 
          item.replica.inventoryitem and item.replica.inventoryitem:IsHeldBy(ThePlayer) and 
          inst.percentused:value() <= thres and IsRepairable(item)) then
          return
     end

     if notify == true then
          DoTalkSound(ThePlayer)
          local msg = " is "..inst.percentused:value().."% left"
          if lan == "zh" then
               msg = " 剩余 "..inst.percentused:value().."%"
          end
          ThePlayer.components.talker:Say(item.name..msg)
     end

     if unequip == true then
          item.unequiptask = item:DoPeriodicTask(0, function()
               if item.replica.equippable:IsEquipped() then
                    ThePlayer.replica.inventory:ControllerUseItemOnSelfFromInvTile(item)
               elseif item.unequiptask then
                    item.unequiptask:Cancel()
                    item.unequiptask = nil
               end
          end)
     end
end

local function ShouldCheck(item)
     if not item.replica.equippable then return false end

     local EXCEPTIONS = { "lantern", "minerhat" } 

     for _,v in pairs(EXCEPTIONS) do
          if item.prefab == v then return false end
     end

     return true
end

AddPrefabPostInit("inventoryitem_classified", function(inst)
     inst:DoTaskInTime(0, function()
          if inst._parent and ShouldCheck(inst._parent) then
               inst:ListenForEvent("percentuseddirty", function() AutoUnequip(inst) end)
          end
     end)
end)