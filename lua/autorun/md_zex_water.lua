AddCSLuaFile()

hook.Add("Tick","MD_ZombiesExpansion_water",function()
if SERVER then


for k,v in pairs(ents.FindByClass("npc_zombie")) do
if v.ZEX then
if v:GetNWBool("IsRobber") or v:GetNWBool("IsGhost2") or v:GetNWBool("IsStone") or v:GetNWBool("IsBalloon") or v:GetNWBool("IsBird") or v:GetNWBool("IsFlamenco") or v:GetNWBool("IsLilHorse") or v:GetNWBool("IsBarrier") or v:GetNWBool("IsMelonThrower") or v:GetNWBool("IsTwirl") or (v:GetNWBool("IsPogo") and !v:GetNWBool("HasntPogo")) or v:GetNWBool("IsWB") or v:GetNWBool("IsGrave") or v:GetNWBool("IsLil") or v:GetNWBool("IsLilPogo") or v:GetNWBool("IsPostman") or v:GetNWBool("IsReflect") or v:GetNWBool("IsCar") or v:GetNWBool("IsDigger") or v:GetNWBool("IsPlasmaShield") or v:GetNWBool("IsRocket") or v:GetNWBool("IsInvis") or v:GetNWBool("IsDisco") or v:GetNWBool("IsMutated") or v:GetNWBool("IsElectric") or v:GetNWBool("IsHologram") or v:GetNWBool("IsFat") then return end
if v:WaterLevel() >= 2 then
v:SetVelocity(Vector(0,0,5) + v:GetAngles():Forward()*0.5)
elseif v:WaterLevel() == 1 then
v:SetVelocity(Vector(0,0,-7) + v:GetAngles():Forward()*0.5)
end
if v:WaterLevel() >= 1 then
if v:GetEnemy() and v:GetEnemy():IsValid() then
v:PointAtEntity(v:GetEnemy())
v:SetAngles(Angle(0,v:GetAngles().y,0))
end
v:SetGravity(0.0000000000000000000000000001)
else
v:SetGravity(1)
end
if v:WaterLevel() >= 1 then
if !v.Floaty then
v.Floaty = ents.Create("prop_physics")
v.Floaty:SetModel("models/combine_apc_destroyed_gib06.mdl")
v.Floaty:SetModelScale(.7)
v.Floaty:SetPos(v:GetPos() + v:GetAngles():Forward()*52 + v:GetAngles():Right()*15)
v.Floaty:SetAngles(v:GetAngles() + Angle(90,90,0))
v.Floaty:SetParent(v)
v.Floaty:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
v.Floaty:Spawn()
v.Floaty.Cannotbepicked = true
end
else
if v.Floaty and v.Floaty:IsValid() then
v.Floaty:Remove()
v.Floaty = nil
end
end
end
end


end
end)