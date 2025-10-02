AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "md_zex_portal_base"

ENT.PrintName= "Music Portal"
ENT.Category= "Zombies Expansion"
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.PortalMaterial = Material("sprites/musicportal")

ENT.zombietable = {"zdancer","zflamenco","zdisco"}

list.Set( "NPC", "md_zex_portalmusic", {
	Name = "\aPortal",
	Class = "md_zex_portal_music",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" }
} )