AddCSLuaFile()

print("ZEX Pickup File loaded")
hook.Add("Tick","MD_ZombiesExpansion_Pickup",function()
local noai = GetConVar("ai_disabled"):GetFloat()
for k,v in pairs(ents.FindByClass("npc_zombie")) do
if SERVER then
	if v.ZEX then
	if v:GetNWBool("IsRainbow") or v:GetNWBool("IsPaper") or v:GetNWBool("IsPolice") or v:GetNWBool("IsBrick") or v:GetNWBool("IsBombHead") or v:GetNWBool("IsRobber") or v:GetNWBool("IsGunStealer") or v:GetNWBool("IsHeal") or v:GetNWBool("IsDancer") or v:GetNWBool("IsStone") or v:GetNWBool("IsGrave") or v:GetNWBool("IsLil") or v:GetNWBool("IsLilPot") or v:GetNWBool("IsLilCan") or v:GetNWBool("IsLilPogo") or v:GetNWBool("IsPostman") or v:GetNWBool("IsReflect") or v:GetNWBool("IsCar") or v:GetNWBool("IsDigger") or v:GetNWBool("IsPlasmaShield") or v:GetNWBool("IsRocket") or v:GetNWBool("IsInvis") or v:GetNWBool("IsDisco") or v:GetNWBool("IsMutated") or v:GetNWBool("IsElectric") or v:GetNWBool("IsHologram") or v:GetNWBool("IsFat") then return end
	for num,prop in pairs(ents.FindInSphere(v:GetPos(),50)) do
	if prop:GetClass() == "prop_physics" and !prop.Cannotbepicked then

	if prop:GetModel() == "models/props_junk/terracotta01.mdl" then --Flower pot
	if !v:GetNWBool("IsHeadCannon") and !v:GetNWBool("IsBucket") and !v:GetNWBool("IsPot") and !v:GetNWBool("IsBox") and !v:GetNWBool("IsSkull") and !v:GetNWBool("IsComputer") and !v:GetNWBool("IsFoodFight") and !v:GetNWBool("IsWB") and v:GetMaterial("zpot") then
	v:SetMaterial("zpot") v:SetNWBool("IsNormal",false)
	prop:Remove()
	end
	end

	if prop:GetModel() == "models/props_junk/metalbucket01a.mdl" then --Bucket
	if !v:GetNWBool("IsHeadCannon") and !v:GetNWBool("IsBucket") and !v:GetNWBool("IsPot") and !v:GetNWBool("IsBox") and !v:GetNWBool("IsSkull") and !v:GetNWBool("IsComputer") and !v:GetNWBool("IsFoodFight") then
	v:SetMaterial("zbucket") v:SetNWBool("IsNormal",false)
	prop:Remove() 
	end
	end

	if prop:GetModel() == "models/props_c17/oildrum001_explosive.mdl" then --Barrel
	if !v:GetNWBool("IsEMP") and !v:GetNWBool("IsCrate") and !v:GetNWBool("IsPogo") and !v:GetNWBool("IsBalloon") and !v:GetNWBool("IsBird") and !v:GetNWBool("IsMelonThrower") then
	v:SetMaterial("zexpbarrel") v:SetNWBool("IsNormal",false)
	prop:Remove() 
	end
	end


	if prop:GetModel() == "models/props_junk/garbage_newspaper001a.mdl" then --Newspaper
	if !v:GetNWBool("IsTwirl") and !v:GetNWBool("IsBalloon") and !v:GetNWBool("IsBird") and !v:GetNWBool("IsBarrier") and !v:GetNWBool("IsMelonThrower") and !v:GetNWBool("IsHooker") then
	v:SetMaterial("znewspaper")
	v:SetNWBool("IsNormal",false)
	prop:Remove()
	if v:GetNWBool("triggered") then
	v.SpawnedNw = false
	end
	end
	end

	if prop:GetModel() == "models/props_junk/wood_pallet001a.mdl" then
	if !v:GetNWBool("IsBalloon") and !v:GetNWBool("IsBird") and !v:GetNWBool("IsNewspaper") and !v:GetNWBool("IsBarrier") and !v:GetNWBool("IsMelonThrower") and !v:GetNWBool("IsHooker") then
	v:SetMaterial("zbarrier")
	v:SetNWBool("IsNormal",false)
	prop:Remove()
	end
	end
	end
	end
	end
	end
	end
end)