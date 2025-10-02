AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName= "Dat hook"
ENT.Category= "Zombies Expansion"
ENT.Spawnable = false
ENT.AdminSpawnable = false

function ENT:Initialize()
self:SetModel( "models/props_junk/meathook001a.mdl" )
self:PhysicsInit( SOLID_VPHYSICS )
self:SetMoveType( MOVETYPE_VPHYSICS )
self:SetSolid( SOLID_VPHYSICS )
local phys = self:GetPhysicsObject()
if (phys:IsValid()) then
phys:EnableGravity(false)
end
timer.Simple(1.3,function() 
if self and self:IsValid() then
self:Remove()
end
end)
end

function ENT:Use( activator, caller )
end

function ENT:Think()
end

function ENT:Draw()
if CLIENT then
	self:DrawModel()
end
end

function ENT:OnRemove()
end

function ENT:PhysicsCollide(data,phys)
local v = data.HitEntity
oldown = self.Owner
self:Remove()
self:EmitSound("physics/metal/metal_chainlink_impact_hard2.wav")
timer.Create(v:EntIndex().."zexhookpull",.1,10,function()
if v and v:IsValid() and v:Health() >= 0 and oldown and oldown:IsValid() and oldown:Health() >= 0 then
if v:IsOnGround() then
v:SetVelocity( 500 * (oldown:LocalToWorld(oldown:OBBCenter()) - v:GetPos()):GetNormalized() )
else
v:SetVelocity( 300 * (oldown:LocalToWorld(oldown:OBBCenter()) - v:GetPos()):GetNormalized() )
end
--v:SetVelocity( 1000 * (self.Owner:LocalToWorld(v:OBBCenter()) - v:GetPos()):GetNormalized() )
else
timer.Remove(v:EntIndex().."zexhookpull")
end
end)
end

hook.Add("EntityTakeDamage","MDZEXNohookdmg",function(target,dmg)
if dmg:GetAttacker():GetClass() == "md_zex_hook" then
return true
end
end)