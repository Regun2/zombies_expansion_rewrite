AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "md_zex_portal_base"

ENT.PrintName= "Work Portal"
ENT.Category= "Zombies Expansion"
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.PortalMaterial = Material("sprites/workportal")

ENT.zombietable = {"zwb","zdig","zcar","zpostman","zpolice","zrobber"}

list.Set( "NPC", "md_zex_portalwork", {
	Name = "\aPortal",
	Class = "md_zex_portal_work",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" }
} )