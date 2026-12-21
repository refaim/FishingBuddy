-- Wrap OutfitDisplayFrame with our "improvements"
FishingBuddy.OutfitFrame = {};

local DEFAULTUPDATE_WAIT = 0.1;

local function StylePoints(outfit)
   local isp = FishingBuddy.OutfitManager.ItemStylePoints;
   local points = 0;
   if ( outfit )then
      for slot in outfit do
	 if ( outfit[slot].item ) then
	    local _,_,check, enchant = string.find(outfit[slot].item,
						   "^(%d+):(%d+)");
	    points = points + isp(check, enchant);
	 end
      end
   end
   return points;
end

local match;
local function ItemBonusPoints(item)
   local points = 0;
   if ( item and item ~= "" ) then
      if ( not match ) then
	 match = FishingBuddy.GetFishingSkillName().." %+(%d+)";
      end
      FishingOutfitTooltip:SetHyperlink("item:"..item);
      for textline = 2, FishingOutfitTooltip:NumLines() do
	 local line = getglobal("FishingOutfitTooltipTextLeft"..textline);
	 local text = line and line:GetText();
	 if ( text ) then
	    local _,_,bonus = string.find(text, match);
	    if ( bonus ) then
	       points = points + bonus;
	    end
	 end
      end
      -- See if the Eternium Fishing Line has been applied
      local _,_,check, enchant = string.find(item, "^(%d+):(%d+)");
      if ( enchant == "2603" ) then
	 points = points + 5;
      end
   end
   return points;
end

local function BonusPoints(outfit)
   local points = 0;
   if ( outfit )then
      for slot in outfit do
	 points = points + ItemBonusPoints(outfit[slot].item);
      end
   end
   return points;
end

local function UpdateSwitchButton(outfit)
   local msg = OutfitDisplayFrame_SwitchWillFail(FishingOutfitFrame, outfit);
   if ( outfit and not msg ) then
      FishingOutfitSwitchButton:Enable();
   else
      FishingOutfitSwitchButton:Disable();
   end
end

-- outfit support functions
local function GetWasWearing()
   local outfit = FishingBuddy_Player["WasWearing"];
   if ( outfit and next(outfit) ) then
      return outfit;
   end
end

local function SetWasWearing(outfit)
   FishingBuddy_Player["WasWearing"] = outfit;
end

local function GetOutfit()
   local outfit = FishingBuddy_Player["Outfit"];
   if ( outfit and next(outfit) ) then
      return outfit;
   end
end

local saved_outfit;
local function SetOutfit(outfit)
   saved_outfit = outfit;
   FishingBuddy_Player["Outfit"] = outfit;
end

local updateWait = DEFAULTUPDATE_WAIT;
FishingBuddy.OutfitFrame.Update = function(elapsed)
   updateWait = updateWait - elapsed;
   if ( updateWait <= 0 ) then
      UpdateSwitchButton(saved_outfit);
      FishingOutfitUpdate:Hide();
   end
end

local function UpdateStyleInfo(outfit)
   local points = BonusPoints(outfit);
   if ( points >= 0 ) then
      points = "+"..points;
   else
      points = 0 - points;
      points = "-"..points;
   end
   FishingOutfitSkill:SetText(FishingBuddy.CONFIG_SKILL_TEXT..points);
   points = StylePoints(outfit);
   local pstring;
   if ( points == 1 ) then
      pstring = FishingBuddy.POINT;
   else
      pstring = FishingBuddy.POINTS;
   end
   FishingOutfitStyle:SetText(FishingBuddy.CONFIG_STYLISH_TEXT..points.." "..pstring);
end

local function OutfitChanged(button)
   local outfit = OutfitDisplayFrame_GetOutfit(FishingOutfitFrame);
   if ( outfit ) then
      SetOutfit(outfit);
   end
   UpdateStyleInfo(outfit);
   FishingOutfitFrame.valid = true;
   updateWait = DEFAULTUPDATE_WAIT;
   FishingOutfitUpdate:Show();
end

FishingBuddy.OutfitFrame.OnShow = function()
   if ( not this.valid ) then
      saved_outfit = GetOutfit();
   end
   OutfitDisplayFrame_SetOutfit(FishingOutfitFrame, saved_outfit);
   UpdateSwitchButton(saved_outfit);
   if ( not this.valid ) then
      OutfitChanged();
   end
end

local function ODF_Initialize()
   saved_outfit = GetOutfit();
   OutfitDisplayFrame_SetOutfit(FishingOutfitFrame, saved_outfit);
end

-- the user has chosen us, make sure everything is set up the way we need
local function ODF_Choose(useme)
   if ( FishingOutfitFrame ) then
      if ( useme ) then
	 FishingBuddy.EnableSubFrame("FishingOutfitFrame");
      else
	 FishingBuddy.DisableSubFrame("FishingOutfitFrame");
      end
   end
end
FishingBuddy.OutfitFrame.Choose = ODF_Choose;

