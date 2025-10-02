AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName= "Headcannon proj"
ENT.Category= "Plants Vs Zombies"
ENT.Spawnable = false
ENT.AdminSpawnable = false

function ENT:Initialize()
self:SetModel( "models/hunter/misc/sphere025x025.mdl" )
self:PhysicsInit( SOLID_VPHYSICS )
self:SetMoveType( MOVETYPE_VPHYSICS )
self:SetSolid( SOLID_VPHYSICS )
self:SetCollisionGroup(COLLISION_GROUP_WORLD) --why bothering colliding
self:GetPhysicsObject():EnableGravity(false)
self:SetMaterial("metal2")
timer.Simple(7,function()
if self and self:IsValid() and SERVER then
self:Remove()
end
end)
end

function ENT:Use( activator, caller )
end

function ENT:Think()
for k,v in pairs(ents.FindInSphere(self:GetPos(),90)) do
self:EnemyCheck(v) --putting an if in pairs doesn't make it work well
end
end

function ENT:EnemyCheck(ent)
if !ent:IsNPC() and !ent:IsPlayer() then return end
if ent:GetClass() == "npc_zombie" then return end
if ent:GetClass() == "npc_fastzombie" then return end
if ent:GetClass() == "npc_poisonzombie" then return end
if ent:GetClass() == "npc_headcrab" then return end
if ent:GetClass() == "npc_headcrab_fast" then return end
if ent:GetClass() == "npc_headcrab_poison" then return end
if SERVER then
ent.GotDamaged = true
local d = DamageInfo()
d:SetDamage( 15 )
if self.Owner:IsValid() then
d:SetAttacker( self.Owner )
else
d:SetAttacker( self )
end
d:SetInflictor( self )
d:SetDamageType( DMG_DIRECT )
ent:TakeDamageInfo(d)
self:Remove()
ent.GotDamaged = false  --Simple fix for multi damage bug
end
end

function ENT:Draw()
if CLIENT then
	self:DrawModel()
end
end

function ENT:OnRemove()
end

function ENT:PhysicsCollide(data,phys)
if data.HitEntity == Entity(0) then
self:Remove()
end
end

function ENT:OnTakeDamage(dmg)
end