AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "md_zex_portal_base"

ENT.PrintName= "Cooking Portal"
ENT.Category= "Zombies Expansion"
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.PortalMaterial = Material("sprites/cookingportal")

ENT.zombietable = {"zfat","zfoodfight","zbucket2","zmelonthrower","zlilcan","zlilpot"}

list.Set( "NPC", "md_zex_portalcooking", {
	Name = "\aPortal",
	Class = "md_zex_portal_cooking",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" }
} )