-- only have one outfit at the moment
-- don't switch if
-- we can't find everything in the outfit
-- we have saved stuff but we're not wearing everything in the outfit
-- We don't have the outfit display frame!
local function ODF_Switch()
   if (CursorHasItem()) then
      FishingBuddy.UIError(FishingBuddy.CURSORBUSYMSG);
      return;
   end
   if ( OutfitDisplayFrame_IsSwapping() ) then
      FishingBuddy.UIError(OUTFITDISPLAYFRAME_TOOFASTMSG);
      return;
   end
   
   local isfishing = FishingBuddy.API.IsFishingPole();
   local outfit = GetOutfit();
   local waswearing = GetWasWearing();
   if ( waswearing ) then
      local msg;
      
      if ( isfishing ) then
	 msg = OutfitDisplayFrame_SwitchWillFail(FishingOutfitFrame, waswearing);
      else
	 msg = FishingBuddy.CANTSWITCHBACK;
	 SetWasWearing(nil);
      end
      
      if ( msg ) then
	 FishingBuddy.UIError(msg);
	 return;
      end
      local check = OutfitDisplayFrame_SwitchOutfit(waswearing);
      if ( check ) then
	 SetWasWearing(nil);
	 return isfishing;
      end
   elseif ( outfit ) then
      local msg;
      if ( not isfishing ) then
	 msg = OutfitDisplayFrame_SwitchWillFail(FishingOutfitFrame, outfit);
      else
	 msg = FishingBuddy.POLEALREADYEQUIPPED;
      end
      if ( msg ) then
	 FishingBuddy.UIError(msg);
	 return;
      end
      local waswearing = OutfitDisplayFrame_SwitchOutfit(outfit);
      if ( waswearing ) then
	 SetWasWearing(waswearing);
	 return isfishing;
      end
   else
      FishingBuddy.UIError(FishingBuddy.NOOUTFITDEFINED);
   end
end

FishingBuddy.OutfitFrame.Button_OnClick = function()
   -- make sure we have the current state
   SetOutfit(OutfitDisplayFrame_GetOutfit(FishingOutfitFrame));
   FishingBuddy.OutfitManager.Switch();
end

-- outfit debugging functions
FishingBuddy.Commands["outfit"] = {};
FishingBuddy.Commands["outfit"].func =
   function(what)
      if ( what and FishingOutfitFrame ) then
	 if ( what == FishingBuddy.RESET ) then
	    SetWasWearing(nil);
	 elseif ( what == "dump" ) then
	    FishingBuddy.Debug("Outfit");
	    FishingBuddy.Dump(GetOutfit());
	    FishingBuddy.Debug("Was Wearing");
	    FishingBuddy.Dump(GetWasWearing());
	 end
      end
      return true;
   end;

function FishingBuddy.OutfitFrame.Create()
   if not IsAddOnLoaded("OutfitDisplayFrame") or type(OutfitDisplayFrame_OnLoad) ~= "function" then
      return;
   end

   -- The provider's template runs its own OnLoad and supplies the equipment slots.
   local frame = CreateFrame("Frame", "FishingOutfitFrame", FishingBuddyFrame, "OutfitDisplayFrame");
   frame:Hide();
   frame:SetAllPoints(FishingBuddyFrame);
   frame:EnableMouse(true);
   frame:SetScript("OnShow", FishingBuddy.OutfitFrame.OnShow);
   frame.OutfitChanged = OutfitChanged;

   local skill = CreateFrame("Button", "FishingOutfitSkill", frame, "FishingOutfitFrameLabel");
   skill:SetPoint("RIGHT", FishingOutfitFrameHandsSlotCheckBox, "LEFT", -15, 0);
   skill.tooltip = FishingBuddy.CONFIG_SKILL_INFO;

   local style = CreateFrame("Button", "FishingOutfitStyle", frame, "FishingOutfitFrameLabel");
   style:SetPoint("TOPLEFT", skill, "BOTTOMLEFT", 0, 0);
   style.tooltip = FishingBuddy.CONFIG_STYLISH_INFO;

   local switch = CreateFrame("Button", "FishingOutfitSwitchButton", frame, "UIPanelButtonTemplate");
   switch:SetWidth(160);
   switch:SetHeight(21);
   switch:SetPoint("TOP", frame, "TOP", 0, -48);
   switch:SetText(FishingBuddy.SWITCHOUTFIT);
   switch:SetScript("OnClick", FishingBuddy.OutfitFrame.Button_OnClick);
   switch:SetScript("OnEnter", function()
      GameTooltip:SetOwner(this, "ANCHOR_RIGHT");
      GameTooltip:SetText(FishingBuddy.SWITCHOUTFIT_INFO);
      GameTooltip:Show();
   end);
   switch:SetScript("OnLeave", function() GameTooltip:Hide() end);

   local update = CreateFrame("Frame", "FishingOutfitUpdate", frame);
   update:Hide();
   update:SetScript("OnUpdate", function() FishingBuddy.OutfitFrame.Update(arg1) end);

   FishingBuddy.OutfitManager.RegisterManager("OutfitDisplayFrame", ODF_Initialize, ODF_Choose, ODF_Switch);
end
