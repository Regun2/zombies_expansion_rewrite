AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName= "Portal Base"
ENT.Category= "Zombies Expansion"
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.PortalMaterial = Material("sprites/cookingportal")

function ENT:Initialize()
self:SetModel( "models/props_borealis/bluebarrel001.mdl" )
self:DrawShadow(false)
self.timespawn = CurTime() + 7
timer.Simple(61.8,function()
if self and self:IsValid() then
self.GoingAway = true
end
end)
timer.Simple(63,function()
if self and self:IsValid() then
self:EmitSound("ambient/energy/weld1.wav")
self:Remove()
end
end)
end


function ENT:Use( activator, caller )
end

ENT.scalex = 5
ENT.scaley = 0

function ENT:Think()
if !self.GoingAway then
if self.scaley >= 108 then
self.scalex = math.Clamp(self.scalex + 1.5,0,64)
end
self.scaley = math.Clamp(self.scaley + 1.6,0,128)
else
self.scalex = math.Clamp(self.scalex - 1.9,0,64)
if self.scalex <= 19 then
self.scaley = math.Clamp(self.scaley - 1.9,0,128)
end
end
if CLIENT then
	if ( dlight ) then
		dlight.pos = self:GetPos()
		dlight.r = 255
		dlight.g = 255
		dlight.b = 255
		dlight.brightness = 2
		dlight.Decay = 1000
		dlight.Size = 256
		dlight.DieTime = CurTime() + 2
end
end
if self.timespawn and self.timespawn <= CurTime() then
self.timespawn = CurTime() + 7
if !ents.FindByClass("npc_zombie")[10] then
self:EmitSound("ambient/energy/whiteflash.wav",75,100,1,1)
if SERVER then
local zombie = ents.Create("npc_zombie")
zombie:SetPos(self:GetPos() + self:GetAngles():Forward() * math.random(-30,30) + self:GetAngles():Right() * math.random(-30,30))
zombie:SetAngles(self:GetAngles())
if self.zombietable then
local rand = math.random(1,#self.zombietable)
zombie:SetMaterial(self.zombietable[rand])
end
zombie:Spawn()
timer.Simple(0.1,function()
if zombie and zombie:IsValid() then
ZEXDoStun(zombie,1.5)
end
end)
local ed = EffectData()
ed:SetOrigin( zombie:GetPos() )
ed:SetEntity( zombie )
util.Effect( "md_zex_portalspawn2", ed, true, true )
end
end
end
end

function ENT:Draw()
if CLIENT then
      render.SetMaterial( self.PortalMaterial )
      render.DrawSprite( self:GetPos()+self:GetAngles():Up()*30,self.scalex+math.random(),self.scaley+math.random(),Color( 255,255,255 ) )
end
end