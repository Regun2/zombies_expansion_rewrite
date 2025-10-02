AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName= "Music" --"Seriously? You couldn't make anything easier?"
ENT.Category= "Zombies Expansion"
ENT.Spawnable = false
ENT.AdminSpawnable = false

function ENT:Initialize()
self:SetModel( "models/props_junk/MetalBucket01a.mdl" )
self:PhysicsInit( SOLID_NONE )
self:SetMoveType( MOVETYPE_NONE )
self:SetSolid( SOLID_NONE )
self:EmitSound("song_credits_2")
timer.Create(self:EntIndex().."resetmusic",60,0,function()
if self and self:IsValid() then
self:EmitSound("song_credits_2")
end
end)
end

function ENT:Draw()
end

function ENT:OnRemove()
self:StopSound("song_credits_2")
end
