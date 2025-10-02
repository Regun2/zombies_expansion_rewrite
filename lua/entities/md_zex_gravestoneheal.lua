AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName= "Healing Gravestone"
ENT.Category= "Zombies Expansion"
ENT.Spawnable = false
ENT.AdminSpawnable = false

function ENT:Initialize()
self:SetModel( "models/props_c17/gravestone_cross001a.mdl" )
self:PhysicsInit( SOLID_VPHYSICS )
self:SetMoveType( MOVETYPE_NONE )
self:SetSolid( SOLID_VPHYSICS )
self:EmitSound("Concrete.ImpactHard")
self.timeheal = CurTime() + 2
self.hp = 150
local phys = self:GetPhysicsObject()
if (phys:IsValid()) then
phys:Wake()
end
end

function ENT:SpawnFunction( ply, tr, ClassName )

	if ( !tr.Hit ) then return end

	local SpawnPos = tr.HitPos + tr.HitNormal * 10
	local SpawnAng = ply:EyeAngles()
	SpawnAng.p = 0
	SpawnAng.y = SpawnAng.y

	local ent = ents.Create( ClassName )
	ent:SetPos( SpawnPos )
	ent:SetAngles( SpawnAng )
	ent:Spawn()
	ent:Activate()

	return ent

end

function ENT:Use( activator, caller )
end

function ENT:Think()
self:SetAngles(Angle(0,self:GetAngles().y,0))
if self.timeheal and self.timeheal <= CurTime() then
self.timeheal = CurTime() + 5
self:Heal()
end
end

function ENT:Heal()
effectdata = EffectData()
effectdata:SetOrigin(self:GetPos())
util.Effect( "VortDispel", effectdata )
for k,v in pairs(ents.FindInSphere(self:GetPos(),100)) do
if v:GetClass() == "npc_zombie" or v:GetClass() == "npc_fastzombie" or v:GetClass() == "npc_poisonzombie" then
v:SetHealth(v:Health()+20)
end
end
end

function ENT:Draw()
if CLIENT then
	self:DrawModel()
end
end

list.Set( "NPC", "md_zex_prop_gravestoneheal", {
	Name = "Healing Gravestone",
	Class = "md_zex_gravestoneheal",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" }
} )

function ENT:OnTakeDamage(dmg)
self.hp = self.hp - dmg:GetDamage()
if self.hp <= 0 then
self:Remove()
self:EmitSound("Breakable.MatConcrete")
end
end