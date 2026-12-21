-- InfoBar support

FishingBuddy.InfoBar = {};

local function ConfigureButton(button)
   button:RegisterForClicks("LeftButtonUp", "RightButtonUp");

   button.info = {
      name = FishingBuddy.NAME,
      version = FishingBuddy.CURRENTVERSION/100,
      tooltip = FishingBuddy.InfoBar.Tooltip,
   };	
end

FishingBuddy.InfoBar.OnClick = function(button)
   if (button == "LeftButton") then
      if (FishingBuddy.GetSetting("InfoBarClickToSwitch") == 1) then
	 FishingBuddy.Command(FishingBuddy.SWITCH);
      else
	 FishingBuddy.Command("");
      end
   elseif ( IsShiftKeyDown() ) then
      ToggleFishingBuddyFrame("FishingOptionsFrame");
   else
      -- Toggle menu
      local menu = getglobal("FishingBuddyInfoBarMenu");
      menu.point = "TOPRIGHT";
      menu.relativePoint = "CENTER";
      local level = 1;
      ToggleDropDownMenu(level, nil, menu, "IB_FishingBuddy", 0, 0);
   end
end

FishingBuddy.InfoBar.Tooltip = function()
   return FishingBuddy.TooltipBody("InfoBarClickToSwitch");
end

FishingBuddy.InfoBar.Menu_Initialize = function()
   FishingBuddy.MakeDropDown(FishingBuddy.CLICKTOSWITCH_ONOFF,
		"InfoBarClickToSwitch");
end

if IsAddOnLoaded("InfoBar") and InfoBarFrame then
   local button = CreateFrame("Button", "IB_FishingBuddy", InfoBarFrame, "IB_BaseFrame");
   button:SetWidth(16);
   button:SetHeight(16);
   local icon = button:CreateTexture("IB_FishingBuddyIcon", "ARTWORK");
   icon:SetWidth(16);
   icon:SetHeight(16);
   icon:SetTexture("Interface\\AddOns\\FishingBuddy\\Icons\\Fishing-Icon");
   icon:SetPoint("LEFT", button, "LEFT", 0, 0);

   local menu = CreateFrame("Frame", "FishingBuddyInfoBarMenu", button, "UIDropDownMenuTemplate");
   menu:SetFrameLevel(0);
   UIDropDownMenu_SetWidth(180, menu);
   menu:SetScript("OnShow", function()
      UIDropDownMenu_Initialize(this, FishingBuddy.InfoBar.Menu_Initialize, "MENU");
   end);

   ConfigureButton(button);
   button:SetScript("OnClick", function() FishingBuddy.InfoBar.OnClick(arg1) end);
end
