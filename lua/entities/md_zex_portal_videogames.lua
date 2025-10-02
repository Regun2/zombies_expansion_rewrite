AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "md_zex_portal_base"

ENT.PrintName= "Videogames Portal"
ENT.Category= "Zombies Expansion"
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.PortalMaterial = Material("sprites/videogamesportal")

ENT.zombietable = {"zinvis","zcomputer","zhooker","zghost","zholo","zheal"}

--heal zombie is in here because it's based from a support class

list.Set( "NPC", "md_zex_portalvideogames", {
	Name = "\aPortal",
	Class = "md_zex_portal_videogames",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" }
} )