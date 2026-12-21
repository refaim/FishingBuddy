-- Titan Panel support

FishingBuddy.Titan = {};

local function SetRegistry(button)
   button.registry = {
      id = FishingBuddy.ID,
      menuText = FishingBuddy.NAME,
      version = FishingBuddy.VERSION,
      category = "Profession",
      icon = "Interface\\AddOns\\FishingBuddy\\Icons\\Fishing-Icon",
      iconWidth = 16,
      tooltipTitle = FishingBuddy.NAME,
      tooltipTextFunction = "TitanPanelFishingBuddyButton_GetTooltipText",
      savedVariables = {
	     ShowIcon = 1,
      }
   };	

   button:RegisterEvent("PLAYER_ENTERING_WORLD");
end

FishingBuddy.Titan.OnClick = function(button)
   if (button == "LeftButton") then
      if (FishingBuddy.GetSetting("TitanClickToSwitch") == 1) then
	 FishingBuddy.Command(FishingBuddy.SWITCH);
      else
	 FishingBuddy.Command("");
      end
   end
end

FishingBuddy.Titan.OnEvent = function()
   if TitanPanelButton_UpdateButton then
      TitanPanelButton_UpdateButton(FishingBuddy.ID);	
      TitanPanelButton_UpdateTooltip();
   end
end

function TitanPanelFishingBuddyButton_GetTooltipText()
   return FishingBuddy.TooltipBody("TitanClickToSwitch");
end

function TitanPanelRightClickMenu_PrepareFishingBuddyMenu()
   TitanPanelRightClickMenu_AddTitle(TitanPlugins[FishingBuddy.ID].menuText);

   FishingBuddy.MakeDropDown(FishingBuddy.CLICKTOSWITCH_ONOFF, "TitanClickToSwitch");

   TitanPanelRightClickMenu_AddSpacer();	
   TitanPanelRightClickMenu_AddCommand(TITAN_PANEL_MENU_HIDE,
				       FishingBuddy.ID,
				       TITAN_PANEL_MENU_FUNC_HIDE);
end


if (IsAddOnLoaded("Titan") or IsAddOnLoaded("TitanPanel"))
      and type(TitanPanelButton_OnLoad) == "function"
      and type(TitanPanelButton_OnClick) == "function"
      and type(TitanPanelButton_UpdateButton) == "function"
      and type(TitanPanelButton_UpdateTooltip) == "function" then
   local button = CreateFrame("Button", "TitanPanelFishingBuddyButton", UIParent, "TitanPanelIconTemplate");
   button:SetFrameStrata("FULLSCREEN");
   button:SetToplevel(true);
   SetRegistry(button);

   -- Titan registers the plugin from the legacy 'this' global.
   local previous = this;
   this = button;
   TitanPanelButton_OnLoad();
   this = previous;

   button:SetScript("OnEvent", FishingBuddy.Titan.OnEvent);
   button:SetScript("OnClick", function()
      FishingBuddy.Titan.OnClick(arg1);
      TitanPanelButton_OnClick(arg1);
   end);
end
