if SERVER then return end

local flatzombiemat = CreateMaterial("ZEX_FlatZombieMaterial", "VertexLitGeneric", { [ "$basetexture" ] = "models/zombie_classic/zombie_classic_sheet" })

hook.Add("Tick","MD_ZombiesExpansionCLIENT",function()
local noai = GetConVar("ai_disabled"):GetFloat()
if CLIENT then

for k,v in pairs(ents.GetAll()) do
if v:GetNWBool("ZEXInvincible") then
v.Invincible = true
local col = HSVToColor( CurTime() % 6 * 60, 1, 1 )
if !v:GetNWBool("IsCrawl") then
v:SetColor( Color( col.r, col.g, col.b ) )
end
for num,child in pairs(v:GetChildren()) do
child:SetColor( Color( col.r, col.g, col.b ) )
end
end
if !v:GetNWBool("ZEXInvincible") then
if v.Invincible then
v.Invincible = false
if !v:GetNWBool("IsCrawl") then
v:SetColor(Color(255,255,255))
end
for num,child in pairs(v:GetChildren()) do
child:SetColor( Color( 255,255,255 ) )
end
end
end
end


for k,v in pairs(ents.FindByClass("npc_zombie")) do

	if v:GetNWBool("IsLil") or v:GetNWBool("IsLilPogo") or v:GetNWBool("IsLilHorse") then
	v.OriginalSize = .7
	else
	v.OriginalSize = 1
	end
	if v.SizeMod == nil then
	v.SizeMod = 0
	end
	if v.SizeMod then
	if v.SizeMod < .5 and !v.SizeDown then
	v.SizeMod = v.SizeMod + .02
	end
	if v.SizeMod >= .5 and !v.SizeDown then
	v.SizeDown = true
	end
	if v.SizeMod > 0 and v.SizeDown then
	v.SizeMod = v.SizeMod - .04
	end
	end

		if v:GetNWBool("IsDisco") then
		if !v.SpawnedDiscoCL then
		v.LightTime = CurTime()
		v.SpawnedDiscoCL = true
		end
		v.color1 = {r = 255, g = 153, b = 255}
		v.color2 = {r = 102, g = 102, b = 255}
		v.color3 = {r = 102, g = 255, b = 102}
		v.color4 = {r = 255, g = 255, b = 0}
		local rand = math.random(0,100)
		if rand <= 25 then
		v.color = v.color1
		elseif rand <= 50 then
		v.color = v.color2
		elseif rand <= 75 then
		v.color = v.color3
		else
		v.color = v.color4
		end
		if v.LightTime and v.LightTime <= CurTime() then
		v.LightTime = CurTime() + .5
		local dlight = DynamicLight( v:EntIndex() )
		if ( dlight) then
			dlight.pos = v:GetPos()
			dlight.dir = v:GetPos()
			dlight.outerangle = v:GetAngles()
			dlight.outerangle = 0.1
			dlight.r = v.color.r
			dlight.g = v.color.g
			dlight.b = v.color.b
			dlight.brightness = 2
			dlight.Decay = 200
			dlight.Size = 300
			dlight.DieTime = CurTime() + 1
		end
		end
		end

		if v:GetNWBool("IsHeal") and v:Health() > 0 then
		for num,zomb in pairs(ents.FindInSphere(v:GetPos(),350)) do
		if zomb:EntIndex() != v:EntIndex() and (zomb:GetClass() == "npc_zombie" or zomb:GetClass() == "npc_zombie_torso" or zomb:GetClass() == "npc_fastzombie" or zomb:GetClass() == "npc_poisonzombie") then
		if zomb:Health() > 0 then
		local dlight = DynamicLight( zomb:EntIndex() )
		if ( dlight) then
			dlight.pos = zomb:GetPos()
			dlight.dir = zomb:GetPos()
			dlight.outerangle = zomb:GetAngles()
			dlight.outerangle = 0.1
			dlight.r = 0
			dlight.g = 255
			dlight.b = 0
			dlight.brightness = 6
			dlight.Decay = 100
			dlight.Size = 100
			dlight.DieTime = CurTime() + 1
		end
		end
		end
		end
		end

		if v:GetNWBool("IsPaper") then
		local mat = Matrix()
		mat:Scale( Vector(0.1,1,1) )
		v:EnableMatrix( "RenderMultiply", mat )
		v:SetMaterial("!ZEX_FlatZombieMaterial")
		end

		if v:GetNWBool("IsElectric") then
		if !v.SpawnedElecCL then
		v.SpawnedElecCL = true
		v.ElecTime = CurTime()
		end
		if v.ElecTime and v.ElecTime <= CurTime() then
		v.ElecTime = CurTime() + .05
		local eff = EffectData()
		eff:SetOrigin(v:GetPos()+Vector(0,0,50))
		eff:SetStart(v:GetPos()+Vector(0,0,50))
		eff:SetEntity(v)
		eff:SetAttachment(0)
		eff:SetScale(1)
		eff:SetDamageType( DMG_DISSOLVE )
		util.Effect("TeslaHitBoxes", eff)
		end
		end

end

for k,v in pairs(ents.FindByClass("npc_zombie_torso")) do
end


for k,v in pairs(ents.FindByClass("npc_poisonzombie")) do
end


for k,v in pairs(ents.FindByClass("npc_fastzombie")) do
end


end
end)
