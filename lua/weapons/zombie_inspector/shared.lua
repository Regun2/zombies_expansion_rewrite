
-- Variables that are used on both client and server

SWEP.PrintName		= "Zombie Inspector"
SWEP.Author			= ""
SWEP.Contact		= ""
SWEP.Purpose		= ""
SWEP.Instructions	= ""

SWEP.ViewModel		= "models/weapons/c_stunstick.mdl"
SWEP.WorldModel		= "models/weapons/w_stunbaton.mdl"

SWEP.UseHands		= true
SWEP.Spawnable		= true

SWEP.ShootSound = Sound( "ambient/energy/weld2.wav" )

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"
SWEP.DrawAmmo = false

SWEP.CanHolster = true
SWEP.CanDeploy = true

function SWEP:Precache()

	util.PrecacheSound( self.ShootSound )

end

function SWEP:PrintWeaponInfo()
end

function SWEP:Reload()
end

function SWEP:DoShootEffect( hitpos, hitnormal, entity, physbone, bFirstTimePredicted )

	self:EmitSound( self.ShootSound )
	self:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
	self.Owner:SetAnimation( PLAYER_ATTACK1 )

	if ( !bFirstTimePredicted ) then return end

	local effectdata = EffectData()
	effectdata:SetOrigin( hitpos )
	effectdata:SetStart( self.Owner:GetShootPos() )
	effectdata:SetAttachment( 1 )
	effectdata:SetEntity( self )
	util.Effect( "ToolTracer", effectdata )

end

-- Trace a line then send the result to a mode function
function SWEP:PrimaryAttack()

	local tr = util.GetPlayerTrace( self.Owner )
	tr.mask = bit.bor( CONTENTS_SOLID, CONTENTS_MOVEABLE, CONTENTS_MONSTER, CONTENTS_WINDOW, CONTENTS_DEBRIS, CONTENTS_GRATE, CONTENTS_AUX )
	local trace = util.TraceLine( tr )
	if ( !trace.Hit ) or !trace.Entity.ZEX then return end

	if trace.Entity:GetClass() == "npc_zombie" or trace.Entity:GetClass() == "npc_fastzombie" or trace.Entity:GetClass() == "npc_poisonzombie" then
	if trace.Entity.zmiSpeed and trace.Entity.zmiSpeed != "" then
	self.Speed = trace.Entity.zmiSpeed
	else
	self.Speed = "Normal"
	end
	if trace.Entity.zmiToughness and trace.Entity.zmiToughness != "" then
	self.Toughness = trace.Entity.zmiToughness
	else
	self.Toughness = "Normal"
	end
	self.Name = trace.Entity.zmiName 
	self.TopDesc = trace.Entity.zmiTopDesc
	self.Special = trace.Entity.zmiSpecial
	self.Desc = trace.Entity.zmiDesc
	self:DoShootEffect( trace.HitPos, trace.HitNormal, trace.Entity, trace.PhysicsBone, IsFirstTimePredicted() )
	self.Owner:ChatPrint("Speed: "..self.Speed.."   Toughness: "..self.Toughness.."\n")
	self.Owner:ChatPrint("\n"..self.Name.."\n")
	self.Owner:ChatPrint(self.TopDesc.."\n")
	if self.Special != nil then
	self.Owner:ChatPrint("Special: "..self.Special.."\n")
	end
	self.Owner:ChatPrint(self.Desc.."\n\n\n")
	end
end

function SWEP:FireAnimationEvent( pos, ang, event, options )

	-- Disables animation based muzzle event
	if ( event == 21 ) then return true end
	-- Disable thirdperson muzzle flash
	if ( event == 5003 ) then return true end

end
