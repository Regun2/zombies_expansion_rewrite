AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName= "Gravestone"
ENT.Category= "Zombies Expansion"
ENT.Spawnable = false
ENT.AdminSpawnable = false

function ENT:Initialize()
self:SetModel( "models/props_c17/gravestone002a.mdl" )
self:PhysicsInit( SOLID_VPHYSICS )
self:SetMoveType( MOVETYPE_NONE )
self:SetSolid( SOLID_VPHYSICS )
self:EmitSound("Concrete.ImpactHard")
self.timespawn = CurTime() + 2
self.NecromancyACTIVE = false
self.Spawned = false
self.hp = 150
self.ang = self:GetAngles()
local phys = self:GetPhysicsObject()
if (phys:IsValid()) then
phys:Wake()
end
end

function ENT:Use( activator, caller )
end

function ENT:Think()
self:SetAngles(self.ang)
if self.IsNecro then
self:Necrospawner()
else
self:SpawnZombiestime()
end
end

function ENT:Necrospawner()
self.timespawn = nil
if self.NecromancyACTIVE and !self.Spawned then
self.Spawned = true
timer.Simple(0.01,function()
if self and self:IsValid() then
self.NecromancyACTIVE = false
self.Spawned = false
end
end)
self:EmitSound("weapons/debris1.wav",75,120,1,1)
if SERVER then
local zombie = ents.Create("npc_zombie")
zombie:SetPos(self:GetPos() + self:GetAngles():Forward() * 30 + self:GetAngles():Up() * -30)
zombie:SetAngles(self:GetAngles())
local rnd = math.random(1,100)
if rnd >= 0 and rnd <= 35 then
zombie:SetMaterial("znrm")
elseif rnd >= 60 and rnd <= 90 then
zombie:SetMaterial("zpot")
else
zombie:SetMaterial("zbucket")
end
zombie:Spawn()
timer.Create(self:EntIndex().."spawntimer",.01,20,function()
zombie:SetPos(zombie:GetPos() + Vector(0,0,1))
end)
end
end
end

function ENT:SpawnZombiestime()
if self.timespawn and self.timespawn <= CurTime() then
self.timespawn = CurTime() + 5
if !ents.FindByClass("npc_zombie")[10] then
self:EmitSound("weapons/debris1.wav",75,120,1,1)
if SERVER then
local zombie = ents.Create("npc_zombie")
zombie:SetPos(self:GetPos() + self:GetAngles():Forward() * 30 + self:GetAngles():Up() * -30)
zombie:SetAngles(self:GetAngles())
local rnd = math.random(1,100)
if rnd >= 0 and rnd <= 35 then
zombie:SetMaterial("znrm")
elseif rnd >= 36 and rnd <= 75 then
zombie:SetMaterial("zpot")
else
zombie:SetMaterial("zbucket")
end
zombie:Spawn()
timer.Create(self:EntIndex().."spawntimer",.01,20,function()
zombie:SetPos(zombie:GetPos() + Vector(0,0,1))
end)
end
end
end
end

function ENT:Draw()
if CLIENT then
	self:DrawModel()
end
end

list.Set( "NPC", "md_zex_prop_gravestone", {
	Name = "Gravestone",
	Class = "md_zex_gravestone",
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