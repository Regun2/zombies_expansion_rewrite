AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName= "Car"
ENT.Category= "Zombies Expansion"
ENT.Spawnable = false
ENT.AdminSpawnable = false

function ENT:Initialize()
self:SetModel( "models/props_vehicles/car00"..math.random(2,5).."a_physics.mdl" )
self:PhysicsInit( SOLID_VPHYSICS )
self:SetMoveType( MOVETYPE_NONE )
self:SetSolid( SOLID_VPHYSICS )
self.hp = 150
self:EmitSound("vehicles/v8/third.wav",75,100,1,1)
local phys = self:GetPhysicsObject()
if (phys:IsValid()) then
phys:Wake()
end
end

function ENT:Use( activator, caller )
end

function ENT:Think()
if GetConVar("ai_disabled"):GetString() == "1" then return end
local d = DamageInfo()
d:SetDamage( 50 )
d:SetAttacker( self:GetOwner() )
d:SetInflictor( self:GetOwner() )
d:SetDamageType( DMG_CRUSH + DMG_ALWAYSGIB )
util.BlastDamageInfo(d,self:GetPos() + self:GetAngles():Forward()*50,60)
util.BlastDamageInfo(d,self:GetPos() + self:GetAngles():Up()*-50,60)
end

function ENT:Draw()
if CLIENT then
	self:DrawModel()
end
end

function ENT:OnRemove()
self:EmitSound("vehicles/v8/v8_stop1.wav",250,100,1,1)
if self:GetOwner().car != nil then
self:GetOwner().car = nil
end
end

function ENT:PhysicsCollide(data,phys)
local d = DamageInfo()
d:SetDamage( 50 )
d:SetAttacker( self )
d:SetInflictor( self )
d:SetDamageType( DMG_CRUSH + DMG_ALWAYSGIB )
data.HitEntity:TakeDamageInfo(d)
end

function ENT:OnTakeDamage(dmg)
if dmg:GetAttacker() == self or dmg:GetAttacker() == self.Owner or dmg:GetInflictor() == self or dmg:GetInflictor() == self.Owner then return end
self.hp = self.hp - dmg:GetDamage()
if self.hp <= 0 and !self.dead then
self.dead = true
self:Remove()
self:GetOwner().car = nil
local d = DamageInfo()
d:SetDamage( 100 )
d:SetAttacker( dmg:GetAttacker() )
d:SetInflictor( dmg:GetAttacker() )
d:SetDamageType( DMG_BLAST + DMG_ALWAYSGIB )
util.BlastDamageInfo(d,self:GetPos(),100)
local efdata = EffectData()
efdata:SetOrigin(self:GetPos())
util.Effect( "Explosion", efdata )
end
end