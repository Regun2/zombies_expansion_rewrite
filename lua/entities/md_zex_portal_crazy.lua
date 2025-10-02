AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "md_zex_portal_base"

ENT.PrintName= "Crazy Portal"
ENT.Category= "Zombies Expansion"
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.PortalMaterial = Material("sprites/crazyportal")

ENT.zombietable = {"zemp","zexpbarrel","zbrick","zacid","zcrate","zgrave","zreflect","zxray","zheadcannon","zgunstealer","znewspaper","zcrate2"}

list.Set( "NPC", "md_zex_portalcrazy", {
	Name = "\aPortal",
	Class = "md_zex_portal_crazy",
	Category = "Zombies Expansion",
	KeyValues = { SquadName = "zombies" }
} )