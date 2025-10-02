AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName= "Wall"
ENT.Category= "Zombies Expansion"
ENT.Spawnable = false
ENT.AdminSpawnable = false

function ENT:Initialize()
self:SetModel( "models/props_debris/concrete_section64floor001c.mdl" )
self:PhysicsInit( SOLID_VPHYSICS )
self:SetMoveType( MOVETYPE_PUSH )
self:SetSolid( SOLID_VPHYSICS )
self:EmitSound("Concrete.ImpactHard")
self.hp = 75
local phys = self:GetPhysicsObject()
if (phys:IsValid()) then
phys:Wake()
end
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

function ENT:OnTakeDamage(dmg)
self.hp = self.hp - dmg:GetDamage()
if self.hp <= 0 then
self:Remove()
self:EmitSound("Breakable.MatConcrete")
end
end